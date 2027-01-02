namespace Origo.Bifrost.Sustainability;

using Microsoft.Finance.Dimension;
using Microsoft.Foundation.NoSeries;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Posting;
using Origo.Bifrost;
using System.Security.AccessControl;
using System.Security.User;

/// <summary>Creates journal lines with native field validation in one transaction, without posting.</summary>
codeunit 70009213 "Sust Jnl Create Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    TableNo = "Message Argument ori";
    InherentPermissions = X;

    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        BatchErr: Label 'The sustainability template or batch does not exist.', Comment = 'is-IS=Sniðmát eða keyrsla sjálfbærnibókar er ekki til.';
        AccountErr: Label 'The sustainability account does not exist, is blocked, or is not a posting account.', Comment = 'is-IS=Sjálfbærnireikningurinn er ekki til, er lokaður eða er ekki bókunarreikningur.';
        AmbiguousErr: Label 'A line cannot contain both manual emissions and formula inputs.', Comment = 'is-IS=Lína má ekki innihalda bæði handvirka losun og inntak fyrir formúlu.';
        ScopeErr: Label 'The account emission scope does not match the journal batch.', Comment = 'is-IS=Losunarumfang reikningsins samræmist ekki keyrslu bókarinnar.';
        PermissionErr: Label 'The Full sustainability role and journal write permissions are required.', Comment = 'is-IS=Fullt sjálfbærnihlutverk og skrifheimildir fyrir bók eru nauðsynleg.';
        InputErr: Label 'Invalid or missing value for %1.', Comment = '%1 = request key||is-IS=Ógilt gildi eða gildi vantar fyrir %1.';
        TextExpectedLbl: Label 'A text value within the documented maximum length.', Comment = 'is-IS=Textagildi innan hámarkslengdar sem lýst er í samningnum.';
        JsonStringExpectedLbl: Label 'JSON string within the documented maximum length.', Comment = 'is-IS=JSON-strengur innan hámarkslengdar sem lýst er í samningnum.';
        DateExpectedLbl: Label 'JSON string YYYY-MM-DD.', Comment = 'is-IS=JSON-strengur á sniðinu YYYY-MM-DD.';
        DecimalExpectedLbl: Label 'JSON number with a point as decimal separator.', Comment = 'is-IS=JSON-tala með punkti sem tugabrotaskilju.';
        BooleanExpectedLbl: Label 'true or false.', Comment = 'is-IS=true eða false.';
        ArrayExpectedLbl: Label 'A non-empty array of journal line objects.', Comment = 'is-IS=Fylki með einu eða fleiri bókarlínuhlutum.';
        ObjectExpectedLbl: Label 'A JSON object.', Comment = 'is-IS=JSON-hlutur.';
        MissingReceivedLbl: Label 'Not supplied.', Comment = 'is-IS=Ekki tilgreint.';
        MissingHelpLbl: Label 'A required value is missing, null or empty, lines is empty, or neither lines nor stagingId was sent.', Locked = true;
        MissingHelpFixLbl: Label 'Supply the named parameter and retry. No lines were created.', Locked = true;
        FormatHelpLbl: Label 'A request value has the wrong JSON shape or cannot convert to the documented type. templateName and batchName must be JSON strings, and createBatch must not be a number.', Locked = true;
        FormatHelpFixLbl: Label 'Correct the named parameter format and retry. No lines were created.', Locked = true;
        LengthHelpLbl: Label 'A text value or dimension code exceeds its maximum length.', Locked = true;
        LengthHelpFixLbl: Label 'Shorten the named parameter and retry. No lines were created.', Locked = true;
        OverviewHelpLbl: Label 'Creates unposted sustainability journal lines from manual emissions or formula inputs, sent in lines or as a staged file with stagingId. A retry with lines adds more lines.', Locked = true;
        BatchHelpLbl: Label 'The sustainability template or batch does not exist.', Locked = true;
        AccountHelpLbl: Label 'The sustainability account does not exist, is blocked, or is not a posting account.', Locked = true;
        AmbiguousHelpLbl: Label 'A line contains both manual emissions and formula inputs.', Locked = true;
        ScopeHelpLbl: Label 'The account emission scope does not match the journal batch.', Locked = true;
        PermissionHelpLbl: Label 'The Full sustainability role and journal write permissions are required.', Locked = true;
        FixHelpLbl: Label 'Correct the request using the contract and retry. No lines were created.', Locked = true;
        NativeHelpLbl: Label 'Business Central rejects a value or a prerequisite while the lines are created. Nothing was created.', Locked = true;
        NativeHelpFixLbl: Label 'Correct the value reported by Business Central and retry the complete request.', Locked = true;
        StagedMissingHelpLbl: Label 'A staged record has no PostingDate or AccountNo_, or the value is empty. The parameter is stagingId[n].fields.PostingDate or stagingId[n].fields.AccountNo_.', Locked = true;
        StagedAccountHelpLbl: Label 'The account of a staged record does not exist, is blocked, or is not a posting account. The parameter is stagingId[n].fields.AccountNo_.', Locked = true;
        StagedAmbiguousHelpLbl: Label 'A staged record contains both manual values and formula inputs, or a ManualInput that does not agree with them. The parameter names the field.', Locked = true;
        StagedScopeHelpLbl: Label 'The emission scope of the account of a staged record does not match the journal batch. The parameter is stagingId[n].fields.AccountNo_.', Locked = true;
        StagedHelpFixLbl: Label 'Correct the records, stage the file again and send the new stagingId. No lines were created and the staged file was kept. Several problems are reported together as InvalidLine with errors[].', Locked = true;
        StagedFixLbl: Label 'Correct the records, stage the file again and send the new stagingId. No lines were created and the staged file was kept.', Comment = 'is-IS=Leiðréttu færslurnar, vistaðu skrána aftur og sendu nýja stagingId. Engar línur voru stofnaðar og vistaða skráin var ekki notuð.';
        StagedProblemsErr: Label 'The staged records have %1 problems. No lines were created.', Comment = '%1 = number of problems, always more than one||is-IS=Fjöldi vandamála í vistuðu færslunum: %1. Engar línur voru stofnaðar.';
        StagedMixedErr: Label 'A record cannot contain both the manual value %1 and the formula input %2.', Comment = '%1 = jsonName of a manual value, %2 = jsonName of a formula input||is-IS=Færsla má ekki innihalda bæði handvirka gildið %1 og formúluinntakið %2.';
        StagedMixedExpectedLbl: Label 'Either manual values or formula inputs.', Comment = 'is-IS=Annaðhvort handvirk gildi eða inntak fyrir formúlu.';
        StagedManualInputErr: Label 'ManualInput %1 does not agree with the field %2.', Comment = '%1 = true or false, %2 = jsonName of a supplied field||is-IS=ManualInput %1 samræmist ekki reitnum %2.';
        StagedManualInputExpectedLbl: Label 'true with manual values, false with formula inputs, or no ManualInput.', Comment = 'is-IS=true með handvirkum gildum, false með inntaki fyrir formúlu, eða ekkert ManualInput.';
        StagedAccountExpectedLbl: Label 'An existing, unblocked posting account.', Comment = 'is-IS=Fyrirliggjandi, ólokaður bókunarreikningur.';
        StagedScopeExpectedLbl: Label 'An account with the same emission scope as the journal batch.', Comment = 'is-IS=Reikningur með sama losunarumfang og keyrsla bókarinnar.';
        DimensionSetErr: Label 'The dimension set %1 does not exist.', Comment = '%1 = dimension set ID||is-IS=Víddasamstæðan %1 er ekki til.';
        StagedFixedOrderTok: Label 'PostingDate, DocumentNo_, AccountNo_, Description, ManualInput, UnitofMeasure, Fuel_Electricity, Distance, CustomAmount, InstallationMultiplier, TimeFactor, EmissionCO2, EmissionCH4, EmissionN2O, EnergySourceCode, Country_RegionCode, ResponsibilityCenter', Locked = true;
        StagedManualFieldsTok: Label 'EmissionCO2,EmissionCH4,EmissionN2O,WaterIntensity,WasteIntensity,DischargedIntoWater', Locked = true;
        StagedFormulaFieldsTok: Label 'Fuel_Electricity,Distance,CustomAmount,InstallationMultiplier,TimeFactor', Locked = true;
        StagedFieldPathTok: Label 'stagingId[%1].fields.%2', Locked = true;
        PostingDateFieldTok: Label 'PostingDate', Locked = true;
        DocumentNoFieldTok: Label 'DocumentNo_', Locked = true;
        AccountNoFieldTok: Label 'AccountNo_', Locked = true;
        AccountCategoryFieldTok: Label 'AccountCategory', Locked = true;
        ManualInputFieldTok: Label 'ManualInput', Locked = true;
        DimensionSetFieldTok: Label 'DimensionSetID', Locked = true;
        StagedOutputFileTok: Label 'sustainability-journal-lines.json', Locked = true;
        MessageTypeTok: Label 'Sustainability.Journal.Create', Locked = true;
        UnknownKeyHelpLbl: Label 'A key that the contract does not list was sent, in the request data or in a line. Nothing was changed.', Locked = true;
        UnknownKeyHelpFixLbl: Label 'Remove or correct the key and retry. Send only declared parameters.', Locked = true;
        LinePathTok: Label 'lines[%1]', Locked = true;
        FieldPathTok: Label '%1.%2', Locked = true;
        FixLbl: Label 'Correct the request using the contract and retry. No lines were created.', Comment = 'is-IS=Leiðréttu beiðnina samkvæmt samningnum og reyndu aftur. Engar línur voru stofnaðar.';
        NativeFixLbl: Label 'Correct the value reported by Business Central and retry the complete request.', Comment = 'is-IS=Leiðréttu gildið sem Business Central tilgreinir og sendu alla beiðnina aftur.';
        DescriptionLbl: Label 'Creates unposted sustainability journal lines from manual emissions or formula inputs. A retry adds more lines.', MaxLength = 250, Comment = 'is-IS=Stofnar óbókaðar sjálfbærnibókarlínur með handvirkri losun eða inntaki fyrir formúlur. Endurtekning bætir við fleiri línum.';

    trigger OnRun()
    begin
        PerformWrite(Rec);
    end;

    /// <summary>Visibility is configuration plus the caller capability; hidden is not blocked.</summary>
    procedure IsEnabled(): Boolean
    var
        Configured: Codeunit "Sust Configured ori";
    begin
        exit(CanWrite() and Configured.IsConfigured());
    end;

    /// <summary>Identifies the journal line table for discovery.</summary>
    procedure GetFilterTableNo(): Integer
    begin
        exit(Database::"Sustainability Jnl. Line");
    end;

    /// <summary>Describes journal creation.</summary>
    procedure GetDescription(): Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Returns bilingual discovery keywords.</summary>
    procedure GetKeywords(): Text
    var
        KeywordsLbl: Label 'Sustainability.Journal.Create, sustainability, journal, emissions, formula, create', Comment = 'is-IS=Sustainability.Journal.Create, sjálfbærni, bók, losun, formúla, stofna';
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Describes the selection in the roster.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(GetDescription());
    end;

    /// <summary>Declares a reversible write.</summary>
    procedure GetMessageDirection(): Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Checks permissions and uses Foundation's isolated write boundary.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    var
        StagedLines: Codeunit "Staged Lines ori";
    begin
        Argument.AssertVersion1();
        Argument.AssertIsLicensed();
        if not CanWrite() then begin
            Argument.RespondWithError(Enum::"Bifrost Error Code ori"::PermissionDenied, PermissionErr, '', '', '', PermissionErr);
            exit;
        end;
        // Staged input is not caught here either: Foundation's own boundary rolls the call back and reads the record and
        // field that Staged Lines ori was working on, which RespondWithLastError cannot see.
        if Argument."Omit Commit" or StagedLines.HasStagingId(Argument.GetRequestJson()) then begin
            PerformWrite(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Sust Jnl Create Impl ori", Argument) then
            Argument.RespondWithLastError();
    end;

    local procedure CanWrite(): Boolean
    var
        Capability: Record "Sust Jnl Create Cap ori";
        JournalLine: Record "Sustainability Jnl. Line";
        JournalBatch: Record "Sustainability Jnl. Batch";
    begin
        exit(Capability.ReadPermission() and JournalLine.ReadPermission() and JournalBatch.ReadPermission() and
            CanInsert(Database::"Sustainability Jnl. Line") and CanInsert(Database::"Sustainability Jnl. Batch"));
    end;

    local procedure CanInsert(TableId: Integer): Boolean
    var
        TempPermission: Record "Expanded Permission" temporary;
        UserPermissions: Codeunit "User Permissions";
    begin
        // WritePermission also requires deletion, which this creation-only operation must not grant.
        TempPermission := UserPermissions.GetEffectivePermission(TempPermission."Object Type"::"Table Data", TableId);
        exit(TempPermission."Insert Permission" = TempPermission."Insert Permission"::Yes);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PerformWrite(var Argument: Record "Message Argument ori")
    var
        JournalTemplate: Record "Sustainability Jnl. Template";
        Batch: Record "Sustainability Jnl. Batch";
        PreviousLine: Record "Sustainability Jnl. Line";
        JournalLine: Record "Sustainability Jnl. Line";
        StagedLines: Codeunit "Staged Lines ori";
        RequestJson: JsonObject;
        Response: JsonObject;
        Lines: JsonArray;
        Results: JsonArray;
        CheckedDimensionSets: List of [Integer];
        Token: JsonToken;
        TemplateName: Code[10];
        BatchName: Code[10];
        CreateBatch: Boolean;
        BatchExists: Boolean;
        StagedInput: Boolean;
        StagedOutput: Boolean;
        NextLineNo: Integer;
        LineIndex: Integer;
        NoOfLines: Integer;
    begin
        if not CanWrite() then
            Error(PermissionErr);
        RequestJson := Argument.GetRequestJson();
        if not CheckBatchInput(RequestJson, Argument) then
            exit;
        if not StagedLines.ReadOutput(RequestJson, StagedOutput, Argument) then
            exit;
        StagedInput := StagedLines.HasStagingId(RequestJson);
        if StagedInput then begin
            if not StagedLines.Load(RequestJson, NoOfLines, Argument) then
                exit;
        end else
            if not CheckLinesInput(RequestJson, Lines, Argument) then
                exit;
        TemplateName := CopyStr(ReadText(RequestJson, 'templateName', 10, true), 1, 10);
        BatchName := CopyStr(ReadText(RequestJson, 'batchName', 10, true), 1, 10);
        if RequestJson.Get('createBatch', Token) then
            CreateBatch := Token.AsValue().AsBoolean();
        if not JournalTemplate.Get(TemplateName) then begin
            Refuse(Argument, 'BatchNotFound', BatchErr);
            exit;
        end;
        BatchExists := Batch.Get(TemplateName, BatchName);
        if not BatchExists then begin
            if not CreateBatch then begin
                Refuse(Argument, 'BatchNotFound', BatchErr);
                exit;
            end;
            Batch.Init();
            Batch.Validate("Journal Template Name", TemplateName);
            Batch.Validate(Name, BatchName);
            Batch.Validate(Description, JournalTemplate.Description);
        end;
        // Refusals below are read-only and precede ALL writes, including batch/dimension creation.
        if StagedInput then begin
            if not StagedLines.Precheck(Database::"Sustainability Jnl. Line", Argument) then
                exit;
            if not CheckStagedRecords(StagedLines, NoOfLines, Batch, Argument) then
                exit;
        end else begin
            NoOfLines := Lines.Count();
            foreach Token in Lines do
                if not CheckLine(Token.AsObject(), Batch, Argument) then
                    exit;
        end;
        if not BatchExists then
            Batch.Insert(true);
        PreviousLine.LockTable();
        PreviousLine.SetRange("Journal Template Name", TemplateName);
        PreviousLine.SetRange("Journal Batch Name", BatchName);
        if PreviousLine.FindLast() then
            NextLineNo := PreviousLine."Line No.";
        for LineIndex := 1 to NoOfLines do begin
            NextLineNo += 10000;
            if StagedInput then
                CreateStagedLine(StagedLines, LineIndex, Batch, PreviousLine, NextLineNo, CheckedDimensionSets, JournalLine, Argument)
            else begin
                Argument.SetErrorContext('lines', DescriptionLbl, NativeFixLbl);
                Lines.Get(LineIndex - 1, Token);
                CreateLine(Token.AsObject(), Batch, PreviousLine, NextLineNo, JournalLine);
            end;
            Results.Add(LineResult(JournalLine));
            PreviousLine := JournalLine;
        end;
        // Last write of the staged input, in the same transaction: any later error brings the file back.
        if StagedInput then
            StagedLines.Consume(Argument);
        Argument.ClearErrorContext();
        Response.Add('status', 'Success');
        if StagedOutput then begin
            StagedLines.AddStagedOutput(Results, StagedOutputFileTok, MessageTypeTok, Response);
            Response.Add('noOfRecords', NoOfLines);
        end else
            Response.Add('lines', Results);
        if StagedInput then
            Response.Add('stagingConsumed', true);
        Argument.SetResponseJson(Response);
        Argument."Content Type" := 'text/json';
    end;

    local procedure CheckBatchInput(RequestJson: JsonObject; var Argument: Record "Message Argument ori"): Boolean
    begin
        if not CheckRootType(RequestJson, 'templateName', false, Argument) then
            exit(false);
        if not CheckValue(RequestJson, 'templateName', 'templateName', 'text', 10, true, Argument) then
            exit(false);
        if not CheckRootType(RequestJson, 'batchName', false, Argument) then
            exit(false);
        if not CheckValue(RequestJson, 'batchName', 'batchName', 'text', 10, true, Argument) then
            exit(false);
        if not CheckRootType(RequestJson, 'createBatch', true, Argument) then
            exit(false);
        exit(CheckValue(RequestJson, 'createBatch', 'createBatch', 'boolean', 0, false, Argument));
    end;

    /// <summary>Accepts a JSON string, and true or false when Boolean values are allowed. CheckValue answers for a missing key, null and failed conversions.</summary>
    local procedure CheckRootType(RequestJson: JsonObject; FieldName: Text; AllowBoolean: Boolean; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
        Received: Text;
        Expected: Text;
    begin
        if not RequestJson.Get(FieldName, Token) then
            exit(true);
        Received := ReceivedText(Token);
        if (Received = 'null') or Received.StartsWith('"') then
            exit(true);
        if AllowBoolean and (Received in ['true', 'false']) then
            exit(true);
        Expected := JsonStringExpectedLbl;
        if AllowBoolean then
            Expected := BooleanExpectedLbl;
        exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameterFormat, FieldName, Received, Expected));
    end;

    local procedure CheckLinesInput(RequestJson: JsonObject; var Lines: JsonArray; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
        LineIndex: Integer;
        Path: Text;
    begin
        if not RequestJson.Get('lines', Token) then
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, 'lines', MissingReceivedLbl, ArrayExpectedLbl));
        if Token.IsValue() then
            if Token.AsValue().IsNull() then
                exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, 'lines', ReceivedText(Token), ArrayExpectedLbl));
        if not Token.IsArray() then
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameterFormat, 'lines', ReceivedText(Token), ArrayExpectedLbl));
        Lines := Token.AsArray();
        if Lines.Count() = 0 then
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, 'lines', ReceivedText(Token), ArrayExpectedLbl));
        LineIndex := 0;
        foreach Token in Lines do begin
            Path := StrSubstNo(LinePathTok, LineIndex);
            if not Token.IsObject() then
                exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameterFormat, Path, ReceivedText(Token), ObjectExpectedLbl));
            if not CheckLineInput(Token.AsObject(), Path, Argument) then
                exit(false);
            LineIndex += 1;
        end;
        exit(true);
    end;

    local procedure CheckLineInput(LineJson: JsonObject; Path: Text; var Argument: Record "Message Argument ori"): Boolean
    var
        Dimensions: JsonObject;
        Token: JsonToken;
        FieldName: Text;
        DimensionPath: Text;
        DimensionCode: Text;
        DimensionReceived: Text;
        DimensionValue: JsonValue;
    begin
        if not CheckValue(LineJson, 'postingDate', Path + '.postingDate', 'date', 0, true, Argument) then
            exit(false);
        if not CheckValue(LineJson, 'accountNo', Path + '.accountNo', 'text', 20, true, Argument) then
            exit(false);
        foreach FieldName in LineJson.Keys() do
            case FieldName of
                'documentNo', 'energySourceCode':
                    if not CheckValue(LineJson, FieldName, StrSubstNo(FieldPathTok, Path, FieldName), 'text', 20, false, Argument) then
                        exit(false);
                'description':
                    if not CheckValue(LineJson, FieldName, StrSubstNo(FieldPathTok, Path, FieldName), 'text', 100, false, Argument) then
                        exit(false);
                'unitOfMeasure', 'countryRegionCode', 'responsibilityCenter':
                    if not CheckValue(LineJson, FieldName, StrSubstNo(FieldPathTok, Path, FieldName), 'text', 10, false, Argument) then
                        exit(false);
                'fuelOrElectricity', 'distance', 'customAmount', 'installationMultiplier', 'timeFactor', 'emissionCO2', 'emissionCH4', 'emissionN2O':
                    if not CheckValue(LineJson, FieldName, StrSubstNo(FieldPathTok, Path, FieldName), 'decimal', 0, false, Argument) then
                        exit(false);
                'dimensions':
                    begin
                        LineJson.Get(FieldName, Token);
                        DimensionPath := Path + '.dimensions';
                        if not Token.IsObject() then
                            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameterFormat, DimensionPath, ReceivedText(Token), ObjectExpectedLbl));
                        Dimensions := Token.AsObject();
                        foreach DimensionCode in Dimensions.Keys() do begin
                            if (DimensionCode = '') or (StrLen(DimensionCode) > 20) then begin
                                DimensionValue.SetValue(DimensionCode);
                                DimensionValue.WriteTo(DimensionReceived);
                                exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, DimensionPath, DimensionReceived, TextExpectedLbl));
                            end;
                            if not CheckValue(Dimensions, DimensionCode, StrSubstNo(FieldPathTok, DimensionPath, DimensionCode), 'text', 20, true, Argument) then
                                exit(false);
                        end;
                    end;
            end;
        exit(true);
    end;

    local procedure CheckValue(ObjectJson: JsonObject; FieldName: Text; Path: Text; Kind: Text; MaxLength: Integer; Required: Boolean; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
        Value: Text;
        Expected: Text;
    begin
        Expected := ExpectedText(Kind);
        if not ObjectJson.Get(FieldName, Token) then begin
            if Required then
                exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, Path, MissingReceivedLbl, Expected));
            exit(true);
        end;
        if Token.IsValue() then
            if Token.AsValue().IsNull() and Required then
                exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, Path, ReceivedText(Token), Expected));
        if not TryConvert(Token, Kind, Value) then begin
            ClearLastError();
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameterFormat, Path, ReceivedText(Token), Expected));
        end;
        if Required and (Value = '') then
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::MissingParameter, Path, ReceivedText(Token), Expected));
        if (MaxLength > 0) and (StrLen(Value) > MaxLength) then
            exit(InputRefusal(Argument, Enum::"Bifrost Error Code ori"::InvalidParameter, Path, ReceivedText(Token), Expected));
        exit(true);
    end;

    [TryFunction]
    local procedure TryConvert(Token: JsonToken; Kind: Text; var Value: Text)
    var
        DateValue: Date;
        DecimalValue: Decimal;
        BooleanValue: Boolean;
    begin
        // Match the write phase's native JSON conversions; do not tighten accepted scalar formats.
        // Only templateName, batchName and createBatch are stricter: CheckRootType refuses their wrong JSON types first.
        case Kind of
            'date':
                begin
                    DateValue := Token.AsValue().AsDate();
                    Value := Format(DateValue, 0, 9);
                end;
            'decimal':
                begin
                    DecimalValue := Token.AsValue().AsDecimal();
                    Value := Format(DecimalValue, 0, 9);
                end;
            'boolean':
                begin
                    BooleanValue := Token.AsValue().AsBoolean();
                    Value := Format(BooleanValue, 0, 9);
                end;
            else
                Value := Token.AsValue().AsText();
        end;
    end;

    local procedure ExpectedText(Kind: Text): Text
    begin
        case Kind of
            'date':
                exit(DateExpectedLbl);
            'decimal':
                exit(DecimalExpectedLbl);
            'boolean':
                exit(BooleanExpectedLbl);
            else
                exit(TextExpectedLbl);
        end;
    end;

    local procedure ReceivedText(Token: JsonToken) Value: Text
    begin
        Token.WriteTo(Value);
    end;

    local procedure InputRefusal(var Argument: Record "Message Argument ori"; Code: Enum "Bifrost Error Code ori"; Path: Text; Received: Text; Expected: Text): Boolean
    begin
        Argument.RespondWithError(Code, StrSubstNo(InputErr, Path), Path, Received, Expected, FixLbl);
        exit(false);
    end;

    local procedure CheckLine(LineJson: JsonObject; Batch: Record "Sustainability Jnl. Batch"; var Argument: Record "Message Argument ori"): Boolean
    var
        Account: Record "Sustainability Account";
        AccountNo: Code[20];
    begin
        if HasManual(LineJson) and HasFormula(LineJson) then begin
            Refuse(Argument, 'AmbiguousInput', AmbiguousErr);
            exit(false);
        end;
        AccountNo := CopyStr(ReadText(LineJson, 'accountNo', 20, true), 1, 20);
        if not GetPostingAccount(AccountNo, Account) then begin
            Refuse(Argument, 'InvalidAccount', AccountErr);
            exit(false);
        end;
        if not ScopeMatchesBatch(Account, Batch) then begin
            Refuse(Argument, 'ScopeMismatch', ScopeErr);
            exit(false);
        end;
        exit(true);
    end;

    local procedure GetPostingAccount(AccountNo: Code[20]; var Account: Record "Sustainability Account"): Boolean
    begin
        if not Account.Get(AccountNo) then
            exit(false);
        exit(not Account.Blocked and (Account."Account Type" = Account."Account Type"::Posting));
    end;

    local procedure ScopeMatchesBatch(Account: Record "Sustainability Account"; Batch: Record "Sustainability Jnl. Batch"): Boolean
    var
        Category: Record "Sustain. Account Category";
    begin
        if Batch."Emission Scope" = Batch."Emission Scope"::" " then
            exit(true);
        if not Category.Get(Account.Category) then
            exit(true);
        exit(Batch."Emission Scope" = Category."Emission Scope");
    end;

    // The app's own checks of the lines array, over every staged record and before the first write. All problems are answered together.
    local procedure CheckStagedRecords(var StagedLines: Codeunit "Staged Lines ori"; NoOfRecords: Integer; Batch: Record "Sustainability Jnl. Batch"; var Argument: Record "Message Argument ori"): Boolean
    var
        FieldsJson: JsonObject;
        RecordIndex: Integer;
        NoOfProblems: Integer;
    begin
        for RecordIndex := 1 to NoOfRecords do begin
            FieldsJson := StagedLines.GetRecord(RecordIndex, Argument);
            if StagedDate(FieldsJson, PostingDateFieldTok) = 0D then begin
                AddStagedMissing(FieldsJson, RecordIndex, PostingDateFieldTok, DateExpectedLbl, Argument);
                NoOfProblems += 1;
            end;
            if not CheckStagedAccount(FieldsJson, RecordIndex, Batch, Argument) then
                NoOfProblems += 1;
            if not CheckStagedInputMode(FieldsJson, RecordIndex, Argument) then
                NoOfProblems += 1;
        end;
        if NoOfProblems = 0 then
            exit(true);
        Argument.RespondWithCollectedErrors(Enum::"Bifrost Error Code ori"::InvalidLine, StrSubstNo(StagedProblemsErr, NoOfProblems));
        exit(false);
    end;

    local procedure CheckStagedAccount(FieldsJson: JsonObject; RecordIndex: Integer; Batch: Record "Sustainability Jnl. Batch"; var Argument: Record "Message Argument ori"): Boolean
    var
        Account: Record "Sustainability Account";
        AccountNo: Code[20];
        Path: Text;
    begin
        AccountNo := CopyStr(StagedText(FieldsJson, AccountNoFieldTok), 1, MaxStrLen(AccountNo));
        if AccountNo = '' then begin
            AddStagedMissing(FieldsJson, RecordIndex, AccountNoFieldTok, StagedAccountExpectedLbl, Argument);
            exit(false);
        end;
        Path := StrSubstNo(StagedFieldPathTok, RecordIndex, AccountNoFieldTok);
        if not GetPostingAccount(AccountNo, Account) then begin
            Argument.AddError(Enum::"Bifrost Error Code ori"::InvalidParameter, AccountErr, Path, AccountNo, StagedAccountExpectedLbl, StagedFixLbl);
            exit(false);
        end;
        if not ScopeMatchesBatch(Account, Batch) then begin
            Argument.AddError(Enum::"Bifrost Error Code ori"::PreconditionFailed, ScopeErr, Path, AccountNo, StagedScopeExpectedLbl, StagedFixLbl);
            exit(false);
        end;
        exit(true);
    end;

    local procedure CheckStagedInputMode(FieldsJson: JsonObject; RecordIndex: Integer; var Argument: Record "Message Argument ori"): Boolean
    var
        ManualField: Text;
        FormulaField: Text;
        ManualInput: Boolean;
    begin
        ManualField := FirstSuppliedField(FieldsJson, StagedManualFieldsTok);
        FormulaField := FirstSuppliedField(FieldsJson, StagedFormulaFieldsTok);
        if (ManualField <> '') and (FormulaField <> '') then begin
            Argument.AddError(Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(StagedMixedErr, ManualField, FormulaField), StrSubstNo(StagedFieldPathTok, RecordIndex, FormulaField),
                StagedText(FieldsJson, FormulaField), StagedMixedExpectedLbl, StagedFixLbl);
            exit(false);
        end;
        if not FieldsJson.Contains(ManualInputFieldTok) or (ManualField + FormulaField = '') then
            exit(true);
        ManualInput := StagedBoolean(FieldsJson, ManualInputFieldTok);
        if ManualInput = (ManualField <> '') then
            exit(true);
        Argument.AddError(Enum::"Bifrost Error Code ori"::InvalidParameter, StrSubstNo(StagedManualInputErr, Format(ManualInput, 0, 9), ManualField + FormulaField),
            StrSubstNo(StagedFieldPathTok, RecordIndex, ManualInputFieldTok), Format(ManualInput, 0, 9), StagedManualInputExpectedLbl, StagedFixLbl);
        exit(false);
    end;

    local procedure AddStagedMissing(FieldsJson: JsonObject; RecordIndex: Integer; FieldName: Text; Expected: Text; var Argument: Record "Message Argument ori")
    var
        Token: JsonToken;
        Path: Text;
        Received: Text;
    begin
        Path := StrSubstNo(StagedFieldPathTok, RecordIndex, FieldName);
        Received := MissingReceivedLbl;
        if FieldsJson.Get(FieldName, Token) then
            Received := ReceivedText(Token);
        Argument.AddError(Enum::"Bifrost Error Code ori"::MissingParameter, StrSubstNo(InputErr, Path), Path, Received, Expected, StagedFixLbl);
    end;

    // By key presence, as in the lines array: a supplied zero counts.
    local procedure FirstSuppliedField(FieldsJson: JsonObject; FieldNames: Text): Text
    var
        FieldName: Text;
    begin
        foreach FieldName in FieldNames.Split(',') do
            if FieldsJson.Contains(FieldName) then
                exit(FieldName);
        exit('');
    end;

    // The staged readers run after Precheck, which has refused null and every value that cannot be read as its field type.
    local procedure StagedText(FieldsJson: JsonObject; FieldName: Text): Text
    var
        Token: JsonToken;
    begin
        if not FieldsJson.Get(FieldName, Token) then
            exit('');
        exit(Token.AsValue().AsText());
    end;

    local procedure StagedDate(FieldsJson: JsonObject; FieldName: Text) Value: Date
    begin
        if not Evaluate(Value, StagedText(FieldsJson, FieldName), 9) then
            Value := 0D;
    end;

    local procedure StagedBoolean(FieldsJson: JsonObject; FieldName: Text) Value: Boolean
    begin
        if not Evaluate(Value, StagedText(FieldsJson, FieldName), 9) then
            Value := false;
    end;

    local procedure HasManual(LineJson: JsonObject): Boolean
    begin
        exit(LineJson.Contains('emissionCO2') or LineJson.Contains('emissionCH4') or LineJson.Contains('emissionN2O'));
    end;

    local procedure HasFormula(LineJson: JsonObject): Boolean
    begin
        exit(LineJson.Contains('fuelOrElectricity') or LineJson.Contains('distance') or LineJson.Contains('customAmount') or LineJson.Contains('installationMultiplier') or LineJson.Contains('timeFactor'));
    end;

    local procedure CreateLine(LineJson: JsonObject; Batch: Record "Sustainability Jnl. Batch"; PreviousLine: Record "Sustainability Jnl. Line"; LineNo: Integer; var JournalLine: Record "Sustainability Jnl. Line")
    var
        Token: JsonToken;
        PostingDate: Date;
        DocumentNo: Code[20];
    begin
        InitLine(Batch, LineNo, JournalLine);
        if not LineJson.Get('postingDate', Token) then
            Error(InputErr, 'postingDate');
        PostingDate := Token.AsValue().AsDate();
        JournalLine.Validate("Posting Date", PostingDate);
        JournalLine.TestField("Posting Date");
        DocumentNo := CopyStr(ReadText(LineJson, 'documentNo', 20, false), 1, 20);
        if DocumentNo = '' then
            DocumentNo := DefaultDocumentNo(Batch, PreviousLine, PostingDate);
        JournalLine.Validate("Document No.", DocumentNo);
        JournalLine.TestField("Document No.");
        JournalLine.Validate("Source Code", Batch."Source Code");
        JournalLine.Validate("Reason Code", Batch."Reason Code");
        JournalLine.Validate("Account No.", CopyStr(ReadText(LineJson, 'accountNo', 20, true), 1, 20));
        if LineJson.Contains('description') then
            JournalLine.Validate(Description, CopyStr(ReadText(LineJson, 'description', 100, false), 1, 100));
        JournalLine.Validate("Manual Input", HasManual(LineJson));
        if LineJson.Contains('unitOfMeasure') then
            JournalLine.Validate("Unit of Measure", CopyStr(ReadText(LineJson, 'unitOfMeasure', 10, false), 1, 10));
        if LineJson.Get('fuelOrElectricity', Token) then
            JournalLine.Validate("Fuel/Electricity", Token.AsValue().AsDecimal());
        if LineJson.Get('distance', Token) then
            JournalLine.Validate("Distance", Token.AsValue().AsDecimal());
        if LineJson.Get('customAmount', Token) then
            JournalLine.Validate("Custom Amount", Token.AsValue().AsDecimal());
        if LineJson.Get('installationMultiplier', Token) then
            JournalLine.Validate("Installation Multiplier", Token.AsValue().AsDecimal());
        if LineJson.Get('timeFactor', Token) then
            JournalLine.Validate("Time Factor", Token.AsValue().AsDecimal());
        if LineJson.Get('emissionCO2', Token) then
            JournalLine.Validate("Emission CO2", Token.AsValue().AsDecimal());
        if LineJson.Get('emissionCH4', Token) then
            JournalLine.Validate("Emission CH4", Token.AsValue().AsDecimal());
        if LineJson.Get('emissionN2O', Token) then
            JournalLine.Validate("Emission N2O", Token.AsValue().AsDecimal());
        if LineJson.Contains('energySourceCode') then
            JournalLine.Validate("Energy Source Code", CopyStr(ReadText(LineJson, 'energySourceCode', 20, false), 1, 20));
        if LineJson.Contains('countryRegionCode') then
            JournalLine.Validate("Country/Region Code", CopyStr(ReadText(LineJson, 'countryRegionCode', 10, false), 1, 10));
        if LineJson.Contains('responsibilityCenter') then
            JournalLine.Validate("Responsibility Center", CopyStr(ReadText(LineJson, 'responsibilityCenter', 10, false), 1, 10));
        if LineJson.Get('dimensions', Token) then
            ApplyDimensions(Token.AsObject(), JournalLine);
        JournalLine.Insert(true);
    end;

    local procedure InitLine(Batch: Record "Sustainability Jnl. Batch"; LineNo: Integer; var JournalLine: Record "Sustainability Jnl. Line")
    begin
        Clear(JournalLine);
        JournalLine.Init();
        JournalLine.Validate("Journal Template Name", Batch."Journal Template Name");
        JournalLine.Validate("Journal Batch Name", Batch.Name);
        JournalLine.Validate("Line No.", LineNo);
    end;

    local procedure DefaultDocumentNo(Batch: Record "Sustainability Jnl. Batch"; PreviousLine: Record "Sustainability Jnl. Line"; PostingDate: Date): Code[20]
    var
        NoSeriesBatch: Codeunit "No. Series - Batch";
    begin
        if Batch."No Series" = '' then
            exit('');
        if PreviousLine."Document No." = '' then
            exit(NoSeriesBatch.PeekNextNo(Batch."No Series", PostingDate));
        exit(NoSeriesBatch.SimulateGetNextNo(Batch."No Series", PostingDate, PreviousLine."Document No."));
    end;

    local procedure CreateStagedLine(var StagedLines: Codeunit "Staged Lines ori"; RecordIndex: Integer; Batch: Record "Sustainability Jnl. Batch"; PreviousLine: Record "Sustainability Jnl. Line"; LineNo: Integer; var CheckedDimensionSets: List of [Integer]; var JournalLine: Record "Sustainability Jnl. Line"; var Argument: Record "Message Argument ori")
    var
        SustainabilityJournalMgt: Codeunit "Sustainability Journal Mgt.";
        LineRecordRef: RecordRef;
        FieldsJson: JsonObject;
        DocumentNo: Code[20];
    begin
        StagedLines.SetRecordContext(RecordIndex, Argument);
        FieldsJson := StagedLines.GetRecord(RecordIndex, Argument);
        InitLine(Batch, LineNo, JournalLine);
        SetStagedFieldContext(RecordIndex, PostingDateFieldTok, Argument);
        JournalLine.Validate("Posting Date", StagedDate(FieldsJson, PostingDateFieldTok));
        SetStagedFieldContext(RecordIndex, DocumentNoFieldTok, Argument);
        DocumentNo := CopyStr(StagedText(FieldsJson, DocumentNoFieldTok), 1, MaxStrLen(DocumentNo));
        if DocumentNo = '' then
            DocumentNo := DefaultDocumentNo(Batch, PreviousLine, JournalLine."Posting Date");
        JournalLine.Validate("Document No.", DocumentNo);
        JournalLine.TestField("Document No.");
        StagedLines.SetRecordContext(RecordIndex, Argument);
        JournalLine.Validate("Source Code", Batch."Source Code");
        JournalLine.Validate("Reason Code", Batch."Reason Code");
        SetStagedFieldContext(RecordIndex, AccountNoFieldTok, Argument);
        JournalLine.Validate("Account No.", CopyStr(StagedText(FieldsJson, AccountNoFieldTok), 1, MaxStrLen(JournalLine."Account No.")));
        // Manual Input clears the formula inputs and recalculates, so it is set before Apply and never after it.
        SetStagedFieldContext(RecordIndex, ManualInputFieldTok, Argument);
        JournalLine.Validate("Manual Input", IsStagedManual(FieldsJson));

        LineRecordRef.GetTable(JournalLine);
        StagedLines.Apply(LineRecordRef, RecordIndex, StagedFixedOrder(), Argument);
        LineRecordRef.SetTable(JournalLine);
        LineRecordRef.Close();

        if JournalLine."Document No." = '' then begin
            // The record sent a blank number: the default of the batch number series stays, as in the lines array.
            SetStagedFieldContext(RecordIndex, DocumentNoFieldTok, Argument);
            JournalLine.Validate("Document No.", DocumentNo);
        end;
        if FieldsJson.Contains(AccountCategoryFieldTok) then begin
            // The scope check before the first write used the category of the account; the record replaced it.
            SetStagedFieldContext(RecordIndex, AccountCategoryFieldTok, Argument);
            SustainabilityJournalMgt.CheckScopeMatchWithBatch(JournalLine);
        end;
        StagedLines.SetRecordContext(RecordIndex, Argument);
        if FieldsJson.Contains(DimensionSetFieldTok) then
            SetStagedFieldContext(RecordIndex, DimensionSetFieldTok, Argument);
        CheckDimensionSet(JournalLine."Dimension Set ID", CheckedDimensionSets);
        StagedLines.SetRecordContext(RecordIndex, Argument);
        JournalLine.Insert(true);
    end;

    local procedure SetStagedFieldContext(RecordIndex: Integer; FieldName: Text; var Argument: Record "Message Argument ori")
    begin
        Argument.SetErrorContext(StrSubstNo(StagedFieldPathTok, RecordIndex, FieldName), '', NativeFixLbl);
    end;

    local procedure IsStagedManual(FieldsJson: JsonObject): Boolean
    begin
        if FirstSuppliedField(FieldsJson, StagedManualFieldsTok) <> '' then
            exit(true);
        if FirstSuppliedField(FieldsJson, StagedFormulaFieldsTok) <> '' then
            exit(false);
        exit(StagedBoolean(FieldsJson, ManualInputFieldTok));
    end;

    // The order of the lines array; StagedFixedOrderTok documents it in the help.
    local procedure StagedFixedOrder() FixedOrder: List of [Integer]
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        FixedOrder.Add(JournalLine.FieldNo("Posting Date"));
        FixedOrder.Add(JournalLine.FieldNo("Document No."));
        FixedOrder.Add(JournalLine.FieldNo("Account No."));
        FixedOrder.Add(JournalLine.FieldNo(Description));
        FixedOrder.Add(JournalLine.FieldNo("Manual Input"));
        FixedOrder.Add(JournalLine.FieldNo("Unit of Measure"));
        FixedOrder.Add(JournalLine.FieldNo("Fuel/Electricity"));
        FixedOrder.Add(JournalLine.FieldNo(Distance));
        FixedOrder.Add(JournalLine.FieldNo("Custom Amount"));
        FixedOrder.Add(JournalLine.FieldNo("Installation Multiplier"));
        FixedOrder.Add(JournalLine.FieldNo("Time Factor"));
        FixedOrder.Add(JournalLine.FieldNo("Emission CO2"));
        FixedOrder.Add(JournalLine.FieldNo("Emission CH4"));
        FixedOrder.Add(JournalLine.FieldNo("Emission N2O"));
        FixedOrder.Add(JournalLine.FieldNo("Energy Source Code"));
        FixedOrder.Add(JournalLine.FieldNo("Country/Region Code"));
        FixedOrder.Add(JournalLine.FieldNo("Responsibility Center"));
    end;

    local procedure CheckDimensionSet(DimensionSetId: Integer; var CheckedDimensionSets: List of [Integer])
    var
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
    begin
        if (DimensionSetId = 0) or CheckedDimensionSets.Contains(DimensionSetId) then
            exit;
        DimMgt.GetDimensionSet(TempDimSetEntry, DimensionSetId);
        if not TempDimSetEntry.FindSet() then
            Error(DimensionSetErr, DimensionSetId);
        repeat
            CheckDimensionValue(TempDimSetEntry."Dimension Code", TempDimSetEntry."Dimension Value Code");
        until TempDimSetEntry.Next() = 0;
        if not DimMgt.CheckDimIDComb(DimensionSetId) then
            Error(DimMgt.GetDimCombErr());
        CheckedDimensionSets.Add(DimensionSetId);
    end;

    local procedure CheckDimensionValue(DimensionCode: Code[20]; ValueCode: Code[20])
    var
        Dimension: Record Dimension;
        DimensionValue: Record "Dimension Value";
    begin
        Dimension.Get(DimensionCode);
        Dimension.TestField(Blocked, false);
        DimensionValue.Get(DimensionCode, ValueCode);
        DimensionValue.TestField(Blocked, false);
        DimensionValue.TestField("Dimension Value Type", DimensionValue."Dimension Value Type"::Standard);
    end;

    local procedure ApplyDimensions(Dimensions: JsonObject; var JournalLine: Record "Sustainability Jnl. Line")
    var
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
        DimensionCode: Text;
        ValueCode: Code[20];
    begin
        DimMgt.GetDimensionSet(TempDimSetEntry, JournalLine."Dimension Set ID");
        foreach DimensionCode in Dimensions.Keys() do begin
            if (DimensionCode = '') or (StrLen(DimensionCode) > 20) then
                Error(InputErr, 'dimensions');
            ValueCode := CopyStr(ReadText(Dimensions, DimensionCode, 20, true), 1, 20);
            CheckDimensionValue(CopyStr(DimensionCode, 1, 20), ValueCode);
            if TempDimSetEntry.Get(JournalLine."Dimension Set ID", DimensionCode) then
                TempDimSetEntry.Delete();
            TempDimSetEntry.Init();
            TempDimSetEntry."Dimension Set ID" := JournalLine."Dimension Set ID";
            TempDimSetEntry.Validate("Dimension Code", CopyStr(DimensionCode, 1, 20));
            TempDimSetEntry.Validate("Dimension Value Code", ValueCode);
            TempDimSetEntry.Insert();
        end;
        JournalLine.Validate("Dimension Set ID", DimMgt.GetDimensionSetID(TempDimSetEntry));
        if not DimMgt.CheckDimIDComb(JournalLine."Dimension Set ID") then
            Error(DimMgt.GetDimCombErr());
    end;

    local procedure LineResult(JournalLine: Record "Sustainability Jnl. Line") Result: JsonObject
    var
        Category: Record "Sustain. Account Category";
        PostMgt: Codeunit "Sustainability Post Mgt";
        CO2e: Decimal;
        CarbonFee: Decimal;
    begin
        Category.Get(JournalLine."Account Category");
        // This public Microsoft procedure only reads emission factors; it does not post or write a ledger entry.
        PostMgt.UpdateCarbonFeeEmissionValues(Category."Emission Scope", JournalLine."Posting Date", JournalLine."Country/Region Code",
            JournalLine."Emission CO2", JournalLine."Emission N2O", JournalLine."Emission CH4", CO2e, CarbonFee);
        Result.Add('lineNo', JournalLine."Line No.");
        Result.Add('CO2', JournalLine."Emission CO2");
        Result.Add('CH4', JournalLine."Emission CH4");
        Result.Add('N2O', JournalLine."Emission N2O");
        Result.Add('CO2e', CO2e);
    end;

    local procedure ReadText(ObjectJson: JsonObject; ParameterName: Text; MaxLength: Integer; Required: Boolean) Value: Text
    var
        Token: JsonToken;
    begin
        if ObjectJson.Get(ParameterName, Token) then begin
            if not Token.IsValue() then
                Error(InputErr, ParameterName);
            if Token.AsValue().IsNull() then
                Error(InputErr, ParameterName);
            Value := Token.AsValue().AsText();
        end;
        if (StrLen(Value) > MaxLength) or (Required and (Value = '')) then
            Error(InputErr, ParameterName);
    end;

    local procedure Refuse(var Argument: Record "Message Argument ori"; Reason: Text; Message: Text)
    var
        Response: JsonObject;
    begin
        Argument.RespondWithError(RefusalCode(Reason), Message, '', '', '', FixLbl);
        Response := Argument.GetResponseJson();
        Response.Add('reason', Reason);
        Argument.SetResponseJson(Response);
    end;

    local procedure RefusalCode(Reason: Text): Enum "Bifrost Error Code ori"
    begin
        case Reason of
            'BatchNotFound':
                exit(Enum::"Bifrost Error Code ori"::RecordNotFound);
            'InvalidAccount', 'AmbiguousInput':
                exit(Enum::"Bifrost Error Code ori"::InvalidParameter);
            else
                exit(Enum::"Bifrost Error Code ori"::PreconditionFailed);
        end;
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

    /// <summary>Identifies the template and batch by exact key.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        Target.Add(ContractMgt.TargetEntry('data.templateName + data.batchName', 'code', OverviewHelpLbl));
        exit(true);
    end;

    /// <summary>Declares every supported request key, including nested line keys.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        StagedLines: Codeunit "Staged Lines ori";
        Children: JsonArray;
        LinesParameter: JsonObject;
        P0Lbl: Label 'Existing journal template, maximum 10 characters.', Locked = true;
        P1Lbl: Label 'Journal batch, maximum 10 characters.', Locked = true;
        P2Lbl: Label 'Create a missing batch under the existing template. Defaults to false. The new batch has no number series; set one on it before preview or posting.', Locked = true;
        P3Lbl: Label 'Nonempty array of lines. Send exactly one of lines and stagingId. The complete request succeeds or rolls back.', Locked = true;
        P4Lbl: Label 'Posting date in YYYY-MM-DD format.', Locked = true;
        P5Lbl: Label 'Document number, maximum 20 characters. Defaults from the batch number series at the posting date. Required when there is no series.', Locked = true;
        P6Lbl: Label 'Unblocked posting account with direct posting enabled. Maximum 20 characters.', Locked = true;
        P7Lbl: Label 'Description, maximum 100 characters; defaults from the account.', Locked = true;
        P8Lbl: Label 'Manual CO2 emission. Cannot be combined with formula inputs.', Locked = true;
        P9Lbl: Label 'Manual CH4 emission. Cannot be combined with formula inputs.', Locked = true;
        P10Lbl: Label 'Manual N2O emission. Cannot be combined with formula inputs.', Locked = true;
        P11Lbl: Label 'Fuel or electricity input for the account category formula.', Locked = true;
        P12Lbl: Label 'Distance input for the account category formula.', Locked = true;
        P13Lbl: Label 'Custom amount for the account category formula.', Locked = true;
        P14Lbl: Label 'Installation multiplier; defaults to 1.', Locked = true;
        P15Lbl: Label 'Time factor, at most 1; defaults to zero.', Locked = true;
        P16Lbl: Label 'Existing unit of measure, maximum 10 characters. Valid for manual and formula lines.', Locked = true;
        P17Lbl: Label 'Existing energy source code, maximum 20 characters.', Locked = true;
        P18Lbl: Label 'Existing country or region code, maximum 10 characters.', Locked = true;
        P19Lbl: Label 'Existing responsibility center, maximum 10 characters.', Locked = true;
        P20Lbl: Label 'Dimension code to dimension value code map; both at most 20 characters. Merges with account defaults.', Locked = true;
    begin
        Children.Add(ContractMgt.Parameter('postingDate', 'string', true, P4Lbl));
        Children.Add(ContractMgt.Parameter('documentNo', 'string', false, P5Lbl));
        Children.Add(ContractMgt.Parameter('accountNo', 'string', true, P6Lbl));
        Children.Add(ContractMgt.Parameter('description', 'string', false, P7Lbl));
        Children.Add(ContractMgt.Parameter('emissionCO2', 'number', false, P8Lbl));
        Children.Add(ContractMgt.Parameter('emissionCH4', 'number', false, P9Lbl));
        Children.Add(ContractMgt.Parameter('emissionN2O', 'number', false, P10Lbl));
        Children.Add(ContractMgt.Parameter('fuelOrElectricity', 'number', false, P11Lbl));
        Children.Add(ContractMgt.Parameter('distance', 'number', false, P12Lbl));
        Children.Add(ContractMgt.Parameter('customAmount', 'number', false, P13Lbl));
        Children.Add(ContractMgt.Parameter('installationMultiplier', 'number', false, P14Lbl));
        Children.Add(ContractMgt.Parameter('timeFactor', 'number', false, P15Lbl));
        Children.Add(ContractMgt.Parameter('unitOfMeasure', 'string', false, P16Lbl));
        Children.Add(ContractMgt.Parameter('energySourceCode', 'string', false, P17Lbl));
        Children.Add(ContractMgt.Parameter('countryRegionCode', 'string', false, P18Lbl));
        Children.Add(ContractMgt.Parameter('responsibilityCenter', 'string', false, P19Lbl));
        Children.Add(ContractMgt.Parameter('dimensions', 'object', false, P20Lbl));
        Parameters.Add(ContractMgt.Parameter('templateName', 'string', true, P0Lbl));
        Parameters.Add(ContractMgt.Parameter('batchName', 'string', true, P1Lbl));
        Parameters.Add(ContractMgt.Parameter('createBatch', 'boolean', false, P2Lbl));
        LinesParameter := ContractMgt.Parameter('lines', 'array', false, P3Lbl);
        LinesParameter.Add('children', Children);
        Parameters.Add(LinesParameter);
        StagedLines.AddParameters(Parameters, StagedFixedOrderTok, '');
        exit(true);
    end;

    /// <summary>Describes returned line numbers and native emission calculations.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        StagedLines: Codeunit "Staged Lines ori";
        Fields: JsonArray;
        Children: JsonArray;
        LinesField: JsonObject;
        CountLbl: Label 'output staged: number of created lines in the new staged file.', Locked = true;
        ConsumedLbl: Label 'true when the lines came from stagingId: the staged file was used and deleted. Left out when lines was sent.', Locked = true;
        LinesLbl: Label 'Created lines in the order of the request or the staged file. Left out when output is staged; the staged file sustainability-journal-lines.json then holds the same array.', Locked = true;
        NumberLbl: Label 'Assigned journal line number.', Locked = true;
        EmissionLbl: Label 'Validated emission amount.', Locked = true;
        EquivalentLbl: Label 'CO2 equivalent from native emission factors for date, scope and country; zero when no factor exists. No posting.', Locked = true;
    begin
        Fields.Add(ContractMgt.ResponseField('status', 'string', 'Success'));
        Children.Add(ContractMgt.ResponseField('lineNo', 'integer', NumberLbl));
        Children.Add(ContractMgt.ResponseField('CO2', 'number', EmissionLbl));
        Children.Add(ContractMgt.ResponseField('CH4', 'number', EmissionLbl));
        Children.Add(ContractMgt.ResponseField('N2O', 'number', EmissionLbl));
        Children.Add(ContractMgt.ResponseField('CO2e', 'number', EquivalentLbl));
        LinesField := ContractMgt.ResponseField('lines', 'array', LinesLbl);
        LinesField.Add('children', Children);
        Fields.Add(LinesField);
        StagedLines.AddResponseFields(Fields);
        Fields.Add(ContractMgt.ResponseField('noOfRecords', 'integer', CountLbl));
        Fields.Add(ContractMgt.ResponseField('stagingConsumed', 'boolean', ConsumedLbl));
        Response.Add('contentType', 'text/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Declares named refusals and native errors with recovery instructions.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    var
        StagedLines: Codeunit "Staged Lines ori";
    begin
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::MissingParameter, MissingHelpLbl, MissingHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameterFormat, FormatHelpLbl, FormatHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameter, LengthHelpLbl, LengthHelpFixLbl));
        AddContractError(Errors, 'BatchNotFound', BatchHelpLbl);
        AddContractError(Errors, 'InvalidAccount', AccountHelpLbl);
        AddContractError(Errors, 'AmbiguousInput', AmbiguousHelpLbl);
        AddContractError(Errors, 'ScopeMismatch', ScopeHelpLbl);
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::PermissionDenied, PermissionHelpLbl, PermissionHelpLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::BusinessCentralError, NativeHelpLbl, NativeHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::UnknownParameter, UnknownKeyHelpLbl, UnknownKeyHelpFixLbl));
        StagedLines.AddErrors(Errors);
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::MissingParameter, StagedMissingHelpLbl, StagedHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameter, StagedAccountHelpLbl, StagedHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::InvalidParameter, StagedAmbiguousHelpLbl, StagedHelpFixLbl));
        Errors.Add(ContractMgt.ErrorEntry(Enum::"Bifrost Error Code ori"::PreconditionFailed, StagedScopeHelpLbl, StagedHelpFixLbl));
        exit(true);
    end;

    local procedure AddContractError(var Errors: JsonArray; Code: Text; WhenText: Text)
    var
        Entry: JsonObject;
    begin
        Entry := ContractMgt.ErrorEntry(RefusalCode(Code), WhenText, FixHelpLbl);
        Entry.Add('reason', Code);
        Errors.Add(Entry);
    end;

    /// <summary>Declares atomic writes, permissions, prerequisites and retry semantics.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
        ChangesLbl: Label 'Inserts journal lines and, with createBatch, a missing batch. Deletes the staged file of stagingId on success; output staged creates a new staged file. Standard validation can create dimension sets. No ledger posting.', Locked = true;
        PrerequisiteLbl: Label 'Existing template, valid accounts with category and subcategory, and native journal setup.', Locked = true;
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

    /// <summary>No automated workflow or posting follows creation.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides demo requests with lines, with a staged file and with staged output.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    var
        LinesExampleLbl: Label 'One line with a manual emission, sent in lines.', Locked = true;
        StagedExampleLbl: Label 'Lines from a staged file. The file holds [{"fields":{"PostingDate":"2026-01-15","DocumentNo_":"SUST0002","AccountNo_":"1000","EmissionCO2":10}},{"fields":{"PostingDate":"2026-01-15","DocumentNo_":"SUST0003","AccountNo_":"1000","Fuel_Electricity":5,"DocumentType":"Invoice"}}].', Locked = true;
        StagedOutputExampleLbl: Label 'The same staged file, with the created lines in a new staged file instead of the answer.', Locked = true;
    begin
        Examples.Add(ContractMgt.Example(LinesExampleLbl,
            '{"type":"Sustainability.Journal.Create","data":{"templateName":"GENERAL","batchName":"DEFAULT","lines":[{"postingDate":"2026-01-15","documentNo":"SUST0001","accountNo":"1000","emissionCO2":10}]}}',
            '{"status":"Success","lines":[{"lineNo":10000,"CO2":10,"CH4":0,"N2O":0,"CO2e":10}]}'));
        Examples.Add(ContractMgt.Example(StagedExampleLbl,
            '{"type":"Sustainability.Journal.Create","data":{"templateName":"GENERAL","batchName":"DEFAULT","stagingId":"11111111-2222-3333-4444-555555555555"}}',
            '{"status":"Success","lines":[{"lineNo":10000,"CO2":10,"CH4":0,"N2O":0,"CO2e":10},{"lineNo":20000,"CO2":12.5,"CH4":0,"N2O":0,"CO2e":12.5}],"stagingConsumed":true}'));
        Examples.Add(ContractMgt.Example(StagedOutputExampleLbl,
            '{"type":"Sustainability.Journal.Create","data":{"templateName":"GENERAL","batchName":"DEFAULT","stagingId":"11111111-2222-3333-4444-555555555555","output":"staged"}}',
            '{"status":"Success","staged":true,"stagingId":"66666666-7777-8888-9999-000000000000","noOfRecords":2,"stagingConsumed":true}'));
        exit(true);
    end;

    /// <summary>Provides the overview, in English as every help chapter.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := OverviewHelpLbl;
        exit(true);
    end;

    /// <summary>Documents transaction boundaries and non-idempotency.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    var
        StagedLines: Codeunit "Staged Lines ori";
        StagedNotesLbl: Label 'With stagingId, each record needs PostingDate and AccountNo_; a blank or missing DocumentNo_ defaults from the batch number series. Manual values are EmissionCO2, EmissionCH4, EmissionN2O, WaterIntensity, WasteIntensity and DischargedIntoWater; formula inputs are Fuel_Electricity, Distance, CustomAmount, InstallationMultiplier and TimeFactor. A record holds values of one group only; a supplied zero counts. ManualInput is derived from the group and may be sent only when it agrees; without either group a sent ManualInput is used, otherwise false. DimensionSetID, an ID or an array of dimensions, replaces the default dimensions of the account, while dimensions in lines merges with them; 0 or an empty array means no dimensions. A used stagingId is refused, so a retry of the same staged call adds nothing.', Locked = true;
        NotesLbl: Label 'Not idempotent: every successful retry with lines adds lines. All lines and an optional batch form one transaction. With lines, the isolated Codeunit.Run commits only on success; with stagingId, a Business Central error rolls back the complete call at the message boundary of Foundation. The handler calls no Commit. Omit Commit participates in the caller transaction and lets native errors propagate for rollback. Visibility is not an execution block. Unknown keys are refused. Unit of measure is valid in both modes.', Locked = true;
    begin
        Notes := NotesLbl + ' ' + StagedNotesLbl + ' ' + StagedLines.GetNotes();
        exit(true);
    end;
}
