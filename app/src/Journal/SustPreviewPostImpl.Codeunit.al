namespace Origo.Bifrost.Sustainability;

using Microsoft.Finance.Dimension;
using Microsoft.Finance.GeneralLedger.Preview;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Posting;
using Origo.Bifrost;
using System.Utilities;

/// <summary>Checks and previews a sustainability journal with all posting changes rolled back.</summary>
codeunit 70009215 "Sust Preview Post Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";

    trigger OnRun()
    begin
        PreviewBatch(Rec);
    end;

    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        DescriptionLbl: Label 'Preview the sustainability entries a journal batch would create. All posting changes are rolled back.', MaxLength = 250, Comment = 'is-IS=Forskoða sjálfbærnifærslur sem bókarkeyrsla myndi stofna. Allar bókunarbreytingar eru afturkallaðar.';
        KeywordsLbl: Label 'preview sustainability journal, simulate emissions posting, check sustainability entries', Comment = 'is-IS=forskoða sjálfbærnibók, herma bókun losunar, athuga sjálfbærnifærslur';
        BatchErr: Label 'Sustainability journal batch %1/%2 does not exist.', Comment = '%1 = template, %2 = batch||is-IS=Keyrsla sjálfbærnibókar %1/%2 er ekki til.';
        BatchFixLbl: Label 'Choose an existing sustainability journal template and batch.', Comment = 'is-IS=Veldu fyrirliggjandi sniðmát og keyrslu sjálfbærnibókar.';
        BatchExpectedLbl: Label 'An existing sustainability journal batch %1/%2.', Comment = '%1 = template, %2 = batch||is-IS=Fyrirliggjandi keyrsla sjálfbærnibókar %1/%2.';
        PermissionErr: Label 'You do not have permission to preview sustainability journals.', Comment = 'is-IS=Þú hefur ekki heimild til að forskoða sjálfbærnibækur.';
        PermissionFixLbl: Label 'Ask an administrator for BIFROST SustRead ori and the required Business Central permissions.', Comment = 'is-IS=Biðjið kerfisstjóra um BIFROST SustRead ori og nauðsynlegar Business Central heimildir.';
        UnknownErr: Label 'Unknown request parameter: %1.', Comment = '%1 = parameter||is-IS=Óþekkt færibreyta beiðni: %1.';
        ParameterErr: Label 'Parameter %1 must be a non-empty string of at most 10 characters.', Comment = '%1 = parameter||is-IS=Færibreytan %1 verður að vera texti með 1 til 10 stöfum.';
        ParameterFixLbl: Label 'Supply only templateName and batchName, using existing journal codes.', Comment = 'is-IS=Tilgreindu aðeins templateName og batchName með fyrirliggjandi bókarkóðum.';
        NotReadyErr: Label 'The sustainability journal is not ready for posting.', Comment = 'is-IS=Sjálfbærnibókin er ekki tilbúin til bókunar.';
        CheckFixLbl: Label 'Run Sustainability.Journal.Check and correct every reported journal error.', Comment = 'is-IS=Keyrðu Sustainability.Journal.Check og leiðréttu allar villur sem koma fram.';
        EmptyErr: Label 'The sustainability journal batch has no lines.', Comment = 'is-IS=Keyrsla sjálfbærnibókar hefur engar línur.';
        NextStepLbl: Label 'Call Sustainability.Journal.Post with templateName %1, batchName %2 and expectedCount %3 to post this unchanged batch.', Comment = '%1 = template, %2 = batch, %3 = line count||is-IS=Kallaðu á Sustainability.Journal.Post með templateName %1, batchName %2 og expectedCount %3 til að bóka þessa óbreyttu keyrslu.';
        PostingErr: Label 'Business Central could not preview this journal. No posting changes were committed.', Comment = 'is-IS=Business Central gat ekki forskoðað þessa bók. Engar bókunarbreytingar voru vistaðar.';
        SeriesErr: Label 'Sustainability journal batch %1/%2 has no number series, so it cannot be posted.', Comment = '%1 = template, %2 = batch||is-IS=Keyrsla sjálfbærnibókar %1/%2 hefur enga númeraröð og því er ekki hægt að bóka hana.';
        SeriesFixLbl: Label 'Set a number series on sustainability journal batch %1/%2, for example with Data.Records.Set, then run Sustainability.Journal.Check again.', Comment = '%1 = template, %2 = batch||is-IS=Settu númeraröð á keyrslu sjálfbærnibókar %1/%2, til dæmis með Data.Records.Set, og keyrðu síðan Sustainability.Journal.Check aftur.';

    /// <summary>Executes the public message contract and converts posting failures to a response.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    begin
        Argument.AssertVersion1();
        if not HasPermission() then begin
            Refuse(Argument, 'PermissionDenied', PermissionErr, PermissionFixLbl);
            exit;
        end;
        Argument.AssertIsLicensed();
        if Argument."Omit Commit" then begin
            PreviewBatch(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Sust Preview Post Impl ori", Argument) then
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
        Capability: Record "Sust Preview Access ori";
        JournalTemplate: Record "Sustainability Jnl. Template";
        Batch: Record "Sustainability Jnl. Batch";
        Line: Record "Sustainability Jnl. Line";
        Entry: Record "Sustainability Ledger Entry";
    begin
        exit(Capability.ReadPermission() and JournalTemplate.ReadPermission() and Batch.ReadPermission() and Line.ReadPermission() and Entry.ReadPermission());
    end;

    local procedure PreviewBatch(var Argument: Record "Message Argument ori")
    var
        Line: Record "Sustainability Jnl. Line";
        TempJournalLine: Record "Sustainability Jnl. Line" temporary;
        TempErrors: Record "Error Message" temporary;
        TempEntries: Record "Sustainability Ledger Entry" temporary;
        TempValues: Record "Sustainability Value Entry" temporary;
        ErrorMgt: Codeunit "Error Message Management";
        ErrorHandler: Codeunit "Error Message Handler";
        Runner: Codeunit "Sust Preview Runner ori";
        Preview: Codeunit "Gen. Jnl.-Post Preview";
        SustPreview: Codeunit "Sust. Preview Posting Handler";
        Instance: Codeunit "Sust. Preview Post Instance";
        Response: JsonObject;
        TemplateName: Code[10];
        BatchName: Code[10];
        ErrorText: Text;
        PreviewSucceeded: Boolean;
        LineCount: Integer;
    begin
        if not ReadBatch(Argument, '', TemplateName, BatchName, Line) then
            exit;
        if not CheckLines(Argument, TemplateName, BatchName, Line) then
            exit;
        if Line.FindSet() then
            repeat
                TempJournalLine := Line;
                TempJournalLine.Insert();
            until Line.Next() = 0;
        LineCount := TempJournalLine.Count();
        TempJournalLine.SetRange("Journal Template Name", TemplateName);
        TempJournalLine.SetRange("Journal Batch Name", BatchName);
        TempJournalLine.FindFirst();
        Instance.Initialize();
        BindSubscription(Runner);
        SustPreview.TryBindPostingPreviewHandler();
        Preview.SetContext(Runner, TempJournalLine);
        ErrorMgt.Activate(ErrorHandler);
        ClearLastError();
        if Preview.Run() then
            Error(PostingErr);
        ErrorText := GetLastErrorText();
        PreviewSucceeded := Preview.IsSuccess();
        SustPreview.TryUnbindPostingPreviewHandler();
        UnbindSubscription(Runner);
        Runner.GetEntries(TempEntries, TempValues);
        Instance.Initialize();
        if not PreviewSucceeded then begin
            ErrorHandler.AppendTo(TempErrors);
            if ErrorText = '' then
                if TempErrors.FindFirst() then
                    ErrorText := TempErrors.Message;
            if ErrorText = '' then
                ErrorText := PostingErr;
            Refuse(Argument, 'BusinessCentralError', ErrorText, CheckFixLbl);
            exit;
        end;
        BuildResponse(TempEntries, TempValues, true, Response);
        // AC07: the confirmation count Sustainability.Journal.Post requires for this unchanged batch.
        Response.Add('expectedCount', LineCount);
        Response.Add('nextStep', StrSubstNo(NextStepLbl, TemplateName, BatchName, LineCount));
        Argument.SetResponseJson(Response);
    end;

    /// <summary>Validates the request keys and codes and finds the non-empty batch; shared with Sustainability.Journal.Post.</summary>
    internal procedure ReadBatch(var Argument: Record "Message Argument ori"; ExtraKey: Text; var TemplateName: Code[10]; var BatchName: Code[10]; var Line: Record "Sustainability Jnl. Line"): Boolean
    var
        JournalTemplate: Record "Sustainability Jnl. Template";
        Batch: Record "Sustainability Jnl. Batch";
        Request: JsonObject;
        Response: JsonObject;
        KeyName: Text;
        ParameterToken: JsonToken;
    begin
        Request := Argument.GetRequestJson();
        foreach KeyName in Request.Keys() do
            if not ((KeyName in ['templateName', 'batchName']) or ((ExtraKey <> '') and (KeyName = ExtraKey))) then begin
                Refuse(Argument, 'UnknownParameter', StrSubstNo(UnknownErr, KeyName), ParameterFixLbl);
                exit(false);
            end;
        if not Request.Get('templateName', ParameterToken) then
            Clear(ParameterToken);
        if not ReadCode(Argument, ParameterToken, 'templateName', TemplateName) then
            exit(false);
        if not Request.Get('batchName', ParameterToken) then
            Clear(ParameterToken);
        if not ReadCode(Argument, ParameterToken, 'batchName', BatchName) then
            exit(false);
        if (not JournalTemplate.Get(TemplateName)) or (not Batch.Get(TemplateName, BatchName)) then begin
            Refuse(Argument, 'RecordNotFound', StrSubstNo(BatchErr, TemplateName, BatchName), BatchFixLbl);
            Response := Argument.GetResponseJson();
            Response.Add('parameter', 'templateName, batchName');
            Response.Add('received', TemplateName + '/' + BatchName);
            Response.Add('expected', StrSubstNo(BatchExpectedLbl, TemplateName, BatchName));
            Argument.SetResponseJson(Response);
            exit(false);
        end;
        Line.ReadIsolation := IsolationLevel::ReadCommitted;
        Line.SetRange("Journal Template Name", TemplateName);
        Line.SetRange("Journal Batch Name", BatchName);
        if not Line.FindFirst() then begin
            Refuse(Argument, 'PreconditionFailed', EmptyErr, CheckFixLbl);
            exit(false);
        end;
        exit(true);
    end;

    /// <summary>
    /// Adds one batch-level entry (line 0) when the batch has no number series, because the standard line check does not test it
    /// and posting always fails without one. Shared by Journal.Check, Journal.PreviewPost and Journal.Post. Reads only the batch, so no number is used.
    /// </summary>
    /// <param name="TemplateName">Template of the batch.</param>
    /// <param name="BatchName">Batch to test.</param>
    /// <param name="Errors">Journal errors to add the entry to.</param>
    /// <param name="NextStep">Set to the corrective step when the entry is added; otherwise unchanged.</param>
    internal procedure AddMissingSeries(TemplateName: Code[10]; BatchName: Code[10]; var Errors: JsonArray; var NextStep: Text)
    var
        Batch: Record "Sustainability Jnl. Batch";
        Problem: JsonObject;
    begin
        Batch.SetLoadFields("No Series");
        if not Batch.Get(TemplateName, BatchName) then
            exit;
        if Batch."No Series" <> '' then
            exit;
        Problem.Add('lineNo', 0);
        Problem.Add('fieldName', Batch.FieldCaption("No Series"));
        Problem.Add('message', StrSubstNo(SeriesErr, TemplateName, BatchName));
        Errors.Add(Problem);
        NextStep := StrSubstNo(SeriesFixLbl, TemplateName, BatchName);
    end;

    /// <summary>Checks the batch number series and runs the standard journal check on every line, and refuses with the collected errors; shared with Sustainability.Journal.Post.</summary>
    internal procedure CheckLines(var Argument: Record "Message Argument ori"; TemplateName: Code[10]; BatchName: Code[10]; var Line: Record "Sustainability Jnl. Line"): Boolean
    var
        TempErrors: Record "Error Message" temporary;
        Check: Codeunit "Sustainability Jnl.-Check";
        SourceRecord: RecordRef;
        Response: JsonObject;
        Errors: JsonArray;
        Problem: JsonObject;
        NextStep: Text;
        ErrorLineNo: Integer;
    begin
        NextStep := CheckFixLbl;
        AddMissingSeries(TemplateName, BatchName, Errors, NextStep);
        Check.CheckAllJournalLinesWithErrorCollect(Line, TempErrors);
        if TempErrors.FindSet() then
            repeat
                Clear(Problem);
                ErrorLineNo := 0;
                if TempErrors."Record ID".TableNo() = Database::"Sustainability Jnl. Line" then begin
                    SourceRecord := TempErrors."Record ID".GetRecord();
                    ErrorLineNo := SourceRecord.Field(Line.FieldNo("Line No.")).Value();
                end;
                Problem.Add('lineNo', ErrorLineNo);
                TempErrors.CalcFields("Field Name");
                Problem.Add('fieldName', TempErrors."Field Name");
                Problem.Add('message', TempErrors."Message");
                Errors.Add(Problem);
            until TempErrors.Next() = 0;
        if Errors.Count() = 0 then
            exit(true);
        Refuse(Argument, 'PreconditionFailed', NotReadyErr, NextStep);
        Response := Argument.GetResponseJson();
        Response.Add('journalErrors', Errors);
        Argument.SetResponseJson(Response);
        exit(false);
    end;

    local procedure ReadCode(var Argument: Record "Message Argument ori"; Token: JsonToken; Name: Text; var Value: Code[10]): Boolean
    var
        Input: Text;
        Serialized: Text;
    begin
        if Token.IsValue() then
            if not Token.AsValue().IsNull() then begin
                Token.WriteTo(Serialized);
                if CopyStr(Serialized, 1, 1) = '"' then
                    Input := Token.AsValue().AsText();
            end;
        if (StrLen(Input) = 0) or (StrLen(Input) > MaxStrLen(Value)) then begin
            Refuse(Argument, 'InvalidParameter', StrSubstNo(ParameterErr, Name), ParameterFixLbl);
            exit(false);
        end;
        Value := CopyStr(Input, 1, MaxStrLen(Value));
        if Value = '' then begin
            Refuse(Argument, 'InvalidParameter', StrSubstNo(ParameterErr, Name), ParameterFixLbl);
            exit(false);
        end;
        exit(true);
    end;

    /// <summary>Writes a refusal with the Foundation {code, when, fix} entry; nothing is posted.</summary>
    internal procedure Refuse(var Argument: Record "Message Argument ori"; Code: Text; Message: Text; Fix: Text)
    var
        Response: JsonObject;
        Errors: JsonArray;
        Entry: JsonObject;
    begin
        Response.Add('status', 'Error');
        Response.Add('code', Code);
        Response.Add('error', Message);
        Response.Add('nextStep', Fix);
        Response.Add('rollback', true);
        Entry.Add('code', Code);
        Entry.Add('when', Message);
        Entry.Add('fix', Fix);
        Errors.Add(Entry);
        Response.Add('errors', Errors);
        Argument.SetResponseJson(Response);
    end;

    /// <summary>Builds the entries, value entries and totals per gas; shared with Sustainability.Journal.Post so both report the same figures.</summary>
    internal procedure BuildResponse(var Entries: Record "Sustainability Ledger Entry" temporary; var Values: Record "Sustainability Value Entry" temporary; Rollback: Boolean; var Response: JsonObject)
    var
        Entry: JsonObject;
        Rows: JsonArray;
        ValueRows: JsonArray;
        Totals: JsonObject;
        CO2: Decimal;
        CH4: Decimal;
        N2O: Decimal;
        CO2e: Decimal;
        CarbonFee: Decimal;
        Water: Decimal;
        Waste: Decimal;
        Energy: Decimal;
    begin
        if Entries.FindSet() then
            repeat
                Clear(Entry);
                Entry.Add('postingDate', Format(Entries."Posting Date", 0, 9));
                Entry.Add('documentNo', Entries."Document No.");
                Entry.Add('accountNo', Entries."Account No.");
                Entry.Add('emissionScope', Entries."Emission Scope".Names().Get(Entries."Emission Scope".Ordinals().IndexOf(Entries."Emission Scope".AsInteger())));
                Entry.Add('CO2', Entries."Emission CO2");
                Entry.Add('CH4', Entries."Emission CH4");
                Entry.Add('N2O', Entries."Emission N2O");
                Entry.Add('CO2e', Entries."CO2e Emission");
                Entry.Add('carbonFee', Entries."Carbon Fee");
                Entry.Add('water', Entries."Water Intensity");
                Entry.Add('dischargedIntoWater', Entries."Discharged Into Water");
                Entry.Add('waste', Entries."Waste Intensity");
                Entry.Add('energy', Entries."Energy Consumption");
                Entry.Add('dimensionSetId', Entries."Dimension Set ID");
                Entry.Add('dimensions', Dimensions(Entries."Dimension Set ID"));
                Rows.Add(Entry);
                CO2 += Entries."Emission CO2";
                CH4 += Entries."Emission CH4";
                N2O += Entries."Emission N2O";
                CO2e += Entries."CO2e Emission";
                CarbonFee += Entries."Carbon Fee";
                Water += Entries."Water Intensity";
                Waste += Entries."Waste Intensity";
                Energy += Entries."Energy Consumption";
            until Entries.Next() = 0;
        if Values.FindSet() then
            repeat
                Clear(Entry);
                Entry.Add('postingDate', Format(Values."Posting Date", 0, 9));
                Entry.Add('documentNo', Values."Document No.");
                Entry.Add('accountNo', Values."Account No.");
                Entry.Add('CO2eActual', Values."CO2e Amount (Actual)");
                Entry.Add('CO2eExpected', Values."CO2e Amount (Expected)");
                Entry.Add('dimensionSetId', Values."Dimension Set ID");
                Entry.Add('dimensions', Dimensions(Values."Dimension Set ID"));
                ValueRows.Add(Entry);
            until Values.Next() = 0;
        Totals.Add('CO2', CO2);
        Totals.Add('CH4', CH4);
        Totals.Add('N2O', N2O);
        Totals.Add('CO2e', CO2e);
        Totals.Add('carbonFee', CarbonFee);
        Totals.Add('water', Water);
        Totals.Add('waste', Waste);
        Totals.Add('energy', Energy);
        Response.Add('status', 'Success');
        Response.Add('rollback', Rollback);
        Response.Add('entries', Rows);
        Response.Add('valueEntries', ValueRows);
        Response.Add('entryCount', Rows.Count() + ValueRows.Count());
        Response.Add('totals', Totals);
    end;

    local procedure Dimensions(DimensionSetId: Integer) Result: JsonArray
    var
        Dimension: Record "Dimension Set Entry";
        Entry: JsonObject;
    begin
        Dimension.ReadIsolation := IsolationLevel::ReadCommitted;
        Dimension.SetRange("Dimension Set ID", DimensionSetId);
        Dimension.SetLoadFields("Dimension Code", "Dimension Value Code");
        if Dimension.FindSet() then
            repeat
                Clear(Entry);
                Entry.Add('code', Dimension."Dimension Code");
                Entry.Add('value', Dimension."Dimension Value Code");
                Result.Add(Entry);
            until Dimension.Next() = 0;
    end;

    /// <summary>Provides GetDescription for the public preview contract.</summary>
    procedure GetDescription() Description: Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetSelectionDescription for the public preview contract.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetKeywords for the public preview contract.</summary>
    procedure GetKeywords(): Text
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Provides GetFilterTableNo for the public preview contract.</summary>
    procedure GetFilterTableNo() FilterTableId: Integer
    begin
        exit(Database::"Sustainability Jnl. Batch");
    end;

    /// <summary>Provides GetMessageDirection for the public preview contract.</summary>
    procedure GetMessageDirection() MessageDirection: Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Outbound);
    end;

    /// <summary>Provides GetEnvelope for the public preview contract.</summary>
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

    /// <summary>Provides GetParameters for the public preview contract.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        TemplateLbl: Label 'Existing sustainability journal template code, up to 10 characters.', Comment = 'is-IS=Fyrirliggjandi sniðmátskóði sjálfbærnibókar, allt að 10 stafir.';
        BatchLbl: Label 'Existing batch in that template, up to 10 characters.', Comment = 'is-IS=Fyrirliggjandi keyrsla í sniðmátinu, allt að 10 stafir.';
    begin
        Parameters.Add(ContractMgt.Parameter('templateName', 'string', true, TemplateLbl));
        Parameters.Add(ContractMgt.Parameter('batchName', 'string', true, BatchLbl));
        exit(true);
    end;

    /// <summary>Provides GetEffect for the public preview contract.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
        ChangesLbl: Label 'Posting runs on a temporary journal snapshot inside the standard preview transaction. After processing every line, the standard approval check runs and preview rolls back before line deletion. Number-series updates and entries are rolled back. No Commit is called; explicit commits inside preview are rejected.', Comment = 'is-IS=Bókun keyrir á tímabundnu afriti bókarlína innan staðlaðrar forskoðunar. Eftir vinnslu allra lína er stöðluð samþykktarathugun keyrð og forskoðun afturkölluð fyrir eyðingu lína. Uppfærslu númeraraða og færslum er afturkallað. Ekki er kallað á Commit; slík vistun innan forskoðunar er ekki leyfð.';
        PreconditionLbl: Label 'An existing journal batch that has a number series and whose lines pass the standard sustainability journal check.', Locked = true;
    begin
        Effect.Add('effect', 'read');
        Effect.Add('changes', ChangesLbl);
        Effect.Add('idempotent', true);
        Effect.Add('permissionSet', 'BIFROST SustRead ori');
        Preconditions.Add(PreconditionLbl);
        Effect.Add('preconditions', Preconditions);
        exit(true);
    end;

    /// <summary>Provides GetErrors for the public preview contract.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    begin
        AddError(Errors, 'RecordNotFound', BatchErr, BatchFixLbl);
        AddError(Errors, 'PreconditionFailed', NotReadyErr, CheckFixLbl);
        AddError(Errors, 'PreconditionFailed', SeriesErr, SeriesFixLbl);
        AddError(Errors, 'BusinessCentralError', PostingErr, CheckFixLbl);
        AddError(Errors, 'PermissionDenied', PermissionErr, PermissionFixLbl);
        AddError(Errors, 'UnknownParameter', UnknownErr, ParameterFixLbl);
        AddError(Errors, 'InvalidParameter', ParameterErr, ParameterFixLbl);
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

    /// <summary>Provides GetResponse for the public preview contract.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        Fields: JsonArray;
        RollbackLbl: Label 'Always true. No posting changes are committed.', Comment = 'is-IS=Alltaf satt. Engar bókunarbreytingar eru vistaðar.';
        CountLbl: Label 'Count of captured ledger and value entries.', Comment = 'is-IS=Fjöldi sjálfbærni- og virðisfærslna í forskoðun.';
        EntriesLbl: Label 'Posting date, document, account, emission scope, CO2, CH4, N2O, CO2e, carbon fee, water, waste, energy and dimensions from the standard posting engine.', Comment = 'is-IS=Bókunardagur, skjal, reikningur, umfang losunar, CO2, CH4, N2O, CO2e, kolefnisgjald, vatn, úrgangur, orka og víddir frá staðlaðri bókun.';
        ValuesLbl: Label 'Value entries captured during preview; empty when the journal creates none.', Comment = 'is-IS=Virðisfærslur í forskoðun; tómt þegar bókin stofnar engar.';
        TotalsLbl: Label 'Sums of CO2, CH4, N2O, CO2e, carbonFee, water, waste and energy over the ledger entries.', Comment = 'is-IS=Samtölur CO2, CH4, N2O, CO2e, kolefnisgjalds, vatns, úrgangs og orku úr sjálfbærnifærslum.';
        ExpectedCountLbl: Label 'Number of journal lines in the batch. Pass it as expectedCount to Sustainability.Journal.Post.', Comment = 'is-IS=Fjöldi bókarlína í keyrslunni. Sendu hann sem expectedCount í Sustainability.Journal.Post.';
        NextStepFieldLbl: Label 'Names the Sustainability.Journal.Post call, with the expectedCount, that posts this unchanged batch.', Comment = 'is-IS=Tilgreinir kallið á Sustainability.Journal.Post, með expectedCount, sem bókar þessa óbreyttu keyrslu.';
    begin
        Fields.Add(ContractMgt.ResponseField('status', 'string', 'Success'));
        Fields.Add(ContractMgt.ResponseField('rollback', 'boolean', RollbackLbl));
        Fields.Add(ContractMgt.ResponseField('entryCount', 'integer', CountLbl));
        Fields.Add(ContractMgt.ResponseField('entries', 'array', EntriesLbl));
        Fields.Add(ContractMgt.ResponseField('valueEntries', 'array', ValuesLbl));
        Fields.Add(ContractMgt.ResponseField('totals', 'object', TotalsLbl));
        Fields.Add(ContractMgt.ResponseField('expectedCount', 'integer', ExpectedCountLbl));
        Fields.Add(ContractMgt.ResponseField('nextStep', 'string', NextStepFieldLbl));
        Response.Add('contentType', 'text/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Provides GetExamples for the public preview contract.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    var
        TitleLbl: Label 'Preview a demo journal', Comment = 'is-IS=Forskoða sýnibók';
    begin
        Examples.Add(ContractMgt.Example(TitleLbl,
            '{"type":"Sustainability.Journal.PreviewPost","data":{"templateName":"GENERAL","batchName":"DEFAULT"}}',
            '{"status":"Success","rollback":true,"entryCount":1,"entries":[{"postingDate":"2026-01-15","documentNo":"CRONUS-001","accountNo":"1000","CO2":10}],"valueEntries":[],"totals":{"CO2":10},"expectedCount":1,"nextStep":"Call Sustainability.Journal.Post with templateName GENERAL, batchName DEFAULT and expectedCount 1 to post this unchanged batch."}'));
        exit(true);
    end;

    /// <summary>Provides GetOverview for the public preview contract.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := DescriptionLbl;
        exit(true);
    end;

    /// <summary>Provides GetNotes for the public preview contract.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    var
        NotesLbl: Label 'An empty batch is PreconditionFailed. So is a batch without a number series: journalErrors then has one entry with lineNo 0 and nextStep says how to set the series. Unknown keys are refused. Hidden types remain callable when Sustainability is unconfigured. The preview never posts a ledger entry or consumes a journal line.', Locked = true;
    begin
        Notes := NotesLbl;
        exit(true);
    end;

    /// <summary>Provides GetTarget for the public preview contract.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetMetering for the public preview contract.</summary>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetRelated for the public preview contract.</summary>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetWorkflow for the public preview contract.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;
}
