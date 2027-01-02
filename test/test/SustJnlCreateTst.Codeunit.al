namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Finance.Dimension;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.TestLibraries.Utilities;
using System.Utilities;

/// <summary>Issue 7: exercises creation, rollback, contracts and visibility in both supported languages.</summary>
codeunit 98040 "Sust Jnl Create Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Fixture: Codeunit "Sust Jnl Create Fixture ori";
        Assert: Codeunit "Library Assert";

    /// <summary>Verifies Manual through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_Manual_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Manual', 1033);
    end;

    /// <summary>Verifies Manual through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_Manual_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Manual', 1039);
    end;

    /// <summary>Verifies Formula through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_Formula_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Formula', 1033);
    end;

    /// <summary>Verifies Formula through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_Formula_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Formula', 1039);
    end;

    /// <summary>Verifies CreateBatch through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_CreateBatch_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('CreateBatch', 1033);
    end;

    /// <summary>Verifies CreateBatch through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_CreateBatch_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('CreateBatch', 1039);
    end;

    /// <summary>Verifies NumberSeries through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_NumberSeries_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NumberSeries', 1033);
    end;

    /// <summary>Verifies NumberSeries through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_NumberSeries_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NumberSeries', 1039);
    end;

    /// <summary>Verifies Dimensions through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_Dimensions_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Dimensions', 1033);
    end;

    /// <summary>Verifies Dimensions through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_Dimensions_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Dimensions', 1039);
    end;

    /// <summary>Verifies MissingTemplate through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_MissingTemplate_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingTemplate', 1033);
    end;

    /// <summary>Verifies MissingTemplate through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_MissingTemplate_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingTemplate', 1039);
    end;

    /// <summary>Verifies MissingBatch through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_MissingBatch_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingBatch', 1033);
    end;

    /// <summary>Verifies MissingBatch through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_MissingBatch_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingBatch', 1039);
    end;

    /// <summary>Verifies MissingAccount through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_MissingAccount_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingAccount', 1033);
    end;

    /// <summary>Verifies MissingAccount through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_MissingAccount_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('MissingAccount', 1039);
    end;

    /// <summary>Verifies BlockedAccount through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_BlockedAccount_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('BlockedAccount', 1033);
    end;

    /// <summary>Verifies BlockedAccount through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_BlockedAccount_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('BlockedAccount', 1039);
    end;

    /// <summary>Verifies NonPostingAccount through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_NonPostingAccount_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NonPostingAccount', 1033);
    end;

    /// <summary>Verifies NonPostingAccount through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_NonPostingAccount_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NonPostingAccount', 1039);
    end;

    /// <summary>Verifies Ambiguous through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_Ambiguous_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Ambiguous', 1033);
    end;

    /// <summary>Verifies Ambiguous through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_Ambiguous_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Ambiguous', 1039);
    end;

    /// <summary>Verifies ScopeMismatch through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_ScopeMismatch_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('ScopeMismatch', 1033);
    end;

    /// <summary>Verifies ScopeMismatch through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_ScopeMismatch_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('ScopeMismatch', 1039);
    end;

    /// <summary>Verifies NativeRollback through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_NativeRollback_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NativeRollback', 1033);
    end;

    /// <summary>Verifies NativeRollback through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_NativeRollback_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('NativeRollback', 1039);
    end;

    /// <summary>Verifies BatchRollback through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_BatchRollback_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('BatchRollback', 1033);
    end;

    /// <summary>Verifies BatchRollback through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_BatchRollback_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('BatchRollback', 1039);
    end;

    /// <summary>Verifies UnknownRoot through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC05_UnknownRoot_1033()
    begin
        // Story #7, AC05 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('UnknownRoot', 1033);
    end;

    /// <summary>Verifies UnknownRoot through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC05_UnknownRoot_1039()
    begin
        // Story #7, AC05 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('UnknownRoot', 1039);
    end;

    /// <summary>Verifies UnknownLine through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC05_UnknownLine_1033()
    begin
        // Story #7, AC05 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('UnknownLine', 1033);
    end;

    /// <summary>Verifies UnknownLine through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC05_UnknownLine_1039()
    begin
        // Story #7, AC05 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('UnknownLine', 1039);
    end;

    /// <summary>Verifies RetryAddsLines through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_RetryAddsLines_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('RetryAddsLines', 1033);
    end;

    /// <summary>Verifies RetryAddsLines through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_RetryAddsLines_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('RetryAddsLines', 1039);
    end;

    /// <summary>Verifies ZeroEmission through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC03_ZeroEmission_1033()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('ZeroEmission', 1033);
    end;

    /// <summary>Verifies ZeroEmission through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC03_ZeroEmission_1039()
    begin
        // Story #7, AC03 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('ZeroEmission', 1039);
    end;

    /// <summary>Verifies Overlong through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_Overlong_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Overlong', 1033);
    end;

    /// <summary>Verifies Overlong through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_Overlong_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Overlong', 1039);
    end;

    /// <summary>Verifies EmptyLines through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AC04_EmptyLines_1033()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('EmptyLines', 1033);
    end;

    /// <summary>Verifies EmptyLines through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AC04_EmptyLines_1039()
    begin
        // Story #7, AC04 | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('EmptyLines', 1039);
    end;

    /// <summary>Verifies Visibility through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_ACV_Visibility_1033()
    begin
        // Story #7, ACV | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Visibility', 1033);
    end;

    /// <summary>Verifies Visibility through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_ACV_Visibility_1039()
    begin
        // Story #7, ACV | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Visibility', 1039);
    end;

    /// <summary>Verifies Contract through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_ACH_Contract_1033()
    begin
        // Story #7, ACH | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Contract', 1033);
    end;

    /// <summary>Verifies Contract through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_ACH_Contract_1039()
    begin
        // Story #7, ACH | Time: fixed 2026-01-15; WorkDate ignored | Risk: shared visibility #1
        RunScenario('Contract', 1039);
    end;

    /// <summary>Issue 55: Required input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_Required_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckRequiredInputs(1033);
    end;

    /// <summary>Issue 55: Required input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_Required_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckRequiredInputs(1039);
    end;

    /// <summary>Issue 55: Shapes input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_Shapes_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckInputShapes(1033);
    end;

    /// <summary>Issue 55: Shapes input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_Shapes_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckInputShapes(1039);
    end;

    /// <summary>Issue 55: Decimals input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_Decimals_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckDecimalInputs(1033);
    end;

    /// <summary>Issue 55: Decimals input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_Decimals_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckDecimalInputs(1039);
    end;

    /// <summary>Issue 55: TextLengths input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_TextLengths_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckTextInputs(1033);
    end;

    /// <summary>Issue 55: TextLengths input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_TextLengths_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckTextInputs(1039);
    end;

    /// <summary>Issue 55: LaterLine input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_LaterLine_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckLaterLine(1033);
    end;

    /// <summary>Issue 55: LaterLine input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_LaterLine_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckLaterLine(1039);
    end;

    /// <summary>Issue 55: Conversions input coverage through public dispatch in 1033.</summary>
    [Test]
    procedure Scenario_AC55_Conversions_1033()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckConversions(1033);
    end;

    /// <summary>Issue 55: Conversions input coverage through public dispatch in 1039.</summary>
    [Test]
    procedure Scenario_AC55_Conversions_1039()
    begin
        // Story #55 | Time: fixed fixture date | Risk: structured refusals before writes.
        CheckConversions(1039);
    end;

    /// <summary>Issue 70: wrong JSON types of templateName, batchName and createBatch are refused before writes, in language 1033.</summary>
    [Test]
    procedure Scenario_70_RootTypes_1033()
    begin
        // Story #70, AC2/AC4 | Time: fixed 2026-01-15 | Risk: owned XJ7 fixture
        CheckRootTypes(1033);
    end;

    /// <summary>Issue 70: wrong JSON types of templateName, batchName and createBatch are refused before writes, in language 1039.</summary>
    [Test]
    procedure Scenario_70_RootTypes_1039()
    begin
        // Story #70, AC2/AC4 | Time: fixed 2026-01-15 | Risk: owned XJ7 fixture
        CheckRootTypes(1039);
    end;

    /// <summary>Issue 70: Boolean texts, null, omission and empty names keep their answers, and lines still convert a number to text.</summary>
    [Test]
    procedure Scenario_70_OtherValues_WorkAsBefore()
    begin
        // Story #70, AC3 | Time: fixed 2026-01-15 | Risk: owned XJ7 fixture
        CheckCreateBatchValue('true', true);
        CheckCreateBatchValue('"true"', true);
        CheckCreateBatchValue('false', false);
        CheckCreateBatchValue('"false"', false);
        CheckCreateBatchValue('', false);
        CheckKeptRefusal('createBatch', 'null', 'InvalidParameterFormat');
        CheckKeptRefusal('templateName', 'null', 'MissingParameter');
        CheckKeptRefusal('templateName', '""', 'MissingParameter');
        CheckKeptRefusal('batchName', 'null', 'MissingParameter');
        CheckKeptRefusal('batchName', '""', 'MissingParameter');
        CheckLineNumberAsText();
    end;

    local procedure CheckRootTypes(LanguageId: Integer)
    var
        FieldName: Text;
        Value: Text;
    begin
        foreach FieldName in 'templateName,batchName'.Split(',') do
            foreach Value in '{"a":1};[1];123;true'.Split(';') do
                CheckRootType(FieldName, Value, LanguageId);
        foreach Value in '{"a":1};[1];0;1;25'.Split(';') do
            CheckRootType('createBatch', Value, LanguageId);
    end;

    local procedure CheckRootType(FieldName: Text; Value: Text; LanguageId: Integer)
    var
        DimensionValue: Record "Dimension Value";
        RequestJson: JsonObject;
        ExpectedError: Text;
        ExpectedText: Text;
    begin
        ExpectedError := StrSubstNo('Invalid or missing value for %1.', FieldName);
        ExpectedText := 'JSON string within the documented maximum length.';
        if LanguageId = 1039 then begin
            ExpectedError := StrSubstNo('Ógilt gildi eða gildi vantar fyrir %1.', FieldName);
            ExpectedText := 'JSON-strengur innan hámarkslengdar sem lýst er í samningnum.';
        end;
        if FieldName = 'createBatch' then
            ExpectedText := 'true or false.';
        if (FieldName = 'createBatch') and (LanguageId = 1039) then
            ExpectedText := 'true eða false.';

        // [GIVEN] A batch with a line, and a request that would add a line with a new dimension set to it
        Fixture.Initialize();
        Fixture.AssertText(Fixture.Invoke(Fixture.Request(), LanguageId), 'status', 'Success');
        AddDimensionValue(DimensionValue);
        RequestJson := RequestWithDimension(DimensionValue.Code, 'XJ7');
        SetToken(RequestJson, FieldName, Value);
        VerifyRootRefusal(RequestJson, LanguageId, FieldName, Value, ExpectedError, ExpectedText, false);

        // [GIVEN] A request that would create the batch, the line and the dimension set
        RequestJson := RequestWithDimension(DimensionValue.Code, 'XNEW');
        RequestJson.Add('createBatch', true);
        SetToken(RequestJson, FieldName, Value);
        VerifyRootRefusal(RequestJson, LanguageId, FieldName, Value, ExpectedError, ExpectedText, false);
        VerifyRootRefusal(RequestJson, LanguageId, FieldName, Value, ExpectedError, ExpectedText, true);
        DimensionValue.Delete();
        Fixture.CleanupOwnedRows();
    end;

    local procedure VerifyRootRefusal(RequestJson: JsonObject; LanguageId: Integer; FieldName: Text; Value: Text; ExpectedError: Text; ExpectedText: Text; OmitCommit: Boolean)
    var
        DimensionSetEntry: Record "Dimension Set Entry";
        Response: JsonObject;
        DimensionSetCount: Integer;
        Before: Text;
        ExpectedNextStep: Text;
    begin
        Before := JournalSnapshot();
        DimensionSetCount := DimensionSetEntry.Count();
        if OmitCommit then
            Response := InvokeOmitCommit(RequestJson, LanguageId)
        else
            Response := Fixture.Invoke(RequestJson, LanguageId);
        ExpectedNextStep := 'Correct the request using the contract and retry. No lines were created.';
        if LanguageId = 1039 then
            ExpectedNextStep := 'Leiðréttu beiðnina samkvæmt samningnum og reyndu aftur. Engar línur voru stofnaðar.';
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'InvalidParameterFormat');
        Fixture.AssertText(Response, 'parameter', FieldName);
        Fixture.AssertText(Response, 'received', Value);
        Fixture.AssertText(Response, 'expected', ExpectedText);
        Fixture.AssertText(Response, 'error', ExpectedError);
        Fixture.AssertText(Response, 'nextStep', ExpectedNextStep);
        Assert.AreEqual(Before, JournalSnapshot(), 'Batches and lines must be unchanged: ' + FieldName + ' = ' + Value);
        Assert.AreEqual(DimensionSetCount, DimensionSetEntry.Count(), 'No dimension set may be created: ' + FieldName + ' = ' + Value);
    end;

    local procedure CheckCreateBatchValue(Value: Text; CreatesBatch: Boolean)
    var
        Batch: Record "Sustainability Jnl. Batch";
        RequestJson: JsonObject;
        Response: JsonObject;
        BatchCreated: Boolean;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        RequestJson.Replace('batchName', 'XNEW');
        if Value <> '' then
            SetToken(RequestJson, 'createBatch', Value);
        Response := Fixture.Invoke(RequestJson, 1033);
        BatchCreated := Batch.Get('XJ7', 'XNEW');
        Fixture.CleanupOwnedRows();
        Assert.AreEqual(CreatesBatch, BatchCreated, 'Batch created with createBatch ' + Value);
        if CreatesBatch then
            Fixture.AssertText(Response, 'status', 'Success')
        else
            Fixture.AssertText(Response, 'reason', 'BatchNotFound');
    end;

    local procedure CheckKeptRefusal(FieldName: Text; Value: Text; Code: Text)
    var
        RequestJson: JsonObject;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        SetToken(RequestJson, FieldName, Value);
        VerifyInputRefusal(RequestJson, 1033, Code, FieldName);
    end;

    local procedure CheckLineNumberAsText()
    var
        JournalLine: Record "Sustainability Jnl. Line";
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Response: JsonObject;
        Lines: JsonArray;
        Found: Boolean;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        LineJson := Fixture.Line();
        LineJson.Replace('documentNo', 4711);
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        Response := Fixture.Invoke(RequestJson, 1033);
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.SetRange("Document No.", '4711');
        Found := not JournalLine.IsEmpty();
        Fixture.CleanupOwnedRows();
        Fixture.AssertText(Response, 'status', 'Success');
        Assert.IsTrue(Found, 'A number in a text key of a line is read as before.');
    end;

    local procedure JournalSnapshot() Snapshot: Text
    var
        Batch: Record "Sustainability Jnl. Batch";
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        Snapshot := Format(Batch.Count()) + '/' + Format(JournalLine.Count()) + ';';
        Batch.SetRange("Journal Template Name", 'XJ7');
        if Batch.FindSet() then
            repeat
                Snapshot += Batch.Name + '|' + Format(Batch.SystemRowVersion) + ';';
            until Batch.Next() = 0;
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        if JournalLine.FindSet() then
            repeat
                Snapshot += JournalLine."Journal Batch Name" + '|' + Format(JournalLine."Line No.") + '|' + Format(JournalLine."Emission CO2", 0, 9) + '|' +
                    Format(JournalLine."Dimension Set ID") + '|' + Format(JournalLine.SystemRowVersion) + ';';
            until JournalLine.Next() = 0;
    end;

    local procedure AddDimensionValue(var DimensionValue: Record "Dimension Value")
    var
        Dimension: Record Dimension;
    begin
        if not Dimension.Get('XJ7') then begin
            Dimension.Code := 'XJ7';
            Dimension.Insert();
        end;
        // A new code each time, so the line would need a new dimension set.
        DimensionValue.Init();
        DimensionValue."Dimension Code" := 'XJ7';
        DimensionValue.Code := CopyStr('X70' + DelChr(Format(CreateGuid()), '=', '{}-'), 1, MaxStrLen(DimensionValue.Code));
        DimensionValue.Insert(true);
        Commit();
    end;

    local procedure RequestWithDimension(ValueCode: Code[20]; BatchName: Text) RequestJson: JsonObject
    var
        Dimensions: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
    begin
        RequestJson := Fixture.Request();
        RequestJson.Replace('batchName', BatchName);
        LineJson := Fixture.Line();
        Dimensions.Add('XJ7', ValueCode);
        LineJson.Add('dimensions', Dimensions);
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
    end;

    local procedure SetToken(var Request: JsonObject; KeyName: Text; Serialized: Text)
    var
        Token: JsonToken;
    begin
        Token.ReadFrom(Serialized);
        if Request.Contains(KeyName) then
            Request.Replace(KeyName, Token)
        else
            Request.Add(KeyName, Token);
    end;

    local procedure CheckRequiredInputs(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
        FieldName: Text;
        NullValue: JsonValue;
    begin
        foreach FieldName in 'templateName,batchName,lines'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            RequestJson.Remove(FieldName);
            VerifyInputRefusal(RequestJson, LanguageId, 'MissingParameter', FieldName);
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            NullValue.SetValueToNull();
            RequestJson.Replace(FieldName, NullValue);
            VerifyInputRefusal(RequestJson, LanguageId, 'MissingParameter', FieldName);
        end;
        foreach FieldName in 'templateName,batchName'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            RequestJson.Replace(FieldName, '');
            VerifyInputRefusal(RequestJson, LanguageId, 'MissingParameter', FieldName);
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            RequestJson.Replace(FieldName, PadStr('X', 11, 'X'));
            VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameter', FieldName);
        end;
        foreach FieldName in 'postingDate,accountNo'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            LineJson := Fixture.Line();
            LineJson.Remove(FieldName);
            Clear(Lines);
            Lines.Add(LineJson);
            RequestJson.Replace('lines', Lines);
            VerifyInputRefusal(RequestJson, LanguageId, 'MissingParameter', 'lines[0].' + FieldName);
        end;
    end;

    local procedure CheckInputShapes(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
        BadObject: JsonObject;
        FieldName: Text;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        RequestJson.Replace('lines', BadObject);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines');
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        Lines.Add(42);
        RequestJson.Replace('lines', Lines);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[0]');
        foreach FieldName in 'templateName,batchName,createBatch'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            RequestJson.Remove(FieldName);
            RequestJson.Add(FieldName, BadObject);
            VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', FieldName);
        end;
        foreach FieldName in 'postingDate,accountNo,description,dimensions'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            LineJson := Fixture.Line();
            LineJson.Remove(FieldName);
            Clear(Lines);
            LineJson.Add(FieldName, Lines);
            Lines.Add(LineJson);
            RequestJson.Replace('lines', Lines);
            VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[0].' + FieldName);
        end;
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        RequestJson.Add('createBatch', 'invalid');
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'createBatch');
    end;

    local procedure CheckDecimalInputs(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
        FieldName: Text;
        BadValue: JsonToken;
        VariantIndex: Integer;
    begin
        foreach FieldName in 'emissionCO2,emissionCH4,emissionN2O,fuelOrElectricity,distance,customAmount,installationMultiplier,timeFactor'.Split(',') do
            for VariantIndex := 1 to 4 do begin
                Fixture.Initialize();
                RequestJson := Fixture.Request();
                LineJson := Fixture.Line();
                case VariantIndex of
                    1:
                        BadValue.ReadFrom('"abc"');
                    2:
                        BadValue.ReadFrom('{}');
                    3:
                        BadValue.ReadFrom('[]');
                    4:
                        BadValue.ReadFrom('null');
                end;
                LineJson.Remove(FieldName);
                LineJson.Add(FieldName, BadValue);
                Clear(Lines);
                Lines.Add(LineJson);
                RequestJson.Replace('lines', Lines);
                VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[0].' + FieldName);
            end;
    end;

    local procedure CheckTextInputs(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
        Dimensions: JsonObject;
        FieldName: Text;
        MaxLength: Integer;
    begin
        foreach FieldName in 'documentNo,accountNo,description,unitOfMeasure,energySourceCode,countryRegionCode,responsibilityCenter'.Split(',') do begin
            Fixture.Initialize();
            RequestJson := Fixture.Request();
            LineJson := Fixture.Line();
            case FieldName of
                'description':
                    MaxLength := 100;
                'unitOfMeasure', 'countryRegionCode', 'responsibilityCenter':
                    MaxLength := 10;
                else
                    MaxLength := 20;
            end;
            LineJson.Remove(FieldName);
            LineJson.Add(FieldName, PadStr('X', MaxLength + 1, 'X'));
            Clear(Lines);
            Lines.Add(LineJson);
            RequestJson.Replace('lines', Lines);
            VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameter', 'lines[0].' + FieldName);
        end;
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        LineJson := Fixture.Line();
        Dimensions.Add('XJ7', PadStr('X', 21, 'X'));
        LineJson.Add('dimensions', Dimensions);
        Clear(Lines);
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameter', 'lines[0].dimensions.XJ7');
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        LineJson := Fixture.Line();
        Clear(Dimensions);
        Dimensions.Add('', 'XVALUE');
        LineJson.Add('dimensions', Dimensions);
        Clear(Lines);
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameter', 'lines[0].dimensions');
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        LineJson := Fixture.Line();
        Clear(Dimensions);
        Clear(Lines);
        Dimensions.Add('XJ7', Lines);
        LineJson.Add('dimensions', Dimensions);
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[0].dimensions.XJ7');

    end;

    local procedure CheckLaterLine(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        RequestJson.Replace('batchName', 'XNEW');
        RequestJson.Add('createBatch', true);
        Lines.Add(Fixture.Line());
        LineJson := Fixture.Line();
        LineJson.Replace('postingDate', '15.01.2026');
        LineJson.Replace('emissionCO2', 'abc');
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[1].postingDate');
        Fixture.Initialize();
        VerifyInputRefusal(RequestJson, LanguageId, 'InvalidParameterFormat', 'lines[1].postingDate', true);
    end;

    local procedure CheckConversions(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        LineJson: JsonObject;
        Lines: JsonArray;
        Response: JsonObject;
    begin
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        RequestJson.Add('createBatch', 'true');
        LineJson := Fixture.Line();
        LineJson.Replace('emissionCO2', '10.5');
        Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Fixture.CleanupOwnedRows();
        Fixture.AssertText(Response, 'status', 'Success');
    end;

    local procedure VerifyInputRefusal(RequestJson: JsonObject; LanguageId: Integer; Code: Text; ParameterName: Text)
    begin
        VerifyInputRefusal(RequestJson, LanguageId, Code, ParameterName, false);
    end;

    local procedure VerifyInputRefusal(RequestJson: JsonObject; LanguageId: Integer; Code: Text; ParameterName: Text; OmitCommit: Boolean)
    var
        Batch: Record "Sustainability Jnl. Batch";
        DimensionSetEntry: Record "Dimension Set Entry";
        JournalLine: Record "Sustainability Jnl. Line";
        Response: JsonObject;
        Token: JsonToken;
        DimensionSetCount: Integer;
        BatchCreated: Boolean;
        LineCount: Integer;
        ExpectedNextStep: Text;
    begin
        DimensionSetCount := DimensionSetEntry.Count();
        if OmitCommit then
            Response := InvokeOmitCommit(RequestJson, LanguageId)
        else
            Response := Fixture.Invoke(RequestJson, LanguageId);
        BatchCreated := Batch.Get('XJ7', 'XNEW');
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        LineCount := JournalLine.Count();
        Fixture.CleanupOwnedRows();
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', Code);
        Fixture.AssertText(Response, 'parameter', ParameterName);
        Assert.IsTrue(Response.Get('received', Token), 'The received value is required.');
        Assert.AreNotEqual('', Token.AsValue().AsText(), 'received must be filled.');
        Assert.IsTrue(Response.Get('expected', Token), 'The expected format is required.');
        Assert.AreNotEqual('', Token.AsValue().AsText(), 'expected must be filled.');
        ExpectedNextStep := 'Correct the request using the contract and retry. No lines were created.';
        if LanguageId = 1039 then
            ExpectedNextStep := 'Leiðréttu beiðnina samkvæmt samningnum og reyndu aftur. Engar línur voru stofnaðar.';
        Fixture.AssertText(Response, 'nextStep', ExpectedNextStep);
        Assert.AreEqual(0, LineCount, 'Preflight must create no lines.');
        Assert.IsFalse(BatchCreated, 'Preflight must create no batch.');
        Assert.AreEqual(DimensionSetCount, DimensionSetEntry.Count(), 'Preflight must create no dimension set.');
    end;

    local procedure InvokeOmitCommit(RequestJson: JsonObject; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        ResponseBlob: Codeunit "Temp Blob";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseStream: InStream;
        RequestText: Text;
        ResponseText: Text;
        ContentType: Text[100];
        MessageId: Guid;
        EmptyTaskId: Guid;
        ResponseTime: Duration;
    begin
        RequestJson.WriteTo(RequestText);
        RequestContent.AddText(RequestText);
        Commit();
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Sustainability.Journal.Create", Enum::"Message Version ori"::"1.0", '', 'XJ7', 'application/json',
            RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseBlob, ContentType, ResponseTime, true);
        ResponseBlob.CreateInStream(ResponseStream, TextEncoding::UTF8);
        ResponseContent.Read(ResponseStream);
        ResponseContent.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), 'Omit Commit must return a structured response.');
    end;

    local procedure RunScenario(Scenario: Text; LanguageId: Integer)
    var
        Account: Record "Sustainability Account";
        Batch: Record "Sustainability Jnl. Batch";
        JournalLine: Record "Sustainability Jnl. Line";
        LedgerEntry: Record "Sustainability Ledger Entry";
        Dimension: Record Dimension;
        DimensionValue: Record "Dimension Value";
        RequestJson: JsonObject;
        Response: JsonObject;
        LineJson: JsonObject;
        Dimensions: JsonObject;
        Lines: JsonArray;
        Token: JsonToken;
        OutputLine: JsonObject;
        ExpectedCode: Text;
        LedgerCount: Integer;
        ExpectedCO2: Decimal;
    begin
        // [GIVEN] Independent journal setup and a valid request.
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        LineJson := Fixture.Line();
        LedgerCount := LedgerEntry.Count();
        ExpectedCO2 := 10;
        case Scenario of
            'Formula':
                begin
                    LineJson.Remove('emissionCO2');
                    LineJson.Remove('emissionCH4');
                    LineJson.Remove('emissionN2O');
                    LineJson.Add('fuelOrElectricity', 5);
                end;
            'CreateBatch':
                begin
                    RequestJson.Replace('batchName', 'XNEW');
                    RequestJson.Add('createBatch', true);
                end;
            'NumberSeries':
                LineJson.Remove('documentNo');
            'Dimensions':
                begin
                    if not Dimension.Get('XJ7') then begin
                        Dimension.Code := 'XJ7';
                        Dimension.Insert();
                    end;
                    if not DimensionValue.Get('XJ7', 'XVALUE') then begin
                        DimensionValue."Dimension Code" := 'XJ7';
                        DimensionValue.Code := 'XVALUE';
                        DimensionValue.Insert(true);
                    end;
                    Dimensions.Add('XJ7', 'XVALUE');
                    LineJson.Add('dimensions', Dimensions);
                end;
            'MissingTemplate':
                begin
                    RequestJson.Replace('templateName', 'XMISSING');
                    ExpectedCode := 'BatchNotFound';
                end;
            'MissingBatch':
                begin
                    RequestJson.Replace('batchName', 'XMISSING');
                    ExpectedCode := 'BatchNotFound';
                end;
            'MissingAccount':
                begin
                    LineJson.Replace('accountNo', 'XMISSING');
                    ExpectedCode := 'InvalidAccount';
                end;
            'BlockedAccount', 'NonPostingAccount':
                begin
                    Account.Get('XJ7');
                    if Scenario = 'BlockedAccount' then
                        Account.Blocked := true
                    else
                        Account."Account Type" := Account."Account Type"::Heading;
                    Account.Modify();
                    ExpectedCode := 'InvalidAccount';
                end;
            'Ambiguous':
                begin
                    LineJson.Add('fuelOrElectricity', 0);
                    ExpectedCode := 'AmbiguousInput';
                end;
            'ScopeMismatch':
                begin
                    Batch.Get('XJ7', 'XJ7');
                    Batch."Emission Scope" := Batch."Emission Scope"::"Scope 2";
                    Batch.Modify();
                    ExpectedCode := 'ScopeMismatch';
                end;
            'NativeRollback', 'BatchRollback':
                begin
                    Lines.Add(Fixture.Line());
                    LineJson.Add('countryRegionCode', 'XMISSING');
                    ExpectedCode := 'BusinessCentralError';
                    if Scenario = 'BatchRollback' then begin
                        RequestJson.Replace('batchName', 'XNEW');
                        RequestJson.Add('createBatch', true);
                    end;
                end;
            'UnknownRoot':
                begin
                    RequestJson.Add('creatBatch', true);
                    ExpectedCode := 'UnknownParameter';
                end;
            'UnknownLine':
                begin
                    LineJson.Add('emissionC02', 10);
                    ExpectedCode := 'UnknownParameter';
                end;
            'ZeroEmission':
                begin
                    LineJson.Replace('emissionCO2', 0);
                    ExpectedCO2 := 0;
                end;
            'Overlong':
                begin
                    LineJson.Add('description', PadStr('X', 101, 'X'));
                    ExpectedCode := 'InvalidParameter';
                end;
            'EmptyLines':
                ExpectedCode := 'MissingParameter';
            'Visibility':
                begin
                    VerifyVisibility(LanguageId);
                    exit;
                end;
            'Contract':
                begin
                    VerifyContract(LanguageId);
                    exit;
                end;
        end;
        if Scenario <> 'EmptyLines' then
            Lines.Add(LineJson);
        RequestJson.Replace('lines', Lines);
        // [WHEN] The public dispatcher runs the complete request in an isolated transaction.
        Response := Fixture.Invoke(RequestJson, LanguageId);
        // [THEN] Native ledger posting never occurs; errors retain no partial lines or batches.
        Assert.AreEqual(LedgerCount, LedgerEntry.Count(), 'AC06: no sustainability ledger posting.');
        if ExpectedCode <> '' then begin
            Fixture.AssertText(Response, 'status', 'Error');
            if ExpectedCode in ['BatchNotFound', 'InvalidAccount', 'AmbiguousInput', 'ScopeMismatch'] then begin
                Fixture.AssertText(Response, 'reason', ExpectedCode);
                case ExpectedCode of
                    'BatchNotFound':
                        Fixture.AssertText(Response, 'code', 'RecordNotFound');
                    'InvalidAccount', 'AmbiguousInput':
                        Fixture.AssertText(Response, 'code', 'InvalidParameter');
                    'ScopeMismatch':
                        Fixture.AssertText(Response, 'code', 'PreconditionFailed');
                end;
            end else
                Fixture.AssertText(Response, 'code', ExpectedCode);
            if ExpectedCode = 'UnknownParameter' then
                AssertResponseCodeInHelp(Response);
            Fixture.AssertNoLines();
            if Scenario = 'BatchRollback' then
                Assert.IsFalse(Batch.Get('XJ7', 'XNEW'), 'A failed request must also roll back the created batch.');
            exit;
        end;
        Fixture.AssertText(Response, 'status', 'Success');
        Response.Get('lines', Token);
        Assert.AreEqual(1, Token.AsArray().Count(), 'One result per line.');
        Token.AsArray().Get(0, Token);
        OutputLine := Token.AsObject();
        OutputLine.Get('CO2', Token);
        Assert.AreEqual(ExpectedCO2, Token.AsValue().AsDecimal(), 'CO2 must reflect manual/native formula validation.');
        Assert.IsTrue(OutputLine.Contains('CO2e'), 'CO2e must be returned.');
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.FindFirst();
        Assert.AreEqual(10000, JournalLine."Line No.", 'Line numbering starts at 10000.');
        if Scenario = 'Formula' then begin
            Assert.AreEqual(15, JournalLine."Emission CH4", 'Native formula must calculate CH4.');
            Assert.AreEqual(20, JournalLine."Emission N2O", 'Native formula must calculate N2O.');
        end;
        if Scenario = 'NumberSeries' then
            Assert.AreEqual('X00001', JournalLine."Document No.", 'Default document number must come from the batch series.');
        if Scenario = 'Dimensions' then
            Assert.IsTrue(JournalLine."Dimension Set ID" <> 0, 'Dimensions must be stored on the created line.');
        if Scenario = 'CreateBatch' then
            Assert.IsTrue(Batch.Get('XJ7', 'XNEW'), 'createBatch must create the missing batch.');
        if Scenario = 'RetryAddsLines' then begin
            Response := Fixture.Invoke(RequestJson, LanguageId);
            Fixture.AssertText(Response, 'status', 'Success');
            Assert.AreEqual(2, JournalLine.Count(), 'A successful retry adds another line.');
            JournalLine.FindLast();
            Assert.AreEqual(20000, JournalLine."Line No.", 'Retry must append after the last line.');
        end;
    end;

    local procedure VerifyVisibility(LanguageId: Integer)
    var
        Setup: Record "Sustainability Setup";
        Account: Record "Sustainability Account";
        Handler: Interface "Msg Interface ori";
        Response: JsonObject;
        RequestJson: JsonObject;
    begin
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        Assert.IsTrue(Handler.IsEnabled(), 'An account configures Sustainability.');
        Account.DeleteAll();
        Setup.Get();
        Setup."Emission Unit of Measure Code" := '';
        Setup.Modify();
        Assert.IsFalse(Handler.IsEnabled(), 'An unconfigured company must hide the type.');
        // Knowing a hidden type still reaches the handler, which returns its own account refusal.
        RequestJson := Fixture.Request();
        Response := Fixture.Invoke(RequestJson, LanguageId);
        Fixture.AssertText(Response, 'reason', 'InvalidAccount');
        Fixture.AssertText(Response, 'code', 'InvalidParameter');
        Fixture.AssertText(Response, 'status', 'Error');
    end;

    local procedure AssertResponseCodeInHelp(Response: JsonObject)
    var
        Handler: Interface "Msg Contract ori";
        Errors: JsonArray;
        Token: JsonToken;
    begin
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        Assert.IsTrue(Handler.GetErrors(Errors), 'Error chapter is required.');
        Response.Get('code', Token);
        AssertErrorDocumented(Errors, Token.AsValue().AsText());
    end;

    local procedure AssertErrorDocumented(Errors: JsonArray; Code: Text)
    var
        Entry: JsonToken;
        CodeToken: JsonToken;
    begin
        foreach Entry in Errors do
            if Entry.AsObject().Get('code', CodeToken) then
                if CodeToken.AsValue().AsText() = Code then
                    exit;
        Assert.Fail('Missing input refusal in contract: ' + Code);
    end;

    local procedure AssertInputParameters(Parameters: JsonArray)
    var
        Entry: JsonToken;
        Token: JsonToken;
        Found: Integer;
    begin
        foreach Entry in Parameters do begin
            Entry.AsObject().Get('name', Token);
            if Token.AsValue().AsText() in ['lines', 'stagingId', 'output'] then begin
                Found += 1;
                if Entry.AsObject().Get('required', Token) then
                    Assert.IsFalse(Token.AsValue().AsBoolean(), 'lines, stagingId and output are optional on their own.');
            end;
        end;
        Assert.AreEqual(3, Found, 'lines, stagingId and output must be documented.');
    end;

    local procedure VerifyContract(LanguageId: Integer)
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        StagedLines: Codeunit "Staged Lines ori";
        Handler: Interface "Msg Contract ori";
        Contract: JsonObject;
        Effect: JsonObject;
        Parameters: JsonArray;
        Errors: JsonArray;
        SharedErrors: JsonArray;
        Token: JsonToken;
        PreviousLanguage: Integer;
    begin
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        Assert.IsTrue(Handler.GetEffect(Effect), 'Effect chapter is required.');
        Effect.Get('idempotent', Token);
        Assert.IsFalse(Token.AsValue().AsBoolean(), 'The contract must warn that retries create more lines.');
        Assert.IsTrue(Handler.GetParameters(Parameters), 'Parameter chapter is required.');
        Assert.AreEqual(6, Parameters.Count(), 'All root request keys must be documented.');
        AssertInputParameters(Parameters);
        Assert.IsTrue(Handler.GetErrors(Errors), 'Error chapter is required.');
        StagedLines.AddErrors(SharedErrors);
        // Ten refusals of the lines array (including unknown keys), the shared staged refusals and four app-owned staged refusals.
        Assert.AreEqual(10 + SharedErrors.Count() + 4, Errors.Count(), 'Input, named, permission, native and staged refusals must be documented.');
        AssertErrorDocumented(Errors, 'InvalidLine');
        AssertErrorDocumented(Errors, 'PreconditionFailed');
        AssertErrorDocumented(Errors, 'MissingParameter');
        AssertErrorDocumented(Errors, 'InvalidParameterFormat');
        AssertErrorDocumented(Errors, 'InvalidParameter');
        AssertErrorDocumented(Errors, 'UnknownParameter');
        Assert.IsTrue(ContractMgt.GetContract(Enum::"Message Type ori"::"Sustainability.Journal.Create", Contract), 'Foundation must assemble the complete contract without an invalid error code.');
        GlobalLanguage(PreviousLanguage);
    end;
}
