namespace Origo.Bifrost.Sustainability;

using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Posting;
using Origo.Bifrost;

/// <summary>
/// Posts a checked sustainability journal batch with the standard posting codeunit, after an expectedCount confirmation.
/// Shares request validation, the journal check and the response builder with Sustainability.Journal.PreviewPost.
/// </summary>
codeunit 70009216 "Sust Journal Post Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";
    EventSubscriberInstance = Manual;

    trigger OnRun()
    begin
        PostBatch(Rec);
    end;

    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        DescriptionLbl: Label 'Post a checked sustainability journal batch to the sustainability ledger. Irreversible: requires expectedCount from Sustainability.Journal.PreviewPost.', MaxLength = 250, Comment = 'is-IS=Bóka yfirfarna keyrslu sjálfbærnibókar í sjálfbærnihöfuðbók. Óafturkræft: krefst expectedCount úr Sustainability.Journal.PreviewPost.';
        KeywordsLbl: Label 'post sustainability journal, record emissions, sustainability ledger posting', Comment = 'is-IS=bóka sjálfbærnibók, skrá losun, bókun í sjálfbærnihöfuðbók';
        PermissionErr: Label 'You do not have permission to post sustainability journals.', Comment = 'is-IS=Þú hefur ekki heimild til að bóka sjálfbærnibækur.';
        PermissionFixLbl: Label 'Ask an administrator for BIFROST SustPost ori and the required Business Central permissions.', Comment = 'is-IS=Biðjið kerfisstjóra um BIFROST SustPost ori og nauðsynlegar Business Central heimildir.';
        CountRequiredErr: Label 'This posting cannot be undone and was not run. The batch has %1 lines. Nothing was posted.', Comment = '%1 = line count||is-IS=Ekki er hægt að afturkalla þessa bókun og hún var ekki keyrð. Keyrslan hefur %1 línur. Ekkert var bókað.';
        CountInvalidErr: Label 'Parameter expectedCount must be a whole number of 1 or more.', Comment = 'is-IS=Færibreytan expectedCount verður að vera heiltala sem er 1 eða stærri.';
        CountMismatchErr: Label 'You sent expectedCount %1, but the batch now has %2 lines. Nothing was posted.', Comment = '%1 = sent count, %2 = actual count||is-IS=Þú sendir expectedCount %1, en keyrslan hefur nú %2 línur. Ekkert var bókað.';
        CountFixLbl: Label 'Run Sustainability.Journal.PreviewPost on the batch and send its expectedCount.', Comment = 'is-IS=Keyrðu Sustainability.Journal.PreviewPost á keyrsluna og sendu expectedCount úr henni.';

    /// <summary>Executes the public message contract; any posting error rolls back the whole batch.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    var
        Shared: Codeunit "Sust Preview Post Impl ori";
    begin
        Argument.AssertVersion1();
        if not HasPermission() then begin
            Shared.Refuse(Argument, 'PermissionDenied', PermissionErr, PermissionFixLbl);
            exit;
        end;
        Argument.AssertIsLicensed();
        if Argument."Omit Commit" then begin
            PostBatch(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Sust Journal Post Impl ori", Argument) then
            Argument.RespondWithLastError();
    end;

    /// <summary>Visibility affects discovery only; a known type still executes when unconfigured.</summary>
    procedure IsEnabled(): Boolean
    var
        Configured: Codeunit "Sust Configured ori";
    begin
        exit(HasPermission() and Configured.IsConfigured());
    end;

    local procedure HasPermission(): Boolean
    var
        Capability: Record "Sust Journal Post Access ori";
        Line: Record "Sustainability Jnl. Line";
        Entry: Record "Sustainability Ledger Entry";
    begin
        exit(Capability.ReadPermission() and Line.ReadPermission() and Line.WritePermission() and Entry.ReadPermission());
    end;

    local procedure PostBatch(var Argument: Record "Message Argument ori")
    var
        Line: Record "Sustainability Jnl. Line";
        Entry: Record "Sustainability Ledger Entry";
        Value: Record "Sustainability Value Entry";
        TempEntries: Record "Sustainability Ledger Entry" temporary;
        TempValues: Record "Sustainability Value Entry" temporary;
        Shared: Codeunit "Sust Preview Post Impl ori";
        Suppressor: Codeunit "Sust Journal Post Impl ori";
        Response: JsonObject;
        TemplateName: Code[10];
        BatchName: Code[10];
        LastEntryNo: Integer;
        LastValueNo: Integer;
        LineCount: Integer;
        ExpectedCount: Integer;
    begin
        if not Shared.ReadBatch(Argument, 'expectedCount', TemplateName, BatchName, Line) then
            exit;
        // Lock the batch lines so the confirmed count cannot change before posting.
        Line.ReadIsolation := IsolationLevel::UpdLock;
        LineCount := Line.Count();
        if not ConfirmCount(Argument, LineCount, ExpectedCount) then
            exit;
        if not Shared.CheckLines(Argument, Line) then
            exit;
        Entry.ReadIsolation := IsolationLevel::UpdLock;
        if Entry.FindLast() then
            LastEntryNo := Entry."Entry No.";
        Value.ReadIsolation := IsolationLevel::UpdLock;
        if Value.FindLast() then
            LastValueNo := Value."Entry No.";
        // Same standard engine as PreviewPost (6213); here it is not wrapped in the preview rollback.
        BindSubscription(Suppressor);
        Codeunit.Run(Codeunit::"Sustainability Jnl.-Post", Line);
        UnbindSubscription(Suppressor);
        Entry.ReadIsolation := IsolationLevel::ReadCommitted;
        Entry.SetFilter("Entry No.", '>%1', LastEntryNo);
        if Entry.FindSet() then
            repeat
                TempEntries := Entry;
                TempEntries.Insert();
            until Entry.Next() = 0;
        Value.ReadIsolation := IsolationLevel::ReadCommitted;
        Value.SetFilter("Entry No.", '>%1', LastValueNo);
        if Value.FindSet() then
            repeat
                TempValues := Value;
                TempValues.Insert();
            until Value.Next() = 0;
        Shared.BuildResponse(TempEntries, TempValues, false, Response);
        Response.Add('postedLines', LineCount);
        AddRange(Response, 'firstEntryNo', 'lastEntryNo', TempEntries);
        if TempValues.FindFirst() then
            Response.Add('firstValueEntryNo', TempValues."Entry No.")
        else
            Response.Add('firstValueEntryNo', 0);
        if TempValues.FindLast() then
            Response.Add('lastValueEntryNo', TempValues."Entry No.")
        else
            Response.Add('lastValueEntryNo', 0);
        Argument.SetResponseJson(Response);
    end;

    local procedure AddRange(var Response: JsonObject; FirstName: Text; LastName: Text; var Entries: Record "Sustainability Ledger Entry" temporary)
    begin
        if Entries.FindFirst() then
            Response.Add(FirstName, Entries."Entry No.")
        else
            Response.Add(FirstName, 0);
        if Entries.FindLast() then
            Response.Add(LastName, Entries."Entry No.")
        else
            Response.Add(LastName, 0);
    end;

    local procedure ConfirmCount(var Argument: Record "Message Argument ori"; LineCount: Integer; var ExpectedCount: Integer): Boolean
    var
        Shared: Codeunit "Sust Preview Post Impl ori";
        Request: JsonObject;
        Token: JsonToken;
        Serialized: Text;
        Valid: Boolean;
    begin
        Request := Argument.GetRequestJson();
        if not Request.Get('expectedCount', Token) then begin
            Shared.Refuse(Argument, 'ConfirmationRequired', StrSubstNo(CountRequiredErr, LineCount), CountFixLbl);
            AddCountDetail(Argument, '', LineCount);
            exit(false);
        end;
        if Token.IsValue() then
            if not Token.AsValue().IsNull() then begin
                Token.WriteTo(Serialized);
                Valid := Evaluate(ExpectedCount, Serialized, 9) and (Format(ExpectedCount, 0, 9) = Serialized);
            end;
        if (not Valid) or (ExpectedCount < 1) then begin
            Shared.Refuse(Argument, 'InvalidParameter', CountInvalidErr, CountFixLbl);
            Token.WriteTo(Serialized);
            AddCountDetail(Argument, Serialized, LineCount);
            exit(false);
        end;
        if ExpectedCount <> LineCount then begin
            Shared.Refuse(Argument, 'ConfirmationMismatch', StrSubstNo(CountMismatchErr, ExpectedCount, LineCount), CountFixLbl);
            AddCountDetail(Argument, Format(ExpectedCount, 0, 9), LineCount);
            exit(false);
        end;
        exit(true);
    end;

    local procedure AddCountDetail(var Argument: Record "Message Argument ori"; Received: Text; LineCount: Integer)
    var
        Response: JsonObject;
    begin
        Response := Argument.GetResponseJson();
        Response.Add('parameter', 'expectedCount');
        Response.Add('received', Received);
        Response.Add('expectedCount', LineCount);
        Argument.SetResponseJson(Response);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sustainability Jnl.-Post", 'OnBeforeConfirmDialog', '', false, false)]
    local procedure SuppressConfirmation(var ShowConfirmDialog: Boolean)
    begin
        // The caller confirmed with expectedCount; the standard dialog would block a non-interactive session.
        ShowConfirmDialog := false;
    end;

    /// <summary>Provides GetDescription for the public posting contract.</summary>
    procedure GetDescription() Description: Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetSelectionDescription for the public posting contract.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetKeywords for the public posting contract.</summary>
    procedure GetKeywords(): Text
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Provides GetFilterTableNo for the public posting contract.</summary>
    procedure GetFilterTableNo() FilterTableId: Integer
    begin
        exit(Database::"Sustainability Jnl. Batch");
    end;

    /// <summary>Provides GetMessageDirection for the public posting contract.</summary>
    procedure GetMessageDirection() MessageDirection: Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Provides GetEnvelope for the public posting contract.</summary>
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

    /// <summary>Provides GetParameters for the public posting contract.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        TemplateLbl: Label 'Existing sustainability journal template code, up to 10 characters.', Comment = 'is-IS=Fyrirliggjandi sniðmátskóði sjálfbærnibókar, allt að 10 stafir.';
        BatchLbl: Label 'Existing batch in that template, up to 10 characters.', Comment = 'is-IS=Fyrirliggjandi keyrsla í sniðmátinu, allt að 10 stafir.';
        CountLbl: Label 'Required. Number of journal lines in the batch, as returned by Sustainability.Journal.PreviewPost. A missing or different count refuses the call and posts nothing.', Comment = 'is-IS=Áskilið. Fjöldi bókarlína í keyrslunni, eins og Sustainability.Journal.PreviewPost skilar. Ef fjöldann vantar eða hann er annar er kallinu hafnað og ekkert bókað.';
    begin
        Parameters.Add(ContractMgt.Parameter('templateName', 'string', true, TemplateLbl));
        Parameters.Add(ContractMgt.Parameter('batchName', 'string', true, BatchLbl));
        Parameters.Add(ContractMgt.Parameter('expectedCount', 'integer', true, CountLbl));
        exit(true);
    end;

    /// <summary>Provides GetEffect for the public posting contract.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
        ChangesLbl: Label 'Runs the standard Sustainability Jnl.-Post codeunit on every line of the batch, the same posting path that PreviewPost rolls back. Inserts sustainability ledger and value entries, consumes document numbers from the batch number series and deletes the posted journal lines. No explicit Commit is called; the dispatcher commits the transaction on success, and any error rolls back the whole batch.', Comment = 'is-IS=Keyrir staðlaða Sustainability Jnl.-Post á allar línur keyrslunnar, sömu bókunarleið og PreviewPost afturkallar. Stofnar sjálfbærni- og virðisfærslur, notar skjalanúmer úr númeraröð keyrslunnar og eyðir bókuðum línum. Ekki er kallað beint á Commit; sendirinn vistar færsluna ef allt tekst og villa afturkallar alla keyrsluna.';
        PreconditionLbl: Label 'An existing journal batch whose lines pass the standard sustainability journal check, and expectedCount equal to its current line count.', Comment = 'is-IS=Fyrirliggjandi bókarkeyrsla með línum sem standast staðlaða athugun sjálfbærnibókar og expectedCount jafnt núverandi línufjölda.';
    begin
        Effect.Add('effect', 'irreversible');
        Effect.Add('changes', ChangesLbl);
        Effect.Add('idempotent', false);
        Effect.Add('permissionSet', 'BIFROST SustPost ori');
        Preconditions.Add(PreconditionLbl);
        Effect.Add('preconditions', Preconditions);
        exit(true);
    end;

    /// <summary>Provides GetErrors for the public posting contract.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    var
        Shared: Codeunit "Sust Preview Post Impl ori";
        SharedErrors: JsonArray;
        Token: JsonToken;
        CodeToken: JsonToken;
    begin
        AddError(Errors, 'ConfirmationRequired', CountRequiredErr, CountFixLbl);
        AddError(Errors, 'ConfirmationMismatch', CountMismatchErr, CountFixLbl);
        AddError(Errors, 'InvalidParameter', CountInvalidErr, CountFixLbl);
        AddError(Errors, 'PermissionDenied', PermissionErr, PermissionFixLbl);
        // The batch, parameter, journal-check and posting refusals are the shared PreviewPost ones.
        Shared.GetErrors(SharedErrors);
        foreach Token in SharedErrors do begin
            Token.AsObject().Get('code', CodeToken);
            if CodeToken.AsValue().AsText() <> 'PermissionDenied' then
                Errors.Add(Token);
        end;
        exit(true);
    end;

    local procedure AddError(var Errors: JsonArray; Code: Text; When: Text; Fix: Text)
    var
        Entry: JsonObject;
    begin
        Entry.Add('code', Code);
        Entry.Add('when', When);
        Entry.Add('fix', Fix);
        Errors.Add(Entry);
    end;

    /// <summary>Provides GetResponse for the public posting contract.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        Fields: JsonArray;
        RollbackLbl: Label 'Always false on success: the entries are posted.', Comment = 'is-IS=Alltaf ósatt ef bókun tekst: færslurnar eru bókaðar.';
        LinesLbl: Label 'Number of journal lines posted.', Comment = 'is-IS=Fjöldi bókaðra bókarlína.';
        CountLbl: Label 'Count of posted ledger and value entries.', Comment = 'is-IS=Fjöldi bókaðra sjálfbærni- og virðisfærslna.';
        RangeLbl: Label 'First and last sustainability ledger entry numbers created; 0 when none.', Comment = 'is-IS=Fyrsta og síðasta númer sjálfbærnifærslna sem voru stofnaðar; 0 ef engar.';
        ValueRangeLbl: Label 'First and last sustainability value entry numbers created; 0 when none.', Comment = 'is-IS=Fyrsta og síðasta númer virðisfærslna sem voru stofnaðar; 0 ef engar.';
        EntriesLbl: Label 'The posted entries, in the same shape as PreviewPost: posting date, document, account, emission scope, gases, carbon fee, water, waste, energy and dimensions.', Comment = 'is-IS=Bókaðar færslur á sama sniði og í PreviewPost: bókunardagur, skjal, reikningur, umfang losunar, lofttegundir, kolefnisgjald, vatn, úrgangur, orka og víddir.';
        TotalsLbl: Label 'Totals per gas (CO2, CH4, N2O, CO2e) plus carbonFee, water, waste and energy; equal to the PreviewPost totals of the unchanged batch.', Comment = 'is-IS=Samtölur á lofttegund (CO2, CH4, N2O, CO2e) auk kolefnisgjalds, vatns, úrgangs og orku; jafnar samtölum PreviewPost fyrir óbreytta keyrslu.';
    begin
        Fields.Add(ContractMgt.ResponseField('status', 'string', 'Success'));
        Fields.Add(ContractMgt.ResponseField('rollback', 'boolean', RollbackLbl));
        Fields.Add(ContractMgt.ResponseField('postedLines', 'integer', LinesLbl));
        Fields.Add(ContractMgt.ResponseField('entryCount', 'integer', CountLbl));
        Fields.Add(ContractMgt.ResponseField('firstEntryNo', 'integer', RangeLbl));
        Fields.Add(ContractMgt.ResponseField('lastEntryNo', 'integer', RangeLbl));
        Fields.Add(ContractMgt.ResponseField('firstValueEntryNo', 'integer', ValueRangeLbl));
        Fields.Add(ContractMgt.ResponseField('lastValueEntryNo', 'integer', ValueRangeLbl));
        Fields.Add(ContractMgt.ResponseField('entries', 'array', EntriesLbl));
        Fields.Add(ContractMgt.ResponseField('valueEntries', 'array', EntriesLbl));
        Fields.Add(ContractMgt.ResponseField('totals', 'object', TotalsLbl));
        Response.Add('contentType', 'text/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Provides GetExamples for the public posting contract.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    var
        TitleLbl: Label 'Post a previewed demo journal', Comment = 'is-IS=Bóka forskoðaða sýnibók';
    begin
        Examples.Add(ContractMgt.Example(TitleLbl,
            '{"type":"Sustainability.Journal.Post","data":{"templateName":"GENERAL","batchName":"DEFAULT","expectedCount":1}}',
            '{"status":"Success","rollback":false,"postedLines":1,"entryCount":1,"firstEntryNo":101,"lastEntryNo":101,"firstValueEntryNo":0,"lastValueEntryNo":0,"entries":[{"postingDate":"2026-01-15","documentNo":"CRONUS-001","accountNo":"1000","CO2":10}],"valueEntries":[],"totals":{"CO2":10}}'));
        exit(true);
    end;

    /// <summary>Provides GetOverview for the public posting contract.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := DescriptionLbl;
        exit(true);
    end;

    /// <summary>Provides GetNotes for the public posting contract.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    var
        NotesLbl: Label 'Call Sustainability.Journal.PreviewPost first and pass its expectedCount. A batch changed after the preview is refused with ConfirmationMismatch. Unknown keys are refused. Recurring journals are not supported. Hidden types remain callable when Sustainability is unconfigured.', Comment = 'is-IS=Kallaðu fyrst á Sustainability.Journal.PreviewPost og sendu expectedCount úr henni. Keyrslu sem breyttist eftir forskoðun er hafnað með ConfirmationMismatch. Óþekktum lyklum er hafnað. Endurteknar bækur eru ekki studdar. Faldar tegundir eru áfram kallanlegar þegar sjálfbærni er óuppsett.';
    begin
        Notes := NotesLbl;
        exit(true);
    end;

    /// <summary>Provides GetTarget for the public posting contract.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetMetering for the public posting contract.</summary>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetRelated for the public posting contract.</summary>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetWorkflow for the public posting contract.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;
}
