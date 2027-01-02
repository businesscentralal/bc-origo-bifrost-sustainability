namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Finance.Dimension;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Origo.Bifrost;
using System.TestLibraries.Utilities;
using System.Utilities;

/// <summary>Issue 63: exercises the staged file input and the staged output of Sustainability.Journal.Create in both supported languages.</summary>
codeunit 98044 "Sust Jnl Staged Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Fixture: Codeunit "Sust Jnl Create Fixture ori";
        Assert: Codeunit "Library Assert";
        BlobStaging: Codeunit "Blob Staging ori";
        StagedFixEnuTxt: Label 'Correct the records, stage the file again and send the new stagingId. No lines were created and the staged file was kept.', Locked = true;
        StagedFixIslTxt: Label 'Leiðréttu færslurnar, vistaðu skrána aftur og sendu nýja stagingId. Engar línur voru stofnaðar og vistaða skráin var ekki notuð.', Locked = true;

    /// <summary>Checks that 1,000 records are written in one call and the used stagingId is refused, in English.</summary>
    [Test]
    procedure Scenario_AC1_Thousand_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckThousand(1033);
    end;

    /// <summary>Checks that 1,000 records are written in one call and the used stagingId is refused, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC1_Thousand_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckThousand(1039);
    end;

    /// <summary>Checks that a field the array does not offer is set from the record, in English.</summary>
    [Test]
    procedure Scenario_AC2_ExtraField_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckExtraField(1033);
    end;

    /// <summary>Checks that a field the array does not offer is set from the record, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC2_ExtraField_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckExtraField(1039);
    end;

    /// <summary>Checks that a refusal of the shared check names record and field, in English.</summary>
    [Test]
    procedure Scenario_AC3_PrecheckRefusal_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckPrecheckRefusal(1033);
    end;

    /// <summary>Checks that a refusal of the shared check names record and field, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC3_PrecheckRefusal_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckPrecheckRefusal(1039);
    end;

    /// <summary>Checks that each app-owned refusal names record and field with its own code, in English.</summary>
    [Test]
    procedure Scenario_AC3_AppRefusals_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckAppRefusals(1033);
    end;

    /// <summary>Checks that each app-owned refusal names record and field with its own code, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC3_AppRefusals_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckAppRefusals(1039);
    end;

    /// <summary>Checks that several problems are answered together, in English.</summary>
    [Test]
    procedure Scenario_AC3_SeveralProblems_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckSeveralProblems(1033);
    end;

    /// <summary>Checks that several problems are answered together, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC3_SeveralProblems_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckSeveralProblems(1039);
    end;

    /// <summary>Checks that a native error rolls back lines and batch and keeps the file, in English.</summary>
    [Test]
    procedure Scenario_AC3_NativeRollback_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckNativeRollback(1033);
    end;

    /// <summary>Checks that a native error rolls back lines and batch and keeps the file, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC3_NativeRollback_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckNativeRollback(1039);
    end;

    /// <summary>Checks that the file is gone after success and a second call is refused, in English.</summary>
    [Test]
    procedure Scenario_AC4_Consumed_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckConsumed(1033);
    end;

    /// <summary>Checks that the file is gone after success and a second call is refused, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC4_Consumed_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckConsumed(1039);
    end;

    /// <summary>Checks that exactly one of lines and stagingId is required, in English.</summary>
    [Test]
    procedure Scenario_AC5_InputChoice_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckInputChoice(1033);
    end;

    /// <summary>Checks that exactly one of lines and stagingId is required, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC5_InputChoice_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckInputChoice(1039);
    end;

    /// <summary>Checks that formula records give the emissions of the same array line, in English.</summary>
    [Test]
    procedure Scenario_AC9_FormulaParity_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckFormulaParity(1033);
    end;

    /// <summary>Checks that formula records give the emissions of the same array line, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC9_FormulaParity_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckFormulaParity(1039);
    end;

    /// <summary>Checks that manual records give the emissions of the same array line, in English.</summary>
    [Test]
    procedure Scenario_AC9_ManualParity_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckManualParity(1033);
    end;

    /// <summary>Checks that manual records give the emissions of the same array line, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC9_ManualParity_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckManualParity(1039);
    end;

    /// <summary>Checks that water fields count as manual values, in English.</summary>
    [Test]
    procedure Scenario_Q2_WaterFields_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckWaterFields(1033);
    end;

    /// <summary>Checks that water fields count as manual values, in Icelandic.</summary>
    [Test]
    procedure Scenario_Q2_WaterFields_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckWaterFields(1039);
    end;

    /// <summary>Checks that a ManualInput without values is used, otherwise false, in English.</summary>
    [Test]
    procedure Scenario_Q2_FlagOnly_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckFlagOnly(1033);
    end;

    /// <summary>Checks that a ManualInput without values is used, otherwise false, in Icelandic.</summary>
    [Test]
    procedure Scenario_Q2_FlagOnly_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckFlagOnly(1039);
    end;

    /// <summary>Checks that every combination of input and output, in English.</summary>
    [Test]
    procedure Scenario_Q4_Output_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckOutput(1033);
    end;

    /// <summary>Checks that every combination of input and output, in Icelandic.</summary>
    [Test]
    procedure Scenario_Q4_Output_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckOutput(1039);
    end;

    /// <summary>Checks that DimensionSetID replaces the account defaults, in English.</summary>
    [Test]
    procedure Scenario_Q6_Dimensions_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckDimensions(1033);
    end;

    /// <summary>Checks that DimensionSetID replaces the account defaults, in Icelandic.</summary>
    [Test]
    procedure Scenario_Q6_Dimensions_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckDimensions(1039);
    end;

    /// <summary>Checks that an unusable dimension set rolls everything back, in English.</summary>
    [Test]
    procedure Scenario_Q6_BadDimensions_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckBadDimensions(1033);
    end;

    /// <summary>Checks that an unusable dimension set rolls everything back, in Icelandic.</summary>
    [Test]
    procedure Scenario_Q6_BadDimensions_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckBadDimensions(1039);
    end;

    /// <summary>Checks that a replaced account category keeps the scope check, in English.</summary>
    [Test]
    procedure Scenario_AC5_ScopeOfCategory_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckScopeOfCategory(1033);
    end;

    /// <summary>Checks that a replaced account category keeps the scope check, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC5_ScopeOfCategory_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckScopeOfCategory(1039);
    end;

    /// <summary>Checks that help is English in both languages and names the staged contract, in English.</summary>
    [Test]
    procedure Scenario_AC8_Help_1033()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckHelp(1033);
    end;

    /// <summary>Checks that help is English in both languages and names the staged contract, in Icelandic.</summary>
    [Test]
    procedure Scenario_AC8_Help_1039()
    begin
        // Story #63 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        CheckHelp(1039);
    end;

    /// <summary>Issue 70: the root type checks apply with a staged file too, which a refusal keeps.</summary>
    [Test]
    procedure Scenario_70_RootTypes_Staged()
    begin
        // Story #70, AC2 | Time: fixed 2026-01-15 | Risk: owned XJ7 fixture and staged file
        CheckStagedRootTypes(1033);
        CheckStagedRootTypes(1039);
    end;

    local procedure CheckStagedRootTypes(LanguageId: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Records: JsonArray;
        RequestJson: JsonObject;
        FieldName: Text;
        StagingId: Guid;
    begin
        InitializeStaged();
        AddRecord(Records, ManualFields());
        StagingId := Fixture.StageRecords(Records);
        foreach FieldName in 'templateName,batchName,createBatch'.Split(',') do begin
            RequestJson := Fixture.StagedRequest(StagingId);
            RequestJson.Add('createBatch', false);
            RequestJson.Replace(FieldName, 1);
            AssertRefusal(Fixture.Invoke(RequestJson, LanguageId), 'InvalidParameterFormat', FieldName);
            Assert.IsTrue(BlobStaging.Exists(StagingId), 'A refusal keeps the staged file: ' + FieldName);
        end;
        // The test takes the file, so it leaves none behind.
        Assert.IsTrue(BlobStaging.Take(StagingId, TempBlob), 'The staged file can be read.');
    end;

    local procedure CheckThousand(LanguageId: Integer)
    var
        JournalLine: Record "Sustainability Jnl. Line";
        Records: JsonArray;
        FieldsJson: JsonObject;
        Response: JsonObject;
        RequestJson: JsonObject;
        Token: JsonToken;
        StagingId: Guid;
        Index: Integer;
    begin
        // [GIVEN] A staged file of 1,000 records without a document number.
        InitializeStaged();
        FieldsJson.Add('PostingDate', '2026-01-15');
        FieldsJson.Add('AccountNo_', 'XJ7');
        FieldsJson.Add('EmissionCO2', 10);
        for Index := 1 to 1000 do
            AddRecord(Records, FieldsJson);
        StagingId := Fixture.StageRecords(Records);
        // [WHEN] One call names the file.
        RequestJson := Fixture.StagedRequest(StagingId);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        // [THEN] Every record is a line, with numbers and document numbers from Create, and the file is gone.
        Fixture.AssertText(Response, 'status', 'Success');
        Fixture.AssertLineCount(1000);
        Response.Get('lines', Token);
        Assert.AreEqual(1000, Token.AsArray().Count(), 'One result per record.');
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.FindFirst();
        Assert.AreEqual(10000, JournalLine."Line No.", 'The first line number.');
        Assert.AreEqual('X00001', JournalLine."Document No.", 'The first default document number.');
        JournalLine.FindLast();
        Assert.AreEqual(10000000, JournalLine."Line No.", 'The last line number.');
        Assert.AreEqual('X01000', JournalLine."Document No.", 'The last default document number.');
        Assert.IsFalse(BlobStaging.Exists(StagingId), 'The staged file must be gone after success.');
    end;

    local procedure CheckExtraField(LanguageId: Integer)
    var
        JournalLine: Record "Sustainability Jnl. Line";
        FieldsJson: JsonObject;
        Response: JsonObject;
    begin
        // [GIVEN] A record with fields the lines array does not offer and a blank document number.
        InitializeStaged();
        FieldsJson := ManualFields();
        FieldsJson.Add('DocumentType', 'Invoice');
        FieldsJson.Add('RenewableEnergy', true);
        FieldsJson.Replace('DocumentNo_', '');
        // [WHEN] The staged file is created.
        Response := InvokeStaged(FieldsJson, LanguageId);
        // [THEN] The fields are on the line and the blank number has its default.
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 10000);
        Assert.IsTrue(JournalLine."Document Type" = JournalLine."Document Type"::Invoice, 'Document Type must come from the record.');
        Assert.IsTrue(JournalLine."Renewable Energy", 'Renewable Energy must come from the record.');
        Assert.AreEqual('X00001', JournalLine."Document No.", 'A blank document number defaults from the series.');
    end;

    local procedure CheckPrecheckRefusal(LanguageId: Integer)
    var
        FieldsJson: JsonObject;
    begin
        FieldsJson := ManualFields();
        FieldsJson.Add('NoSuchField', 1);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'NoSuchField', false);
        FieldsJson := ManualFields();
        FieldsJson.Add('JournalBatchName', 'XJ7');
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'JournalBatchName', false);
        FieldsJson := ManualFields();
        FieldsJson.Add('JournalTemplateName', 'XJ7');
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'JournalTemplateName', false);
        FieldsJson := ManualFields();
        FieldsJson.Add('LineNo_', 5);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'LineNo_', false);
    end;

    local procedure CheckAppRefusals(LanguageId: Integer)
    var
        Account: Record "Sustainability Account";
        FieldsJson: JsonObject;
    begin
        InitializeStaged();
        AddAccount('XJ7BLOCK');
        Account.Get('XJ7BLOCK');
        Account.Blocked := true;
        Account.Modify();
        AddAccount('XJ7HEAD');
        Account.Get('XJ7HEAD');
        Account."Account Type" := Account."Account Type"::Heading;
        Account.Modify();
        AddCategory('XJ7S2');
        AddAccount('XJ7S2');
        Account.Get('XJ7S2');
        Account.Category := 'XJ7S2';
        Account.Modify();

        // Required values: missing and blank.
        FieldsJson := ManualFields();
        FieldsJson.Remove('PostingDate');
        VerifyRefusal(FieldsJson, LanguageId, 'MissingParameter', 'PostingDate', true);
        FieldsJson.Add('PostingDate', '');
        VerifyRefusal(FieldsJson, LanguageId, 'MissingParameter', 'PostingDate', true);
        FieldsJson := ManualFields();
        FieldsJson.Remove('AccountNo_');
        VerifyRefusal(FieldsJson, LanguageId, 'MissingParameter', 'AccountNo_', true);
        FieldsJson.Add('AccountNo_', '');
        VerifyRefusal(FieldsJson, LanguageId, 'MissingParameter', 'AccountNo_', true);
        // Accounts.
        FieldsJson := ManualFields();
        FieldsJson.Replace('AccountNo_', 'XMISSING');
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'AccountNo_', true);
        FieldsJson.Replace('AccountNo_', 'XJ7BLOCK');
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'AccountNo_', true);
        FieldsJson.Replace('AccountNo_', 'XJ7HEAD');
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'AccountNo_', true);
        FieldsJson.Replace('AccountNo_', 'XJ7S2');
        VerifyRefusal(FieldsJson, LanguageId, 'PreconditionFailed', 'AccountNo_', true);
        // Manual values and formula inputs together, also when zero.
        FieldsJson := ManualFields();
        FieldsJson.Add('Distance', 0);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'Distance', true);
        FieldsJson := FormulaFields();
        FieldsJson.Add('WaterIntensity', 0);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'Fuel_Electricity', true);
        FieldsJson := FormulaFields();
        FieldsJson.Add('WasteIntensity', 1);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'Fuel_Electricity', true);
        FieldsJson := FormulaFields();
        FieldsJson.Add('DischargedIntoWater', 1);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'Fuel_Electricity', true);
        // A flag that contradicts the supplied values.
        FieldsJson := ManualFields();
        FieldsJson.Add('ManualInput', false);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'ManualInput', true);
        FieldsJson := FormulaFields();
        FieldsJson.Add('ManualInput', true);
        VerifyRefusal(FieldsJson, LanguageId, 'InvalidParameter', 'ManualInput', true);
    end;

    local procedure CheckSeveralProblems(LanguageId: Integer)
    var
        Records: JsonArray;
        Errors: JsonArray;
        FieldsJson: JsonObject;
        Response: JsonObject;
        Token: JsonToken;
        StagingId: Guid;
    begin
        // [GIVEN] Two records with three app-owned problems between good ones.
        InitializeStaged();
        AddRecord(Records, ManualFields());
        FieldsJson := ManualFields();
        FieldsJson.Remove('PostingDate');
        FieldsJson.Replace('AccountNo_', 'XMISSING');
        AddRecord(Records, FieldsJson);
        FieldsJson := FormulaFields();
        FieldsJson.Add('ManualInput', true);
        AddRecord(Records, FieldsJson);
        StagingId := Fixture.StageRecords(Records);
        // [WHEN] The file is sent.
        Response := Fixture.Invoke(Fixture.StagedRequest(StagingId), LanguageId);
        // [THEN] All three are answered together, in record order, and nothing is written.
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'InvalidLine');
        Fixture.AssertContains(Response, 'error', '3');
        Response.Get('errors', Token);
        Errors := Token.AsArray();
        Assert.AreEqual(3, Errors.Count(), 'Every problem is listed.');
        AssertProblem(Errors, 0, 'MissingParameter', 'stagingId[2].fields.PostingDate');
        AssertProblem(Errors, 1, 'InvalidParameter', 'stagingId[2].fields.AccountNo_');
        AssertProblem(Errors, 2, 'InvalidParameter', 'stagingId[3].fields.ManualInput');
        Fixture.AssertNoLines();
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A refusal keeps the staged file.');
    end;

    local procedure CheckNativeRollback(LanguageId: Integer)
    var
        Batch: Record "Sustainability Jnl. Batch";
        Records: JsonArray;
        FieldsJson: JsonObject;
        RequestJson: JsonObject;
        StagingId: Guid;
    begin
        // [GIVEN] A good record, then one Business Central rejects, for a new batch.
        InitializeStaged();
        AddRecord(Records, ManualFields());
        FieldsJson := ManualFields();
        FieldsJson.Add('Country_RegionCode', 'XMISSING');
        AddRecord(Records, FieldsJson);
        StagingId := Fixture.StageRecords(Records);
        RequestJson := Fixture.StagedRequest(StagingId);
        RequestJson.Replace('batchName', 'XNEW');
        RequestJson.Add('createBatch', true);
        // [WHEN] The second record fails after the first line was inserted.
        // [THEN] The error of Business Central is raised and lines, batch and use of the file are rolled back.
        AssertRaised(RequestJson, LanguageId, 'XMISSING');
        Assert.IsFalse(Batch.Get('XJ7', 'XNEW'), 'The new batch must be rolled back.');
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A rollback keeps the staged file.');
    end;

    local procedure CheckConsumed(LanguageId: Integer)
    var
        Records: JsonArray;
        Response: JsonObject;
        StagingId: Guid;
    begin
        InitializeStaged();
        AddRecord(Records, ManualFields());
        StagingId := Fixture.StageRecords(Records);
        Response := Fixture.Invoke(Fixture.StagedRequest(StagingId), LanguageId);
        Fixture.AssertText(Response, 'status', 'Success');
        Assert.IsFalse(BlobStaging.Exists(StagingId), 'The staged file must be gone after success.');
        Response := Fixture.Invoke(Fixture.StagedRequest(StagingId), LanguageId);
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'RecordNotFound');
        Fixture.AssertText(Response, 'parameter', 'stagingId');
        Fixture.AssertLineCount(1);
    end;

    local procedure CheckInputChoice(LanguageId: Integer)
    var
        Records: JsonArray;
        EmptyLines: JsonArray;
        RequestJson: JsonObject;
        Response: JsonObject;
        StagingId: Guid;
    begin
        InitializeStaged();
        AddRecord(Records, ManualFields());
        StagingId := Fixture.StageRecords(Records);
        // Both, with lines filled in and with lines empty.
        RequestJson := Fixture.Request();
        RequestJson.Add('stagingId', Format(StagingId, 0, 4));
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertRefusal(Response, 'InvalidParameter', 'stagingId');
        RequestJson.Replace('lines', EmptyLines);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertRefusal(Response, 'InvalidParameter', 'stagingId');
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A refusal keeps the staged file.');
        // Neither.
        RequestJson.Remove('lines');
        RequestJson.Remove('stagingId');
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertRefusal(Response, 'MissingParameter', 'lines');
    end;

    local procedure CheckFormulaParity(LanguageId: Integer)
    var
        ArrayLine: Record "Sustainability Jnl. Line";
        LineJson: JsonObject;
        FieldsJson: JsonObject;
        ZeroFields: JsonObject;
        Records: JsonArray;
        ArrayResult: JsonObject;
        Response: JsonObject;
    begin
        // [GIVEN] A formula line created from the array with every formula input.
        InitializeStaged();
        LineJson := Fixture.Line();
        LineJson.Remove('emissionCO2');
        LineJson.Remove('emissionCH4');
        LineJson.Remove('emissionN2O');
        LineJson.Add('fuelOrElectricity', 5);
        LineJson.Add('distance', 7);
        LineJson.Add('customAmount', 11);
        LineJson.Add('installationMultiplier', 2);
        LineJson.Add('timeFactor', 0.5);
        ArrayResult := CreateArrayLine(LineJson, LanguageId, ArrayLine);
        Assert.AreEqual(10, ArrayLine."Emission CO2", 'The array line must be calculated.');
        // [GIVEN] The same line staged without the flag, with an agreeing flag, and with the flag last in another key order.
        FieldsJson := FormulaFields();
        AddRecord(Records, FieldsJson);
        FieldsJson.Add('ManualInput', false);
        AddRecord(Records, FieldsJson);
        AddRecord(Records, ReversedFields(FieldsJson));
        ZeroFields := FormulaFields();
        ZeroFields.Replace('Fuel_Electricity', 0);
        AddRecord(Records, ZeroFields);
        // [WHEN] The file is created.
        Response := Fixture.Invoke(Fixture.StagedRequest(Fixture.StageRecords(Records)), LanguageId);
        // [THEN] The emissions are those of the array line, and a zero input gives zero.
        Fixture.AssertText(Response, 'status', 'Success');
        AssertSameLine(ArrayLine, 20000, ArrayResult, Response, 0);
        AssertSameLine(ArrayLine, 30000, ArrayResult, Response, 1);
        AssertSameLine(ArrayLine, 40000, ArrayResult, Response, 2);
        FindLine(ArrayLine, 50000);
        Assert.IsFalse(ArrayLine."Manual Input", 'A zero formula input is still a formula input.');
        Assert.AreEqual(0, ArrayLine."Emission CO2", 'A zero input gives zero emissions.');
    end;

    local procedure CheckManualParity(LanguageId: Integer)
    var
        ArrayLine: Record "Sustainability Jnl. Line";
        FieldsJson: JsonObject;
        ZeroFields: JsonObject;
        Records: JsonArray;
        ArrayResult: JsonObject;
        Response: JsonObject;
    begin
        InitializeStaged();
        ArrayResult := CreateArrayLine(Fixture.Line(), LanguageId, ArrayLine);
        FieldsJson := ManualFields();
        AddRecord(Records, FieldsJson);
        FieldsJson.Add('ManualInput', true);
        AddRecord(Records, FieldsJson);
        AddRecord(Records, ReversedFields(FieldsJson));
        ZeroFields := ManualFields();
        ZeroFields.Remove('EmissionCH4');
        ZeroFields.Remove('EmissionN2O');
        ZeroFields.Replace('EmissionCO2', 0);
        AddRecord(Records, ZeroFields);
        Response := Fixture.Invoke(Fixture.StagedRequest(Fixture.StageRecords(Records)), LanguageId);
        Fixture.AssertText(Response, 'status', 'Success');
        AssertSameLine(ArrayLine, 20000, ArrayResult, Response, 0);
        AssertSameLine(ArrayLine, 30000, ArrayResult, Response, 1);
        AssertSameLine(ArrayLine, 40000, ArrayResult, Response, 2);
        FindLine(ArrayLine, 50000);
        Assert.IsTrue(ArrayLine."Manual Input", 'A supplied zero is still a manual value.');
        Assert.AreEqual(0, ArrayLine."Emission CO2", 'The supplied zero stays.');
    end;

    local procedure CheckWaterFields(LanguageId: Integer)
    var
        Category: Record "Sustain. Account Category";
        JournalLine: Record "Sustainability Jnl. Line";
        FieldsJson: JsonObject;
        Response: JsonObject;
    begin
        // [GIVEN] An account whose category measures water.
        InitializeStaged();
        Category.Get('XJ7');
        Category."Emission Scope" := Category."Emission Scope"::"Water/Waste";
        Category.CO2 := false;
        Category.CH4 := false;
        Category.N2O := false;
        Category."Water Intensity" := true;
        Category."Discharged Into Water" := true;
        Category.Modify();
        FieldsJson := RequiredFields();
        FieldsJson.Add('WaterIntensity', 7);
        FieldsJson.Add('DischargedIntoWater', 3);
        // [WHEN] The record sends the water values without ManualInput.
        Response := InvokeStaged(FieldsJson, LanguageId);
        // [THEN] The line is manual and keeps them.
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 10000);
        Assert.IsTrue(JournalLine."Manual Input", 'Water values make the line manual.');
        Assert.AreEqual(7, JournalLine."Water Intensity", 'Water Intensity must come from the record.');
        Assert.AreEqual(3, JournalLine."Discharged Into Water", 'Discharged Into Water must come from the record.');
        // [GIVEN] A category that measures waste.
        Category."Water Intensity" := false;
        Category."Discharged Into Water" := false;
        Category."Waste Intensity" := true;
        Category.Modify();
        FieldsJson := RequiredFields();
        FieldsJson.Add('WasteIntensity', 4);
        Response := InvokeStaged(FieldsJson, LanguageId);
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 20000);
        Assert.IsTrue(JournalLine."Manual Input", 'A waste value makes the line manual.');
        Assert.AreEqual(4, JournalLine."Waste Intensity", 'Waste Intensity must come from the record.');
    end;

    local procedure CheckFlagOnly(LanguageId: Integer)
    var
        JournalLine: Record "Sustainability Jnl. Line";
        FieldsJson: JsonObject;
        Records: JsonArray;
        Response: JsonObject;
    begin
        InitializeStaged();
        FieldsJson := RequiredFields();
        AddRecord(Records, FieldsJson);
        FieldsJson.Add('ManualInput', true);
        AddRecord(Records, FieldsJson);
        FieldsJson.Replace('ManualInput', false);
        AddRecord(Records, FieldsJson);
        Response := Fixture.Invoke(Fixture.StagedRequest(Fixture.StageRecords(Records)), LanguageId);
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 10000);
        Assert.IsFalse(JournalLine."Manual Input", 'Without values and flag the line is not manual.');
        FindLine(JournalLine, 20000);
        Assert.IsTrue(JournalLine."Manual Input", 'A sent flag is used.');
        FindLine(JournalLine, 30000);
        Assert.IsFalse(JournalLine."Manual Input", 'A sent false is used.');
    end;

    local procedure CheckOutput(LanguageId: Integer)
    var
        Records: JsonArray;
        RequestJson: JsonObject;
        Response: JsonObject;
        InputId: Guid;
    begin
        InitializeStaged();
        // lines without output, and with inline: today's answer.
        RequestJson := Fixture.Request();
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertInlineAnswer(Response, 2);
        RequestJson.Add('output', 'INLINE');
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertInlineAnswer(Response, 2);
        // lines with staged output.
        RequestJson.Replace('output', 'Staged');
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Assert.IsFalse(Response.Contains('stagingConsumed'), 'No staged file was used.');
        AssertStagedAnswer(Response, 1, 30000);
        // stagingId with inline output.
        AddRecord(Records, ManualFields());
        AddRecord(Records, FormulaFields());
        InputId := Fixture.StageRecords(Records);
        RequestJson := Fixture.StagedRequest(InputId);
        RequestJson.Add('output', 'inline');
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Fixture.AssertText(Response, 'stagingConsumed', 'true');
        AssertInlineAnswer(Response, 3);
        // stagingId with staged output.
        InputId := Fixture.StageRecords(Records);
        RequestJson := Fixture.StagedRequest(InputId);
        RequestJson.Add('output', 'staged');
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Fixture.AssertText(Response, 'stagingConsumed', 'true');
        AssertStagedAnswer(Response, 2, 60000);
        Assert.IsFalse(BlobStaging.Exists(InputId), 'The used file must be gone.');
        Fixture.AssertLineCount(7);
        // Another value, with both inputs.
        InputId := Fixture.StageRecords(Records);
        RequestJson := Fixture.StagedRequest(InputId);
        RequestJson.Add('output', 'file');
        AssertRefusal(Fixture.Invoke(RequestJson, LanguageId), 'InvalidParameter', 'output');
        Assert.IsTrue(BlobStaging.Exists(InputId), 'A refusal keeps the staged file.');
        RequestJson := Fixture.Request();
        RequestJson.Add('output', '');
        AssertRefusal(Fixture.Invoke(RequestJson, LanguageId), 'InvalidParameter', 'output');
        Fixture.AssertLineCount(7);
    end;

    local procedure CheckDimensions(LanguageId: Integer)
    var
        DefaultDimension: Record "Default Dimension";
        JournalLine: Record "Sustainability Jnl. Line";
        EmptyDimensions: JsonArray;
        Records: JsonArray;
        FieldsJson: JsonObject;
        Response: JsonObject;
        OtherSetId: Integer;
    begin
        // [GIVEN] An account with a default dimension and an existing set with another one.
        InitializeStaged();
        AddDimensionValue('XJ7', 'XVALUE');
        AddDimensionValue('XJ7B', 'XOTHER');
        DefaultDimension."Table ID" := Database::"Sustainability Account";
        DefaultDimension."No." := 'XJ7';
        DefaultDimension."Dimension Code" := 'XJ7';
        DefaultDimension."Dimension Value Code" := 'XVALUE';
        DefaultDimension.Insert();
        OtherSetId := DimensionSetOf('XJ7B', 'XOTHER');
        // [WHEN] Records send no set, an array, an ID, zero and an empty array.
        FieldsJson := ManualFields();
        AddRecord(Records, FieldsJson);
        FieldsJson.Add('DimensionSetID', DimensionArray('XJ7B', 'XOTHER'));
        AddRecord(Records, FieldsJson);
        FieldsJson.Replace('DimensionSetID', OtherSetId);
        AddRecord(Records, FieldsJson);
        FieldsJson.Replace('DimensionSetID', 0);
        AddRecord(Records, FieldsJson);
        FieldsJson.Replace('DimensionSetID', EmptyDimensions);
        AddRecord(Records, FieldsJson);
        Response := Fixture.Invoke(Fixture.StagedRequest(Fixture.StageRecords(Records)), LanguageId);
        // [THEN] The default stays only without DimensionSetID; every sent value replaces it.
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 10000);
        Assert.AreEqual(DimensionSetOf('XJ7', 'XVALUE'), JournalLine."Dimension Set ID", 'The account default stays.');
        FindLine(JournalLine, 20000);
        Assert.AreEqual(OtherSetId, JournalLine."Dimension Set ID", 'An array replaces the default.');
        FindLine(JournalLine, 30000);
        Assert.AreEqual(OtherSetId, JournalLine."Dimension Set ID", 'An ID replaces the default.');
        FindLine(JournalLine, 40000);
        Assert.AreEqual(0, JournalLine."Dimension Set ID", 'Zero is an empty set.');
        FindLine(JournalLine, 50000);
        Assert.AreEqual(0, JournalLine."Dimension Set ID", 'An empty array is an empty set.');
    end;

    local procedure CheckBadDimensions(LanguageId: Integer)
    var
        Dimension: Record Dimension;
        DimensionValue: Record "Dimension Value";
        DimensionCombination: Record "Dimension Combination";
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
        SetId: Integer;
        PairId: Integer;
    begin
        InitializeStaged();
        AddDimensionValue('XJ7', 'XVALUE');
        AddDimensionValue('XJ7B', 'XOTHER');
        SetId := DimensionSetOf('XJ7', 'XVALUE');
        DimMgt.GetDimensionSet(TempDimSetEntry, SetId);
        TempDimSetEntry.Init();
        TempDimSetEntry."Dimension Set ID" := SetId;
        TempDimSetEntry.Validate("Dimension Code", 'XJ7B');
        TempDimSetEntry.Validate("Dimension Value Code", 'XOTHER');
        TempDimSetEntry.Insert();
        PairId := DimMgt.GetDimensionSetID(TempDimSetEntry);
        // A set that does not exist.
        VerifyDimensionRefusal(2147483000, LanguageId, '2147483000');
        // A combination that is not allowed.
        DimensionCombination."Dimension 1 Code" := 'XJ7';
        DimensionCombination."Dimension 2 Code" := 'XJ7B';
        DimensionCombination."Combination Restriction" := DimensionCombination."Combination Restriction"::Blocked;
        DimensionCombination.Insert();
        VerifyDimensionRefusal(PairId, LanguageId, 'XJ7B');
        // A value that is not a standard value, a blocked value and a blocked dimension.
        DimensionValue.Get('XJ7', 'XVALUE');
        DimensionValue."Dimension Value Type" := DimensionValue."Dimension Value Type"::Heading;
        DimensionValue.Modify();
        VerifyDimensionRefusal(SetId, LanguageId, 'XVALUE');
        DimensionValue."Dimension Value Type" := DimensionValue."Dimension Value Type"::Standard;
        DimensionValue.Blocked := true;
        DimensionValue.Modify();
        VerifyDimensionRefusal(SetId, LanguageId, 'XVALUE');
        DimensionValue.Blocked := false;
        DimensionValue.Modify();
        Dimension.Get('XJ7');
        Dimension.Blocked := true;
        Dimension.Modify();
        VerifyDimensionRefusal(SetId, LanguageId, 'XJ7');
    end;

    local procedure VerifyDimensionRefusal(DimensionSetId: Integer; LanguageId: Integer; Fragment: Text)
    var
        Records: JsonArray;
        FieldsJson: JsonObject;
        StagingId: Guid;
    begin
        AddRecord(Records, ManualFields());
        FieldsJson := ManualFields();
        FieldsJson.Add('DimensionSetID', DimensionSetId);
        AddRecord(Records, FieldsJson);
        StagingId := Fixture.StageRecords(Records);
        AssertRaised(Fixture.StagedRequest(StagingId), LanguageId, Fragment);
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A rollback keeps the staged file.');
    end;

    local procedure CheckScopeOfCategory(LanguageId: Integer)
    var
        Batch: Record "Sustainability Jnl. Batch";
        FieldsJson: JsonObject;
        Records: JsonArray;
        StagingId: Guid;
    begin
        // [GIVEN] A Scope 1 batch and a record that replaces the category of its Scope 1 account by a Scope 2 category.
        InitializeStaged();
        AddCategory('XJ7S2');
        Batch.Get('XJ7', 'XJ7');
        Batch."Emission Scope" := Batch."Emission Scope"::"Scope 1";
        Batch.Modify();
        FieldsJson := ManualFields();
        FieldsJson.Add('AccountCategory', 'XJ7S2');
        // [WHEN] The file is sent. [THEN] The scope check still refuses it.
        AddRecord(Records, FieldsJson);
        StagingId := Fixture.StageRecords(Records);
        AssertRaised(Fixture.StagedRequest(StagingId), LanguageId, '2');
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A rollback keeps the staged file.');
    end;

    local procedure CheckHelp(LanguageId: Integer)
    var
        EnglishHelp: Text;
        LocalHelp: Text;
        PreviousLanguage: Integer;
        Part: Text;
    begin
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        EnglishHelp := HelpChapters();
        GlobalLanguage(LanguageId);
        LocalHelp := HelpChapters();
        GlobalLanguage(PreviousLanguage);
        Assert.AreEqual(EnglishHelp, LocalHelp, 'Help chapters are English in every language.');
        foreach Part in 'stagingId|output|stagingConsumed|noOfRecords|sustainability-journal-lines.json|stagingId[n].fields.PostingDate|DimensionSetID|InvalidLine|ManualInput'.Split('|') do
            Assert.IsTrue(LocalHelp.Contains(Part), 'The help must name ' + Part);
    end;

    local procedure HelpChapters(): Text
    var
        Handler: Interface "Msg Contract ori";
        Chapters: JsonObject;
        Effect: JsonObject;
        ResponseChapter: JsonObject;
        Target: JsonArray;
        Parameters: JsonArray;
        Errors: JsonArray;
        Examples: JsonArray;
        Overview: Text;
        Notes: Text;
        ChapterText: Text;
    begin
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        Handler.GetOverview(Overview);
        Handler.GetNotes(Notes);
        Handler.GetTarget(Target);
        Handler.GetParameters(Parameters);
        Handler.GetResponse(ResponseChapter);
        Handler.GetErrors(Errors);
        Handler.GetExamples(Examples);
        Handler.GetEffect(Effect);
        Chapters.Add('overview', Overview);
        Chapters.Add('notes', Notes);
        Chapters.Add('target', Target);
        Chapters.Add('parameters', Parameters);
        Chapters.Add('response', ResponseChapter);
        Chapters.Add('errors', Errors);
        Chapters.Add('examples', Examples);
        Chapters.Add('effect', Effect);
        Chapters.WriteTo(ChapterText);
        exit(ChapterText);
    end;

    // One bad record after two good ones: nothing is written, the record and field are named and the file stays.
    local procedure VerifyRefusal(BadFields: JsonObject; LanguageId: Integer; Code: Text; FieldName: Text; AppOwned: Boolean)
    var
        Batch: Record "Sustainability Jnl. Batch";
        Records: JsonArray;
        RequestJson: JsonObject;
        Response: JsonObject;
        Token: JsonToken;
        StagingId: Guid;
    begin
        Fixture.Initialize();
        if FieldName = 'AccountNo_' then
            if Code = 'PreconditionFailed' then begin
                Batch.Get('XJ7', 'XJ7');
                Batch."Emission Scope" := Batch."Emission Scope"::"Scope 1";
                Batch.Modify();
            end;
        AddRecord(Records, ManualFields());
        AddRecord(Records, FormulaFields());
        AddRecord(Records, BadFields);
        StagingId := Fixture.StageRecords(Records);
        RequestJson := Fixture.StagedRequest(StagingId);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        AssertRefusal(Response, Code, 'stagingId[3].fields.' + FieldName);
        Assert.IsFalse(Response.Contains('errors'), 'One problem is answered directly.');
        Assert.IsTrue(BlobStaging.Exists(StagingId), 'A refusal keeps the staged file.');
        if not AppOwned then
            exit;
        Assert.IsTrue(Response.Get('received', Token), 'The received value is required.');
        Assert.IsTrue(Response.Get('expected', Token), 'The expected value is required.');
        if LanguageId = 1039 then
            Fixture.AssertText(Response, 'nextStep', StagedFixIslTxt)
        else
            Fixture.AssertText(Response, 'nextStep', StagedFixEnuTxt);
    end;

    local procedure AssertRefusal(Response: JsonObject; Code: Text; Parameter: Text)
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', Code);
        Fixture.AssertText(Response, 'parameter', Parameter);
        if Parameter = 'output' then
            exit;
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        Assert.IsTrue(JournalLine.IsEmpty(), 'A refused request must retain no journal lines.');
    end;

    // A Business Central error on the staged path is raised to the dispatcher's caller, who rolls back. The API answers it with
    // the record and field as its parameter; that answer is made outside the reach of a test app.
    local procedure AssertRaised(RequestJson: JsonObject; LanguageId: Integer; Fragment: Text)
    var
        PreviousLanguage: Integer;
    begin
        PreviousLanguage := GlobalLanguage();
        asserterror Fixture.Invoke(RequestJson, LanguageId);
        GlobalLanguage(PreviousLanguage);
        Assert.IsTrue(GetLastErrorText().Contains(Fragment), GetLastErrorText());
        Fixture.AssertNoLines();
    end;

    local procedure AssertProblem(Errors: JsonArray; Index: Integer; Code: Text; Parameter: Text)
    var
        Token: JsonToken;
    begin
        Errors.Get(Index, Token);
        Fixture.AssertText(Token.AsObject(), 'code', Code);
        Fixture.AssertText(Token.AsObject(), 'parameter', Parameter);
    end;

    local procedure AssertInlineAnswer(Response: JsonObject; NoOfProperties: Integer)
    var
        Token: JsonToken;
    begin
        Fixture.AssertText(Response, 'status', 'Success');
        Assert.IsTrue(Response.Get('lines', Token), 'An inline answer holds the lines.');
        Assert.IsTrue(Token.AsArray().Count() > 0, 'An inline answer holds every line.');
        Assert.AreEqual(NoOfProperties, Response.Keys().Count(), 'An inline answer has no other properties.');
    end;

    local procedure AssertStagedAnswer(Response: JsonObject; NoOfRecords: Integer; FirstLineNo: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        ResultStream: InStream;
        Results: JsonArray;
        Token: JsonToken;
        LineToken: JsonToken;
        ResultText: Text;
        ContentType: Text;
        FileName: Text;
        OutputId: Guid;
        PropertyName: Text;
    begin
        Fixture.AssertText(Response, 'status', 'Success');
        Fixture.AssertText(Response, 'staged', 'true');
        Fixture.AssertText(Response, 'noOfRecords', Format(NoOfRecords, 0, 9));
        Assert.IsFalse(Response.Contains('lines'), 'A staged answer leaves the lines out.');
        Response.Get('stagingId', Token);
        Assert.AreEqual(LowerCase(Token.AsValue().AsText()), Token.AsValue().AsText(), 'The new stagingId is lowercase.');
        Evaluate(OutputId, Token.AsValue().AsText());
        Assert.IsTrue(BlobStaging.Take(OutputId, TempBlob, ContentType, FileName), 'The new staged file must exist.');
        Assert.AreEqual('sustainability-journal-lines.json', FileName, 'The name of the new staged file.');
        TempBlob.CreateInStream(ResultStream, TextEncoding::UTF8);
        ResultStream.Read(ResultText);
        Assert.IsTrue(Results.ReadFrom(ResultText), 'The new staged file holds a JSON array.');
        Assert.AreEqual(NoOfRecords, Results.Count(), 'The new staged file holds every line.');
        Results.Get(0, Token);
        foreach PropertyName in 'lineNo,CO2,CH4,N2O,CO2e'.Split(',') do
            Assert.IsTrue(Token.AsObject().Contains(PropertyName), 'A staged line holds ' + PropertyName);
        Token.AsObject().Get('lineNo', LineToken);
        Assert.AreEqual(FirstLineNo, LineToken.AsValue().AsInteger(), 'The staged lines are those of this call.');
    end;

    local procedure AssertSameLine(ArrayLine: Record "Sustainability Jnl. Line"; LineNo: Integer; ArrayResult: JsonObject; Response: JsonObject; ResultIndex: Integer)
    var
        StagedLine: Record "Sustainability Jnl. Line";
        LinesToken: JsonToken;
        ArrayToken: JsonToken;
        StagedToken: JsonToken;
        ResultToken: JsonToken;
        PropertyName: Text;
    begin
        FindLine(StagedLine, LineNo);
        Assert.AreEqual(ArrayLine."Manual Input", StagedLine."Manual Input", 'Manual Input');
        Assert.AreEqual(ArrayLine."Emission CO2", StagedLine."Emission CO2", 'Emission CO2');
        Assert.AreEqual(ArrayLine."Emission CH4", StagedLine."Emission CH4", 'Emission CH4');
        Assert.AreEqual(ArrayLine."Emission N2O", StagedLine."Emission N2O", 'Emission N2O');
        Assert.AreEqual(ArrayLine."Fuel/Electricity", StagedLine."Fuel/Electricity", 'Fuel/Electricity');
        Assert.AreEqual(ArrayLine.Distance, StagedLine.Distance, 'Distance');
        Assert.AreEqual(ArrayLine."Custom Amount", StagedLine."Custom Amount", 'Custom Amount');
        Assert.AreEqual(ArrayLine."Installation Multiplier", StagedLine."Installation Multiplier", 'Installation Multiplier');
        Assert.AreEqual(ArrayLine."Time Factor", StagedLine."Time Factor", 'Time Factor');
        Assert.AreEqual(ArrayLine.Description, StagedLine.Description, 'Description');
        Response.Get('lines', LinesToken);
        LinesToken.AsArray().Get(ResultIndex, ResultToken);
        foreach PropertyName in 'CO2,CH4,N2O,CO2e'.Split(',') do begin
            ArrayResult.Get(PropertyName, ArrayToken);
            ResultToken.AsObject().Get(PropertyName, StagedToken);
            Assert.AreEqual(ArrayToken.AsValue().AsDecimal(), StagedToken.AsValue().AsDecimal(), PropertyName);
        end;
    end;

    local procedure CreateArrayLine(LineJson: JsonObject; LanguageId: Integer; var JournalLine: Record "Sustainability Jnl. Line"): JsonObject
    var
        RequestJson: JsonObject;
        Response: JsonObject;
        Lines: JsonArray;
        Token: JsonToken;
    begin
        Lines.Add(LineJson);
        RequestJson := Fixture.Request();
        RequestJson.Replace('lines', Lines);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Fixture.AssertText(Response, 'status', 'Success');
        FindLine(JournalLine, 10000);
        Response.Get('lines', Token);
        Token.AsArray().Get(0, Token);
        exit(Token.AsObject());
    end;

    local procedure InvokeStaged(FieldsJson: JsonObject; LanguageId: Integer): JsonObject
    var
        Records: JsonArray;
    begin
        AddRecord(Records, FieldsJson);
        exit(Fixture.Invoke(Fixture.StagedRequest(Fixture.StageRecords(Records)), LanguageId));
    end;

    local procedure AddRecord(var Records: JsonArray; FieldsJson: JsonObject)
    var
        RecordJson: JsonObject;
    begin
        RecordJson.Add('fields', FieldsJson.Clone());
        Records.Add(RecordJson);
    end;

    local procedure RequiredFields() FieldsJson: JsonObject
    begin
        FieldsJson.Add('PostingDate', '2026-01-15');
        FieldsJson.Add('DocumentNo_', 'XJ7-001');
        FieldsJson.Add('AccountNo_', 'XJ7');
    end;

    local procedure ManualFields() FieldsJson: JsonObject
    begin
        FieldsJson := RequiredFields();
        FieldsJson.Add('EmissionCO2', 10);
        FieldsJson.Add('EmissionCH4', 2);
        FieldsJson.Add('EmissionN2O', 3);
    end;

    local procedure FormulaFields() FieldsJson: JsonObject
    begin
        FieldsJson := RequiredFields();
        FieldsJson.Add('Fuel_Electricity', 5);
        FieldsJson.Add('Distance', 7);
        FieldsJson.Add('CustomAmount', 11);
        FieldsJson.Add('InstallationMultiplier', 2);
        FieldsJson.Add('TimeFactor', 0.5);
    end;

    local procedure ReversedFields(FieldsJson: JsonObject) Reversed: JsonObject
    var
        Token: JsonToken;
        FieldNames: List of [Text];
        Index: Integer;
    begin
        FieldNames := FieldsJson.Keys();
        for Index := FieldNames.Count() downto 1 do begin
            FieldsJson.Get(FieldNames.Get(Index), Token);
            Reversed.Add(FieldNames.Get(Index), Token);
        end;
    end;

    // The tests of this codeunit share one isolated transaction, so each one starts without the rows of the one before.
    local procedure InitializeStaged()
    var
        Account: Record "Sustainability Account";
        Category: Record "Sustain. Account Category";
        DefaultDimension: Record "Default Dimension";
        Dimension: Record Dimension;
        DimensionCombination: Record "Dimension Combination";
        DimensionValue: Record "Dimension Value";
    begin
        Fixture.Initialize();
        Account.SetFilter("No.", 'XJ7?*');
        Account.DeleteAll();
        Category.SetFilter(Code, 'XJ7?*');
        Category.DeleteAll();
        Category.Get('XJ7');
        Category."Water Intensity" := false;
        Category."Discharged Into Water" := false;
        Category."Waste Intensity" := false;
        Category.Modify();
        DefaultDimension.SetRange("Table ID", Database::"Sustainability Account");
        DefaultDimension.SetRange("No.", 'XJ7');
        DefaultDimension.DeleteAll();
        DimensionCombination.SetFilter("Dimension 1 Code", 'XJ7*');
        DimensionCombination.DeleteAll();
        Dimension.SetFilter(Code, 'XJ7*');
        Dimension.ModifyAll(Blocked, false);
        DimensionValue.SetFilter("Dimension Code", 'XJ7*');
        DimensionValue.ModifyAll(Blocked, false);
        DimensionValue.ModifyAll("Dimension Value Type", DimensionValue."Dimension Value Type"::Standard);
        Commit();
    end;

    local procedure FindLine(var JournalLine: Record "Sustainability Jnl. Line"; LineNo: Integer)
    begin
        JournalLine.Get('XJ7', 'XJ7', LineNo);
    end;

    local procedure AddAccount(AccountNo: Code[20])
    var
        Account: Record "Sustainability Account";
    begin
        Account.Get('XJ7');
        Account."No." := AccountNo;
        Account.Insert();
    end;

    local procedure AddCategory(CategoryCode: Code[20])
    var
        Category: Record "Sustain. Account Category";
    begin
        Category.Get('XJ7');
        Category.Code := CategoryCode;
        Category."Emission Scope" := Category."Emission Scope"::"Scope 2";
        Category.Insert();
    end;

    local procedure AddDimensionValue(DimensionCode: Code[20]; ValueCode: Code[20])
    var
        Dimension: Record Dimension;
        DimensionValue: Record "Dimension Value";
    begin
        if not Dimension.Get(DimensionCode) then begin
            Dimension.Code := DimensionCode;
            Dimension.Insert();
        end;
        if DimensionValue.Get(DimensionCode, ValueCode) then
            exit;
        DimensionValue."Dimension Code" := DimensionCode;
        DimensionValue.Code := ValueCode;
        DimensionValue.Insert(true);
    end;

    local procedure DimensionSetOf(DimensionCode: Code[20]; ValueCode: Code[20]): Integer
    var
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
    begin
        TempDimSetEntry.Validate("Dimension Code", DimensionCode);
        TempDimSetEntry.Validate("Dimension Value Code", ValueCode);
        TempDimSetEntry.Insert();
        exit(DimMgt.GetDimensionSetID(TempDimSetEntry));
    end;

    local procedure DimensionArray(DimensionCode: Text; ValueCode: Text) Dimensions: JsonArray
    var
        DimensionJson: JsonObject;
    begin
        DimensionJson.Add('DimensionCode', DimensionCode);
        DimensionJson.Add('DimensionValueCode', ValueCode);
        Dimensions.Add(DimensionJson);
    end;
}
