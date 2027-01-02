namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.TestLibraries.Utilities;

/// <summary>Issue 12 public-dispatch coverage in both supported languages, with explicit fixture cleanup.</summary>
codeunit 98065 "Sust Jnl Update Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Fixture: Codeunit "Sust Jnl Update Fixture ori";

    /// <summary>Verifies Ids through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_Ids_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Ids', 1033);
    end;

    /// <summary>Verifies Ids through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_Ids_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Ids', 1039);
    end;

    /// <summary>Verifies Documents through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_Documents_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Documents', 1033);
    end;

    /// <summary>Verifies Documents through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_Documents_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Documents', 1039);
    end;

    /// <summary>Verifies UnionDuplicates through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_UnionDuplicates_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnionDuplicates', 1033);
    end;

    /// <summary>Verifies UnionDuplicates through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_UnionDuplicates_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnionDuplicates', 1039);
    end;

    /// <summary>Verifies AllLines through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_AllLines_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('AllLines', 1033);
    end;

    /// <summary>Verifies AllLines through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_AllLines_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('AllLines', 1039);
    end;

    /// <summary>Verifies Retry through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_Retry_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Retry', 1033);
    end;

    /// <summary>Verifies Retry through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_Retry_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Retry', 1039);
    end;

    /// <summary>Verifies MissingTemplate through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_MissingTemplate_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('MissingTemplate', 1033);
    end;

    /// <summary>Verifies MissingTemplate through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_MissingTemplate_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('MissingTemplate', 1039);
    end;

    /// <summary>Verifies MissingBatch through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_MissingBatch_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('MissingBatch', 1033);
    end;

    /// <summary>Verifies MissingBatch through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_MissingBatch_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('MissingBatch', 1039);
    end;

    /// <summary>Verifies NoSelectors through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_NoSelectors_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NoSelectors', 1033);
    end;

    /// <summary>Verifies NoSelectors through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_NoSelectors_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NoSelectors', 1039);
    end;

    /// <summary>Verifies EmptySelectors through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_EmptySelectors_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('EmptySelectors', 1033);
    end;

    /// <summary>Verifies EmptySelectors through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_EmptySelectors_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('EmptySelectors', 1039);
    end;

    /// <summary>Verifies UnknownId through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_UnknownId_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownId', 1033);
    end;

    /// <summary>Verifies UnknownId through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_UnknownId_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownId', 1039);
    end;

    /// <summary>Verifies ForeignId through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_ForeignId_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('ForeignId', 1033);
    end;

    /// <summary>Verifies ForeignId through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_ForeignId_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('ForeignId', 1039);
    end;

    /// <summary>Verifies UnknownDocument through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_UnknownDocument_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownDocument', 1033);
    end;

    /// <summary>Verifies UnknownDocument through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_UnknownDocument_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownDocument', 1039);
    end;

    /// <summary>Verifies ForeignDocument through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_ForeignDocument_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('ForeignDocument', 1033);
    end;

    /// <summary>Verifies ForeignDocument through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_ForeignDocument_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('ForeignDocument', 1039);
    end;

    /// <summary>Verifies InvalidGuid through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_InvalidGuid_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('InvalidGuid', 1033);
    end;

    /// <summary>Verifies InvalidGuid through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_InvalidGuid_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('InvalidGuid', 1039);
    end;

    /// <summary>Verifies WrongArrayType through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_WrongArrayType_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('WrongArrayType', 1033);
    end;

    /// <summary>Verifies WrongArrayType through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_WrongArrayType_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('WrongArrayType', 1039);
    end;

    /// <summary>Verifies NullSelector through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_NullSelector_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NullSelector', 1033);
    end;

    /// <summary>Verifies NullSelector through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_NullSelector_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NullSelector', 1039);
    end;

    /// <summary>Verifies InvalidArrayElement through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_InvalidArrayElement_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('InvalidArrayElement', 1033);
    end;

    /// <summary>Verifies InvalidArrayElement through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_InvalidArrayElement_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('InvalidArrayElement', 1039);
    end;

    /// <summary>Verifies OverlongTemplate through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_OverlongTemplate_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('OverlongTemplate', 1033);
    end;

    /// <summary>Verifies OverlongTemplate through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_OverlongTemplate_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('OverlongTemplate', 1039);
    end;

    /// <summary>Verifies OverlongDocument through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_OverlongDocument_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('OverlongDocument', 1033);
    end;

    /// <summary>Verifies OverlongDocument through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_OverlongDocument_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('OverlongDocument', 1039);
    end;

    /// <summary>Verifies UnknownKey through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_UnknownKey_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownKey', 1033);
    end;

    /// <summary>Verifies UnknownKey through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_UnknownKey_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('UnknownKey', 1039);
    end;

    /// <summary>Verifies LiteralDocument through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_LiteralDocument_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('LiteralDocument', 1033);
    end;

    /// <summary>Verifies LiteralDocument through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_LiteralDocument_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('LiteralDocument', 1039);
    end;

    /// <summary>Verifies NativeRollback through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_NativeRollback_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NativeRollback', 1033);
    end;

    /// <summary>Verifies NativeRollback through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_NativeRollback_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('NativeRollback', 1039);
    end;

    /// <summary>Verifies Configured through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_Configured_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Configured', 1033);
    end;

    /// <summary>Verifies Configured through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_Configured_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Configured', 1039);
    end;

    /// <summary>Verifies Unconfigured through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_Unconfigured_1033()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Unconfigured', 1033);
    end;

    /// <summary>Verifies Unconfigured through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_Unconfigured_1039()
    begin
        // Story #12 amended AC03/AC04/AC06/AC-V | Time: none | Risk: atomic native deletion and visibility
        RunScenario('Unconfigured', 1039);
    end;

    /// <summary>Verifies DocumentReadDenied through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_DocumentReadDenied_1033()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('DocumentReadDenied', 1033);
    end;

    /// <summary>Verifies DocumentReadDenied through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_DocumentReadDenied_1039()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('DocumentReadDenied', 1039);
    end;

    /// <summary>Verifies IdReadDenied through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_IdReadDenied_1033()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('IdReadDenied', 1033);
    end;

    /// <summary>Verifies IdReadDenied through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_IdReadDenied_1039()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('IdReadDenied', 1039);
    end;

    /// <summary>Verifies TableReadDenied through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_TableReadDenied_1033()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('TableReadDenied', 1033);
    end;

    /// <summary>Verifies TableReadDenied through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_TableReadDenied_1039()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('TableReadDenied', 1039);
    end;

    /// <summary>Verifies TableWriteDenied through public dispatch in language 1033.</summary>
    [Test]
    procedure Scenario_TableWriteDenied_1033()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('TableWriteDenied', 1033);
    end;

    /// <summary>Verifies TableWriteDenied through public dispatch in language 1039.</summary>
    [Test]
    procedure Scenario_TableWriteDenied_1039()
    begin
        // Story #12 AC-P: policy refusals leave the complete batch unchanged.
        RunScenario('TableWriteDenied', 1039);
    end;

    /// <summary>Refuses an explicit table-level Write row in language 1033.</summary>
    [Test]
    procedure Scenario_ExplicitWriteDenied_1033()
    begin
        // Story #12 AC-P: public write facade must honor the current user's explicit restriction.
        RunScenario('ExplicitWriteDenied', 1033);
    end;

    /// <summary>Refuses an explicit table-level Write row in language 1039.</summary>
    [Test]
    procedure Scenario_ExplicitWriteDenied_1039()
    begin
        // Story #12 AC-P: public write facade must honor the current user's explicit restriction.
        RunScenario('ExplicitWriteDenied', 1039);
    end;

    /// <summary>#72: the catalogue description in language 1039.</summary>
    [Test]
    procedure Scenario_72_CatalogueDescription_1039()
    begin
        VerifyCatalogueDescription('Eyðir völdum óbókuðum sjálfbærnibókarlínum eftir SystemId eða nákvæmu skjalanúmeri. Bókar aldrei. Endurtekningu með eyddum línum er hafnað.', 1039);
    end;

    /// <summary>#72: the catalogue description in language 1033.</summary>
    [Test]
    procedure Scenario_72_CatalogueDescription_1033()
    begin
        VerifyCatalogueDescription('Deletes selected unposted sustainability journal lines by SystemId or literal document number. Never posts. A retry with deleted selectors is refused.', 1033);
    end;

    local procedure VerifyCatalogueDescription(Expected: Text; LanguageId: Integer)
    var
        Dispatcher: Codeunit "Dispatcher ori";
        Input: BigText;
        Output: BigText;
        Response: JsonObject;
        Token: JsonToken;
        Row: JsonToken;
        ContentType: Text[100];
        ResponseText: Text;
        MessageId: Guid;
        TaskId: Guid;
        ResponseTime: Duration;
        PreviousLanguage: Integer;
    begin
        PreviousLanguage := GlobalLanguage();
        Input.AddText('{"onlyEnabled":false}');
        Commit();
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Help.MessageTypes.Get", Enum::"Message Version ori"::"1.0", 'Sustainability.Journal.Update', 'XSUST72', 'text/json', Input, TaskId, LanguageId, MessageId, Output, ContentType, ResponseTime);
        Output.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), ResponseText);
        Assert.IsTrue(Response.Get('result', Token), ResponseText);
        Assert.AreEqual(1, Token.AsArray().Count(), ResponseText);
        Token.AsArray().Get(0, Row);
        Assert.IsTrue(Row.AsObject().Get('description', Token), ResponseText);
        Assert.AreEqual(Expected, Token.AsValue().AsText(), ResponseText);
        GlobalLanguage(PreviousLanguage);
    end;

    local procedure RunScenario(Scenario: Text; LanguageId: Integer)
    var
        Line: Record "Sustainability Jnl. Line";
        Account: Record "Sustainability Account";
        TempAccount: Record "Sustainability Account" temporary;
        Setup: Record "Sustainability Setup";
        Handler: Interface "Msg Interface ori";
        RequestJson: JsonObject;
        Response: JsonObject;
        Ids: JsonArray;
        Documents: JsonArray;
        NullValue: JsonValue;
        LedgerBefore: Integer;
        ExpectedDeleted: Integer;
        ExpectedRemaining: Integer;
        ExpectedCode: Text;
        SavedLanguage: Integer;
        SavedUnit: Code[10];
        SetupExists: Boolean;
    begin
        Fixture.Initialize();
        LedgerBefore := Fixture.LedgerCount();
        RequestJson := Fixture.Request();
        ExpectedDeleted := 1;
        ExpectedRemaining := 2;
        Ids.Add(Fixture.LineId('XJU12', 10000));
        case Scenario of
            'Documents': begin
                Clear(Ids);
                Documents.Add('XDOC1');
                ExpectedDeleted := 2;
                ExpectedRemaining := 1;
            end;
            'UnionDuplicates': begin
                Ids.Add(Fixture.LineId('XJU12', 10000));
                Documents.Add('XDOC1');
                Documents.Add('XDOC1');
                ExpectedDeleted := 2;
                ExpectedRemaining := 1;
            end;
            'AllLines': begin
                Clear(Ids);
                Documents.Add('XDOC1');
                Documents.Add('XDOC2');
                ExpectedDeleted := 3;
                ExpectedRemaining := 0;
            end;
            'MissingTemplate': begin
                RequestJson.Replace('templateName', 'XUNKNOWN');
                ExpectedCode := 'RecordNotFound';
            end;
            'MissingBatch': begin
                RequestJson.Replace('batchName', 'XUNKNOWN');
                ExpectedCode := 'RecordNotFound';
            end;
            'NoSelectors', 'EmptySelectors': begin
                Clear(Ids);
                ExpectedCode := 'InvalidParameter';
            end;
            'UnknownId': begin
                Ids.Add(Format(CreateGuid(), 0, 4));
                ExpectedCode := 'RecordNotFound';
            end;
            'ForeignId': begin
                Ids.Add(Fixture.LineId('XOTHER', 10000));
                ExpectedCode := 'RecordNotFound';
            end;
            'UnknownDocument': begin
                Documents.Add('XUNKNOWN');
                ExpectedCode := 'RecordNotFound';
            end;
            'ForeignDocument': begin
                Documents.Add('XFOREIGN');
                ExpectedCode := 'RecordNotFound';
            end;
            'InvalidGuid': begin
                Ids.Add('not-a-guid');
                ExpectedCode := 'InvalidParameter';
            end;
            'WrongArrayType': begin
                RequestJson.Add('deleteDocumentNos', 'XDOC1');
                ExpectedCode := 'InvalidParameter';
            end;
            'NullSelector': begin
                NullValue.SetValueToNull();
                RequestJson.Add('deleteDocumentNos', NullValue);
                ExpectedCode := 'InvalidParameter';
            end;
            'InvalidArrayElement': begin
                Ids.Add(true);
                ExpectedCode := 'InvalidParameter';
            end;
            'OverlongTemplate': begin
                RequestJson.Replace('templateName', 'X1234567890');
                ExpectedCode := 'InvalidParameter';
            end;
            'OverlongDocument': begin
                Documents.Add('X12345678901234567890');
                ExpectedCode := 'InvalidParameter';
            end;
            'UnknownKey': begin
                RequestJson.Add('clearBatch', true);
                ExpectedCode := 'UnknownParameter';
            end;
            'LiteralDocument': begin
                Line.Get('XJU12', 'XJU12', 30000);
                Line."Document No." := 'XDOC1|XDOC2';
                Line.Modify();
                Clear(Ids);
                Documents.Add('XDOC1|XDOC2');
            end;
            'NativeRollback': begin
                Clear(Ids);
                Documents.Add('XDOC1');
                Fixture.RefuseSecondDelete();
                BindSubscription(Fixture);
                ExpectedCode := 'BusinessCentralError';
            end;
            'ExplicitWriteDenied': begin
                Fixture.SetExplicitWriteRestriction();
                ExpectedCode := 'PermissionDenied';
            end;
            'DocumentReadDenied', 'IdReadDenied', 'TableReadDenied', 'TableWriteDenied': begin
                if Scenario = 'DocumentReadDenied' then
                    Fixture.RestrictPolicy(Line.FieldNo("Document No."), false, false);
                if Scenario = 'IdReadDenied' then
                    Fixture.RestrictPolicy(Line.FieldNo(SystemId), false, false);
                if Scenario = 'TableReadDenied' then
                    Fixture.RestrictPolicy(0, true, false);
                if Scenario = 'TableWriteDenied' then
                    Fixture.RestrictPolicy(0, false, true);
                BindSubscription(Fixture);
                ExpectedCode := 'PermissionDenied';
            end;
            'Configured', 'Unconfigured': begin
                SavedLanguage := GlobalLanguage();
                GlobalLanguage(LanguageId);
                Handler := Enum::"Message Type ori"::"Sustainability.Journal.Update";
                if Scenario = 'Configured' then
                    Assert.IsTrue(Handler.IsEnabled(), 'An account enables discovery.')
                else begin
                    // Keep configuration absent through dispatch to prove hidden types remain executable.
                    if Account.FindSet() then
                        repeat
                            TempAccount := Account;
                            TempAccount.Insert();
                        until Account.Next() = 0;
                    Account.DeleteAll();
                    SetupExists := Setup.Get();
                    if SetupExists then begin
                        SavedUnit := Setup."Emission Unit of Measure Code";
                        Setup."Emission Unit of Measure Code" := '';
                        Setup.Modify();
                    end;
                    Assert.IsFalse(Handler.IsEnabled(), 'No account or emission unit hides discovery.');
                end;
                GlobalLanguage(SavedLanguage);
            end;
        end;
        if Scenario <> 'NoSelectors' then
            RequestJson.Add('deleteLineIds', Ids);
        if (Documents.Count() > 0) or (Scenario = 'EmptySelectors') then
            RequestJson.Add('deleteDocumentNos', Documents);
        Response := Fixture.Invoke(RequestJson, LanguageId);
        if Scenario = 'Unconfigured' then begin
            if TempAccount.FindSet() then
                repeat
                    Account := TempAccount;
                    Account.Insert(false, true);
                until TempAccount.Next() = 0;
            if SetupExists then begin
                Setup."Emission Unit of Measure Code" := SavedUnit;
                Setup.Modify();
            end;
        end;
        if Scenario = 'ExplicitWriteDenied' then
            Fixture.RestoreExplicitWriteRestriction();
        if Scenario in ['DocumentReadDenied', 'IdReadDenied', 'TableReadDenied', 'TableWriteDenied'] then
            UnbindSubscription(Fixture);
        if Scenario = 'NativeRollback' then begin
            UnbindSubscription(Fixture);
            Assert.IsTrue(Fixture.DeleteEventCount() >= 2, 'Both native delete events ran before the failure.');
        end;
        if ExpectedCode = '' then begin
            Fixture.AssertText(Response, 'status', 'Success');
            Fixture.AssertCount(Response, 'deletedCount', ExpectedDeleted);
            Fixture.AssertCount(Response, 'remainingCount', ExpectedRemaining);
            AssertResponseLengths(Response, ExpectedDeleted, ExpectedRemaining);
            if Scenario = 'Retry' then begin
                Response := Fixture.Invoke(RequestJson, LanguageId);
                Fixture.AssertText(Response, 'status', 'Error');
                Fixture.AssertText(Response, 'code', 'RecordNotFound');
            end;
        end else begin
            Fixture.AssertText(Response, 'status', 'Error');
            Fixture.AssertText(Response, 'code', ExpectedCode);
            if ExpectedCode = 'UnknownParameter' then
                AssertResponseCodeInHelp(Response);
            ExpectedRemaining := 3;
        end;
        Assert.AreEqual(ExpectedRemaining, Fixture.LineCount('XJU12'), 'Only the complete valid selection may be deleted.');
        Assert.AreEqual(1, Fixture.LineCount('XOTHER'), 'The foreign batch must be unchanged.');
        Assert.AreEqual(LedgerBefore, Fixture.LedgerCount(), 'No ledger posting or deletion.');
        Fixture.Cleanup();
        Clear(Fixture);
    end;

    local procedure AssertResponseCodeInHelp(Response: JsonObject)
    var
        Handler: Interface "Msg Contract ori";
        Errors: JsonArray;
        Entry: JsonToken;
        CodeToken: JsonToken;
        Token: JsonToken;
    begin
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Update";
        Assert.IsTrue(Handler.GetErrors(Errors), 'Error chapter is required.');
        Response.Get('code', Token);
        foreach Entry in Errors do
            if Entry.AsObject().Get('code', CodeToken) then
                if CodeToken.AsValue().AsText() = Token.AsValue().AsText() then
                    exit;
        Assert.Fail('Missing refusal in contract: ' + Token.AsValue().AsText());
    end;

    local procedure AssertResponseLengths(Response: JsonObject; Deleted: Integer; Remaining: Integer)
    var
        Line: Record "Sustainability Jnl. Line";
        Token: JsonToken;
        Item: JsonToken;
        ItemJson: JsonObject;
        LineId: Guid;
        PreviousNo: Integer;
    begin
        Assert.IsTrue(Response.Get('deletedLineIds', Token), 'Deleted IDs are required.');
        Assert.AreEqual(Deleted, Token.AsArray().Count(), 'Deleted IDs match the unique count.');
        foreach Item in Token.AsArray() do begin
            Evaluate(LineId, Item.AsValue().AsText());
            Assert.IsFalse(Line.GetBySystemId(LineId), 'Every returned deleted ID must be absent.');
        end;
        PreviousNo := 0;
        Assert.IsTrue(Response.Get('remainingLines', Token), 'Remaining snapshot is required.');
        Assert.AreEqual(Remaining, Token.AsArray().Count(), 'Remaining snapshot matches its count.');
        foreach Item in Token.AsArray() do begin
            ItemJson := Item.AsObject();
            ItemJson.Get('id', Item);
            Evaluate(LineId, Item.AsValue().AsText());
            Assert.IsTrue(Line.GetBySystemId(LineId), 'Every remaining ID exists.');
            Assert.AreEqual('XJU12', Line."Journal Template Name", 'Remaining line belongs to the named template.');
            Assert.AreEqual('XJU12', Line."Journal Batch Name", 'Remaining line belongs to the named batch.');
            Fixture.AssertCount(ItemJson, 'lineNo', Line."Line No.");
            Fixture.AssertText(ItemJson, 'documentNo', Line."Document No.");
            Assert.IsTrue(Line."Line No." > PreviousNo, 'Remaining lines are ordered by line number.');
            PreviousNo := Line."Line No.";
        end;
    end;
}
