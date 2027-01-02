namespace Origo.Bifrost.Sustainability;

using Microsoft.Sustainability.Journal;
using Origo.Bifrost;

/// <summary>Deletes explicit journal selections atomically with native triggers and ordinary permissions.</summary>
codeunit 70009218 "Sust Jnl Update Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    TableNo = "Message Argument ori";
    InherentPermissions = X;

    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        DescriptionLbl: Label 'Deletes selected unposted sustainability journal lines by SystemId or literal document number. Never posts. A retry with deleted selectors is refused.', MaxLength = 250, Comment = 'is-IS=Eyðir völdum óbókuðum sjálfbærnibókarlínum eftir SystemId eða nákvæmu skjalanúmeri. Bókar aldrei. Endurtekningu með eyddum línum er hafnað.';
        PermissionErr: Label 'The Full sustainability role and unrestricted journal read and write permissions are required.', Comment = 'is-IS=Fullt sjálfbærnihlutverk og óheftar les- og skrifheimildir fyrir bók eru nauðsynleg.';
        BatchErr: Label 'The sustainability journal template or batch does not exist.', Comment = 'is-IS=Sniðmát eða keyrsla sjálfbærnibókar er ekki til.';
        SelectionErr: Label 'Select lines or documents to delete.', Comment = 'is-IS=Veldu línur eða skjöl til að eyða.';
        UnknownKeyHelpLbl: Label 'A key that the contract does not list was sent. Nothing was changed.', Locked = true;
        UnknownKeyHelpFixLbl: Label 'Remove or correct the key and retry. Send only declared parameters.', Locked = true;
        MissingErr: Label 'A selected line or document does not exist in the named journal batch.', Comment = 'is-IS=Valin lína eða skjal er ekki til í tilgreindri bókarkeyrslu.';
        InputErr: Label 'Invalid or missing value for %1.', Comment = '%1 = request key||is-IS=Ógilt gildi eða gildi vantar fyrir %1.';
        FixLbl: Label 'Correct the request using the contract and retry. No lines were deleted.', Comment = 'is-IS=Leiðréttu beiðnina samkvæmt samningnum og reyndu aftur. Engum línum var eytt.';
        NativeFixLbl: Label 'Correct the native Business Central error and retry the complete selection. The entire deletion was rolled back.', Comment = 'is-IS=Leiðréttu innbyggða Business Central villu og sendu allt valið aftur. Öll eyðingin var afturkölluð.';

    trigger OnRun()
    begin
        PerformWrite(Rec);
    end;

    /// <summary>Combines shared configuration visibility with the Full-only capability and native access.</summary>
    procedure IsEnabled(): Boolean
    var
        Configured: Codeunit "Sust Configured ori";
    begin
        exit(CanWrite() and Configured.IsConfigured());
    end;

    local procedure CanWrite(): Boolean
    var
        Capability: Record "Sust Jnl Update Cap ori";
        JournalLine: Record "Sustainability Jnl. Line";
        Batch: Record "Sustainability Jnl. Batch";
        JournalTemplate: Record "Sustainability Jnl. Template";
    begin
        exit(Capability.ReadPermission() and JournalLine.ReadPermission() and JournalLine.WritePermission() and
            Batch.ReadPermission() and JournalTemplate.ReadPermission());
    end;

    /// <summary>Identifies the unposted journal line table.</summary>
    procedure GetFilterTableNo(): Integer
    begin
        exit(Database::"Sustainability Jnl. Line");
    end;

    /// <summary>Returns the translated description.</summary>
    procedure GetDescription(): Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Returns bilingual discovery keywords.</summary>
    procedure GetKeywords(): Text
    var
        KeywordsLbl: Label 'Sustainability.Journal.Update, sustainability, journal, delete, lines, documents', Comment = 'is-IS=Sustainability.Journal.Update, sjálfbærni, bók, eyða, línur, skjöl';
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Describes the selection in discovery.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(GetDescription());
    end;

    /// <summary>Declares an inbound write.</summary>
    procedure GetMessageDirection(): Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Runs the atomic native write inside Foundation's transaction boundary.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    begin
        Argument.AssertVersion1();
        Argument.AssertIsLicensed();
        if not CheckAccess(Argument) then
            exit;
        if Argument."Omit Commit" then begin
            PerformWrite(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Sust Jnl Update Impl ori", Argument) then
            Argument.RespondWithLastError();
    end;

    local procedure CheckAccess(var Argument: Record "Message Argument ori"): Boolean
    var
        JournalLine: Record "Sustainability Jnl. Line";
        ValueReader: Codeunit "Request Value Reader ori";
        Fields: List of [Integer];
        FieldNo: Integer;
    begin
        if not CanWrite() or Argument.IsTableReadRestrictedForDataRecords(Database::"Sustainability Jnl. Line") or
            Argument.IsTableWriteRestrictedForDataRecords(Database::"Sustainability Jnl. Line", false) or
            Argument.IsFieldReadRestricted(Database::"Sustainability Jnl. Line", 0) or ValueReader.IsFieldWriteRestricted(Database::"Sustainability Jnl. Line", 0)
        then begin
            Refuse(Argument, Enum::"Bifrost Error Code ori"::PermissionDenied, PermissionErr);
            exit(false);
        end;
        Fields.Add(JournalLine.FieldNo("Journal Template Name"));
        Fields.Add(JournalLine.FieldNo("Journal Batch Name"));
        Fields.Add(JournalLine.FieldNo("Line No."));
        Fields.Add(JournalLine.FieldNo("Document No."));
        Fields.Add(JournalLine.FieldNo(SystemId));
        foreach FieldNo in Fields do
            if Argument.IsFieldReadRestricted(Database::"Sustainability Jnl. Line", FieldNo) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::PermissionDenied, PermissionErr);
                exit(false);
            end;
        exit(true);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PerformWrite(var Argument: Record "Message Argument ori")
    var
        JournalLine: Record "Sustainability Jnl. Line";
        Batch: Record "Sustainability Jnl. Batch";
        JournalTemplate: Record "Sustainability Jnl. Template";
        RequestJson: JsonObject;
        Response: JsonObject;
        DeletedIds: JsonArray;
        Remaining: JsonArray;
        LineIds: JsonArray;
        DocumentNos: JsonArray;
        Selection: List of [Guid];
        Id: Guid;
        TemplateName: Code[10];
        BatchName: Code[10];
    begin
        if not CheckAccess(Argument) then
            exit;
        RequestJson := Argument.GetRequestJson();
        if not ReadCode(RequestJson, 'templateName', TemplateName, Argument) then
            exit;
        if not ReadCode(RequestJson, 'batchName', BatchName, Argument) then
            exit;
        if not ReadSelectors(RequestJson, 'deleteLineIds', LineIds, Argument) then
            exit;
        if not ReadSelectors(RequestJson, 'deleteDocumentNos', DocumentNos, Argument) then
            exit;
        if (LineIds.Count() + DocumentNos.Count()) = 0 then begin
            Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, SelectionErr);
            exit;
        end;
        if not JournalTemplate.Get(TemplateName) or not Batch.Get(TemplateName, BatchName) then begin
            Refuse(Argument, Enum::"Bifrost Error Code ori"::RecordNotFound, BatchErr);
            exit;
        end;
        // Serialize selectors and deletes against concurrent journal edits. Refusals precede all writes.
        JournalLine.LockTable();
        JournalLine.SetRange("Journal Template Name", TemplateName);
        JournalLine.SetRange("Journal Batch Name", BatchName);
        if not ResolveSelection(Argument, JournalLine, LineIds, DocumentNos, Selection) then
            exit;
        Argument.SetErrorContext('deleteLineIds', DescriptionLbl, NativeFixLbl);
        foreach Id in Selection do begin
            JournalLine.GetBySystemId(Id);
            JournalLine.Delete(true);
            DeletedIds.Add(Format(Id, 0, 4));
        end;
        Argument.ClearErrorContext();
        JournalLine.SetLoadFields("Line No.", "Document No.");
        if JournalLine.FindSet() then
            repeat
                Remaining.Add(LineResult(JournalLine));
            until JournalLine.Next() = 0;
        Response.Add('status', 'Success');
        Response.Add('deletedCount', Selection.Count());
        Response.Add('deletedLineIds', DeletedIds);
        Response.Add('remainingCount', Remaining.Count());
        Response.Add('remainingLines', Remaining);
        Argument.SetResponseJson(Response);
        Argument."Content Type" := 'text/json';
    end;

    local procedure ReadCode(RequestJson: JsonObject; ParameterName: Text; var Value: Code[10]; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
        TextValue: Text;
    begin
        if RequestJson.Get(ParameterName, Token) then
            if ReadString(Token, TextValue) then
                if (TextValue <> '') and (StrLen(TextValue) <= MaxStrLen(Value)) then begin
                    Value := CopyStr(TextValue, 1, MaxStrLen(Value));
                    if Value <> '' then
                        exit(true);
                end;
        Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, ParameterName));
        exit(false);
    end;

    local procedure ReadString(Token: JsonToken; var Value: Text): Boolean
    var
        Serialized: Text;
    begin
        if not Token.IsValue() then
            exit(false);
        if Token.AsValue().IsNull() then
            exit(false);
        Token.WriteTo(Serialized);
        if CopyStr(Serialized, 1, 1) <> '"' then
            exit(false);
        Value := Token.AsValue().AsText();
        exit(true);
    end;

    local procedure ReadSelectors(RequestJson: JsonObject; ParameterName: Text; var Values: JsonArray; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
    begin
        if not RequestJson.Get(ParameterName, Token) then
            exit(true);
        if Token.IsArray() then begin
            Values := Token.AsArray();
            exit(true);
        end;
        Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, ParameterName));
        exit(false);
    end;

    local procedure ResolveSelection(var Argument: Record "Message Argument ori"; var Lines: Record "Sustainability Jnl. Line"; LineIds: JsonArray; DocumentNos: JsonArray; var Selection: List of [Guid]): Boolean
    var
        Lookup: Record "Sustainability Jnl. Line";
        Token: JsonToken;
        Value: Text;
        Id: Guid;
    begin
        foreach Token in LineIds do begin
            if not ReadString(Token, Value) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, 'deleteLineIds'));
                exit(false);
            end;
            if not Evaluate(Id, Value) or IsNullGuid(Id) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, 'deleteLineIds'));
                exit(false);
            end;
            if not Lookup.GetBySystemId(Id) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::RecordNotFound, MissingErr);
                exit(false);
            end;
            if (Lookup."Journal Template Name" <> Lines.GetRangeMin("Journal Template Name")) or
                (Lookup."Journal Batch Name" <> Lines.GetRangeMin("Journal Batch Name"))
            then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::RecordNotFound, MissingErr);
                exit(false);
            end;
            if not Selection.Contains(Id) then
                Selection.Add(Id);
        end;
        foreach Token in DocumentNos do begin
            if not ReadString(Token, Value) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, 'deleteDocumentNos'));
                exit(false);
            end;
            if (Value = '') or (StrLen(Value) > MaxStrLen(Lines."Document No.")) then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, 'deleteDocumentNos'));
                exit(false);
            end;
            Lines.SetRange("Document No.", Value);
            if not Lines.FindSet() then begin
                Refuse(Argument, Enum::"Bifrost Error Code ori"::RecordNotFound, MissingErr);
                exit(false);
            end;
            repeat
                if not Selection.Contains(Lines.SystemId) then
                    Selection.Add(Lines.SystemId);
            until Lines.Next() = 0;
        end;
        Lines.SetRange("Document No.");
        exit(true);
    end;

    local procedure LineResult(JournalLine: Record "Sustainability Jnl. Line") Result: JsonObject
    begin
        Result.Add('id', Format(JournalLine.SystemId, 0, 4));
        Result.Add('lineNo', JournalLine."Line No.");
        Result.Add('documentNo', JournalLine."Document No.");
    end;

    local procedure Refuse(var Argument: Record "Message Argument ori"; ErrorCode: Enum "Bifrost Error Code ori"; Message: Text)
    begin
        Argument.RespondWithError(ErrorCode, Message, '', '', '', FixLbl);
    end;
    /// <summary>Declares the JSON envelope.</summary>
    procedure GetEnvelope(var Envelope: JsonObject): Boolean
    var
        Subject: JsonObject;
    begin
        Subject.Add('use', 'notUsed');
        Envelope.Add('subject', Subject);
        Envelope.Add('dataRequired', true);
        Envelope.Add('version', '1.0');
        Envelope.Add('contentType', 'text/json');
        exit(true);
    end;

    /// <summary>Targets exactly one existing journal batch.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        Target.Add(ContractMgt.TargetEntry('data.templateName + data.batchName', 'code', DescriptionLbl));
        exit(true);
    end;

    /// <summary>Declares the two explicit selectors and exact batch keys.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        TemplateLbl: Label 'Existing journal template, at most 10 characters.', Comment = 'is-IS=Fyrirliggjandi bókarsniðmát, mest 10 stafir.';
        BatchLbl: Label 'Existing journal batch, at most 10 characters.', Comment = 'is-IS=Fyrirliggjandi bókarkeyrsla, mest 10 stafir.';
        IdsLbl: Label 'Array of journal line SystemId strings. Every ID must exist in this batch. Duplicates count once.', Comment = 'is-IS=Listi SystemId-strengja bókarlína. Hvert auðkenni verður að vera til í þessari keyrslu. Tvítekningar teljast einu sinni.';
        DocsLbl: Label 'Array of literal document numbers, 1 to 20 characters. Selects all matching lines in this batch; no filter syntax. At least one selector is required.', Comment = 'is-IS=Listi nákvæmra skjalanúmera, 1 til 20 stafir. Velur allar samsvarandi línur í þessari keyrslu; engar afmarkanir. Að minnsta kosti eitt val er nauðsynlegt.';
    begin
        Parameters.Add(ContractMgt.Parameter('templateName', 'string', true, TemplateLbl));
        Parameters.Add(ContractMgt.Parameter('batchName', 'string', true, BatchLbl));
        Parameters.Add(ContractMgt.Parameter('deleteLineIds', 'array', false, IdsLbl));
        Parameters.Add(ContractMgt.Parameter('deleteDocumentNos', 'array', false, DocsLbl));
        exit(true);
    end;

    /// <summary>Describes unique deleted IDs and the remaining line snapshot.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        Fields: JsonArray;
        Children: JsonArray;
        Remaining: JsonObject;
        CountLbl: Label 'Number of unique deleted lines.', Comment = 'is-IS=Fjöldi einstakra lína sem var eytt.';
        IdsLbl: Label 'SystemIds of the deleted lines.', Comment = 'is-IS=SystemId-auðkenni eyddra lína.';
        RemainingLbl: Label 'Remaining lines in the named batch, ordered by line number.', Comment = 'is-IS=Eftirstandandi línur í tilgreindri keyrslu, raðað eftir línunúmeri.';
        RemainingCountLbl: Label 'Number of remaining lines in the named batch.', Comment = 'is-IS=Fjöldi eftirstandandi lína í tilgreindri keyrslu.';
        IdLbl: Label 'Journal line SystemId.', Comment = 'is-IS=SystemId-auðkenni bókarlínu.';
        LineLbl: Label 'Journal line number.', Comment = 'is-IS=Númer bókarlínu.';
        DocumentLbl: Label 'Literal document number.', Comment = 'is-IS=Nákvæmt skjalanúmer.';
    begin
        Fields.Add(ContractMgt.ResponseField('status', 'string', 'Success'));
        Fields.Add(ContractMgt.ResponseField('deletedCount', 'integer', CountLbl));
        Fields.Add(ContractMgt.ResponseField('deletedLineIds', 'array', IdsLbl));
        Fields.Add(ContractMgt.ResponseField('remainingCount', 'integer', RemainingCountLbl));
        Children.Add(ContractMgt.ResponseField('id', 'string', IdLbl));
        Children.Add(ContractMgt.ResponseField('lineNo', 'integer', LineLbl));
        Children.Add(ContractMgt.ResponseField('documentNo', 'string', DocumentLbl));
        Remaining := ContractMgt.ResponseField('remainingLines', 'array', RemainingLbl);
        Remaining.Add('children', Children);
        Fields.Add(Remaining);
        Response.Add('contentType', 'text/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Lists translated selection, access and native rollback refusals.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    begin
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::UnknownParameter, UnknownKeyHelpLbl, UnknownKeyHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameter, SelectionErr, FixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(InputErr, 'templateName / batchName / deleteLineIds / deleteDocumentNos'), FixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::RecordNotFound, BatchErr, FixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::RecordNotFound, MissingErr, FixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::PermissionDenied, PermissionErr, PermissionErr));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::BusinessCentralError, DescriptionLbl, NativeFixLbl));
        exit(true);
    end;

    /// <summary>Declares atomic native deletion, ordinary access and non-idempotent retries.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
        ChangesLbl: Label 'Deletes only selected unposted journal lines using Delete(true). Any native failure rolls back all deletes. No explicit Commit; Foundation commits a successful write. Never posts or changes ledger entries.', Comment = 'is-IS=Eyðir aðeins völdum óbókuðum bókarlínum með Delete(true). Innbyggð villa afturkallar allar eyðingar. Ekkert beint Commit; Foundation staðfestir skrif sem takast. Bókar aldrei og breytir ekki færslum.';
        PrerequisiteLbl: Label 'Existing template and batch; all selectors must exist there. Full sustainability role, Microsoft Sustainability Edit and unrestricted table/field access for native delete triggers. No force or permission elevation.', Comment = 'is-IS=Fyrirliggjandi sniðmát og keyrsla; allt val verður að vera til þar. Fullt sjálfbærnihlutverk, Microsoft Sustainability Edit og óheftur töflu- og reitaaðgangur fyrir innbyggða eyðingu. Engin þvingun eða hækkun heimilda.';
    begin
        Preconditions.Add(PrerequisiteLbl);
        Effect.Add('effect', 'write');
        Effect.Add('changes', ChangesLbl);
        Effect.Add('idempotent', false);
        Effect.Add('permissionSet', 'BIFROST SustFull ori');
        Effect.Add('preconditions', Preconditions);
        exit(true);
    end;

    /// <summary>Uses Foundation metering without an override.</summary>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>No additional related type chapter is needed.</summary>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>No automated workflow or posting follows deletion.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides a CRONUS-style document selection.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    begin
        Examples.Add(ContractMgt.Example(DescriptionLbl,
            '{"type":"Sustainability.Journal.Update","data":{"templateName":"GENERAL","batchName":"DEFAULT","deleteDocumentNos":["SUST0001"]}}',
            '{"status":"Success","deletedCount":1,"deletedLineIds":["00000000-0000-0000-0000-000000000001"],"remainingCount":0,"remainingLines":[]}'));
        exit(true);
    end;

    /// <summary>Returns the translated overview.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := DescriptionLbl;
        exit(true);
    end;
    /// <summary>No further notes beyond the transaction and retry contract.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    begin
        Clear(Notes);
        exit(false);
    end;
}
