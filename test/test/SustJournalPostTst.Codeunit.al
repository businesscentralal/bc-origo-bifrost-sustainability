namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Foundation.NoSeries;
using Microsoft.Foundation.UOM;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Exercises Sustainability.Journal.Post through the public dispatcher in English and Icelandic (#10).</summary>
codeunit 98055 "Sust Journal Post Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        TemplateName: Code[10];
        BatchName: Code[10];
        AccountNo: Code[20];

    /// <summary>AC03/AC06/AC07/AC08: preview then post of the unchanged batch gives the same entries and totals.</summary>
    [Test]
    [HandlerFunctions('PostedMessageHandler')]
    procedure Scenario_AC06_PreviewThenPostEqualTotals()
    var
        Line: Record "Sustainability Jnl. Line";
        Ledger: Record "Sustainability Ledger Entry";
        PreviewResponse: JsonObject;
        PostResponse: JsonObject;
        Token: JsonToken;
        LedgerCount: Integer;
        ExpectedCount: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            AddLine(20000, 5);
            LedgerCount := Ledger.Count();
            // [GIVEN] A preview reports the count Post requires and names Post as the next step.
            PreviewResponse := Preview();
            AssertText(PreviewResponse, 'status', 'Success');
            ExpectedCount := IntegerOf(PreviewResponse, 'expectedCount');
            Assert.AreEqual(2, ExpectedCount, 'Preview must report the journal line count.');
            PreviewResponse.Get('nextStep', Token);
            Assert.IsTrue(StrPos(Token.AsValue().AsText(), 'Sustainability.Journal.Post') > 0, 'nextStep must name the Post type.');
            Assert.IsTrue(StrPos(Token.AsValue().AsText(), 'expectedCount 2') > 0, 'nextStep must carry the expectedCount.');
            // [WHEN] The unchanged batch is posted with that count.
            PostResponse := Dispatch(PostRequest(ExpectedCount));
            // [THEN] Same totals per gas, real entries, consumed lines.
            AssertText(PostResponse, 'status', 'Success');
            AssertText(PostResponse, 'rollback', 'false');
            Assert.AreEqual(2, IntegerOf(PostResponse, 'postedLines'), 'Both lines must be posted.');
            Assert.AreEqual(TotalOf(PreviewResponse, 'CO2'), TotalOf(PostResponse, 'CO2'), 'CO2 totals must match the preview.');
            Assert.AreEqual(TotalOf(PreviewResponse, 'CH4'), TotalOf(PostResponse, 'CH4'), 'CH4 totals must match the preview.');
            Assert.AreEqual(TotalOf(PreviewResponse, 'N2O'), TotalOf(PostResponse, 'N2O'), 'N2O totals must match the preview.');
            Assert.AreEqual(TotalOf(PreviewResponse, 'CO2e'), TotalOf(PostResponse, 'CO2e'), 'CO2e totals must match the preview.');
            Assert.AreEqual(15, TotalOf(PostResponse, 'CO2'), 'The standard engine must post both CO2 values.');
            Assert.AreEqual(IntegerOf(PreviewResponse, 'entryCount'), IntegerOf(PostResponse, 'entryCount'), 'Entry counts must match the preview.');
            Assert.AreEqual(LedgerCount + 2, Ledger.Count(), 'Two ledger entries must be posted.');
            Assert.AreEqual(IntegerOf(PostResponse, 'firstEntryNo') + 1, IntegerOf(PostResponse, 'lastEntryNo'), 'The entry range must cover both entries.');
            Ledger.Get(IntegerOf(PostResponse, 'lastEntryNo'));
            Assert.AreEqual(AccountNo, Ledger."Account No.", 'The range must name the posted entries.');
            Assert.AreEqual(0, LineCount(), 'Posted journal lines must be removed.');
            Assert.IsFalse(Line.Get(TemplateName, BatchName, 10000), 'The posted line must be gone.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC08: a batch changed after its preview is refused because expectedCount no longer matches.</summary>
    [Test]
    procedure Scenario_AC08_ChangedBatchRefused()
    var
        Ledger: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        ExpectedCount: Integer;
        LedgerCount: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            ExpectedCount := IntegerOf(Preview(), 'expectedCount');
            AddLine(20000, 5);
            LedgerCount := Ledger.Count();
            Response := Dispatch(PostRequest(ExpectedCount));
            AssertText(Response, 'status', 'Error');
            AssertText(Response, 'code', 'ConfirmationMismatch');
            Assert.AreEqual(2, IntegerOf(Response, 'expectedCount'), 'The refusal must report the current count.');
            AssertErrorEntry(Response);
            Assert.AreEqual(LedgerCount, Ledger.Count(), 'Nothing may be posted.');
            Assert.AreEqual(2, LineCount(), 'The journal must be unchanged.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC04: missing or invalid expectedCount is refused and posts nothing.</summary>
    [Test]
    procedure Scenario_AC04_MissingOrWrongExpectedCount()
    var
        Ledger: Record "Sustainability Ledger Entry";
        LedgerCount: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            LedgerCount := Ledger.Count();
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT"}', 'ConfirmationRequired');
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":"1"}', 'InvalidParameter');
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":1.5}', 'InvalidParameter');
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":0}', 'InvalidParameter');
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":null}', 'InvalidParameter');
            AssertRefusal(PostRequest(2), 'ConfirmationMismatch');
            Assert.AreEqual(LedgerCount, Ledger.Count(), 'Nothing may be posted.');
            Assert.AreEqual(1, LineCount(), 'The journal must be unchanged.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC04: a batch that fails the standard check is refused with the check errors.</summary>
    [Test]
    procedure Scenario_AC04_BatchNotReady()
    var
        Line: Record "Sustainability Jnl. Line";
        Ledger: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        Token: JsonToken;
        LedgerCount: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            Line.Get(TemplateName, BatchName, 10000);
            Line."Posting Date" := 0D;
            Line.Description := '';
            Line.Modify();
            Commit();
            LedgerCount := Ledger.Count();
            Response := Dispatch(PostRequest(1));
            AssertText(Response, 'code', 'PreconditionFailed');
            Assert.IsTrue(Response.Get('journalErrors', Token), 'Standard check errors must be included.');
            Assert.IsTrue(Token.AsArray().Count() >= 2, 'Both invalid fields must be reported.');
            AssertErrorEntry(Response);
            Assert.AreEqual(LedgerCount, Ledger.Count(), 'Nothing may be posted.');
            Assert.IsTrue(Line.Get(TemplateName, BatchName, 10000), 'Refusal must preserve the line.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>#54 AC2/AC3/AC4: post refuses a batch without a number series, keeps the lines, and posts once the series is set.</summary>
    [Test]
    [HandlerFunctions('PostedMessageHandler')]
    procedure Scenario_54_AC2_AC3_AC4_MissingSeries()
    var
        Ledger: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        UsedBefore: Code[20];
        LedgerCount: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            SetBatchSeries('');
            UsedBefore := LastNoUsed();
            LedgerCount := Ledger.Count();
            Response := Dispatch(PostRequest(1));
            AssertText(Response, 'status', 'Error');
            AssertText(Response, 'code', 'PreconditionFailed');
            AssertErrorEntry(Response);
            AssertMissingSeriesEntry(Response, 1);
            Assert.AreEqual(LedgerCount, Ledger.Count(), 'The refusal must not post.');
            Assert.AreEqual(1, LineCount(), 'The refusal must keep the line.');
            Assert.AreEqual(UsedBefore, LastNoUsed(), 'The refusal must not use a number.');
            SetBatchSeries(TemplateName);
            AssertText(Preview(), 'status', 'Success');
            Response := Dispatch(PostRequest(1));
            AssertText(Response, 'status', 'Success');
            Assert.AreEqual(1, IntegerOf(Response, 'postedLines'), 'The line must be posted.');
            Assert.AreEqual(LedgerCount + 1, Ledger.Count(), 'One ledger entry must be posted.');
            Assert.AreEqual(0, LineCount(), 'The posted line must be removed.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC05 and parameters: unknown keys, invalid codes, unknown and empty batches never reach posting.</summary>
    [Test]
    procedure Scenario_AC05_RejectUnknownAndInvalidParameters()
    var
        Line: Record "Sustainability Jnl. Line";
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            AssertRefusal('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":1,"expectedCnt":1}', 'UnknownParameter');
            AssertRefusal('{"templateName":"XPOST","expectedCount":1}', 'InvalidParameter');
            AssertRefusal('{"templateName":"XPOST","batchName":"XNOSUCH","expectedCount":1}', 'RecordNotFound');
            Line.SetRange("Journal Template Name", TemplateName);
            Line.SetRange("Journal Batch Name", BatchName);
            Line.DeleteAll();
            Commit();
            AssertRefusal(PostRequest(1), 'PreconditionFailed');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC-P: the posting set posts; the Full role does not include posting.</summary>
    [Test]
    [HandlerFunctions('PostedMessageHandler')]
    procedure Scenario_ACP_PostSetPostsFullDoesNot()
    var
        Discovery: Interface "Msg Interface ori";
        MessageType: Enum "Message Type ori";
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            MessageType := MessageType::"Sustainability.Journal.Post";
            Discovery := MessageType;
            LowerPermissions.SetExactPermissionSet('BIFROST Full ori');
            LowerPermissions.AddPermissionSet('BIFROST SustFull ori');
            Assert.IsFalse(Discovery.IsEnabled(), 'Full must not include posting.');
            AssertRefusal(PostRequest(1), 'PermissionDenied');
            LowerPermissions.SetOutsideO365Scope();
            Assert.AreEqual(1, LineCount(), 'A refused caller must not post.');
            LowerPermissions.SetExactPermissionSet('D365 READ');
            LowerPermissions.AddPermissionSet('BIFROST Read ori');
            LowerPermissions.AddPermissionSet('BIFROST SustPost ori');
            Assert.IsTrue(Discovery.IsEnabled(), 'The posting set must expose the type.');
            AssertText(Dispatch(PostRequest(1)), 'status', 'Success');
            LowerPermissions.SetOutsideO365Scope();
            Assert.AreEqual(0, LineCount(), 'The posting set must post the batch.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC04: a caller without the capability permission is refused and the type is hidden.</summary>
    [Test]
    procedure Scenario_ACP_NoCapabilityPermission()
    var
        Discovery: Interface "Msg Interface ori";
        MessageType: Enum "Message Type ori";
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
            LowerPermissions.AddPermissionSet('Sust Post Denied ori');
            MessageType := MessageType::"Sustainability.Journal.Post";
            Discovery := MessageType;
            Assert.IsFalse(Discovery.IsEnabled(), 'A user without capability permission must not discover the type.');
            AssertRefusal(PostRequest(1), 'PermissionDenied');
            LowerPermissions.SetOutsideO365Scope();
            Assert.AreEqual(1, LineCount(), 'A refused caller must not post.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC-V: hidden when unconfigured, still callable; shown when configured.</summary>
    [Test]
    procedure Scenario_ACV_UnconfiguredHiddenButCallable()
    var
        Account: Record "Sustainability Account";
        Setup: Record "Sustainability Setup";
        Discovery: Interface "Msg Interface ori";
        MessageType: Enum "Message Type ori";
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Account.DeleteAll();
            if not Setup.Get() then
                Setup.Insert();
            Setup."Emission Unit of Measure Code" := '';
            Setup.Modify();
            Commit();
            MessageType := MessageType::"Sustainability.Journal.Post";
            Discovery := MessageType;
            Assert.IsFalse(Discovery.IsEnabled(), 'Unconfigured type must be hidden.');
            Assert.IsFalse(IsInRoster(), 'The public roster must omit the unconfigured type.');
            AssertRefusal('{"templateName":"XUNKNOWN","batchName":"XUNKNOWN","expectedCount":1}', 'RecordNotFound');
            Seed();
            Assert.IsTrue(Discovery.IsEnabled(), 'A configured company must expose the type.');
            Assert.IsTrue(IsInRoster(), 'The public roster must include the configured type.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>AC-H: the contract declares the irreversible effect, the posting set and a required expectedCount.</summary>
    [Test]
    procedure Scenario_ACH_ContractChapters()
    var
        Contract: Interface "Msg Contract ori";
        MessageType: Enum "Message Type ori";
        Effect: JsonObject;
        Parameters: JsonArray;
        Errors: JsonArray;
        Text: Text;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Clear(Effect);
            Clear(Parameters);
            Clear(Errors);
            MessageType := MessageType::"Sustainability.Journal.Post";
            Contract := MessageType;
            Assert.IsTrue(Contract.GetEffect(Effect), 'Effect chapter required.');
            AssertText(Effect, 'effect', 'irreversible');
            AssertText(Effect, 'permissionSet', 'BIFROST SustPost ori');
            Assert.IsTrue(Contract.GetParameters(Parameters), 'Parameters chapter required.');
            Parameters.WriteTo(Text);
            Assert.IsTrue(StrPos(Text, '"expectedCount"') > 0, 'expectedCount must be a declared parameter.');
            Assert.IsTrue(Contract.GetErrors(Errors), 'Errors chapter required.');
            Errors.WriteTo(Text);
            Assert.IsTrue(StrPos(Text, 'ConfirmationMismatch') > 0, 'The mismatch refusal must be documented.');
            Assert.IsTrue(StrPos(Text, 'PreconditionFailed') > 0, 'The journal-check refusal must be documented.');
        end;
        GlobalLanguage(1033);
    end;

    [MessageHandler]
    procedure PostedMessageHandler(Message: Text[1024])
    begin
    end;

    local procedure AssertErrorEntry(Response: JsonObject)
    var
        Token: JsonToken;
        Entry: JsonToken;
    begin
        Assert.IsTrue(Response.Get('errors', Token), 'The Foundation errors array is required.');
        Token.AsArray().Get(0, Entry);
        Assert.IsTrue(Entry.AsObject().Contains('code') and Entry.AsObject().Contains('when') and Entry.AsObject().Contains('fix'), 'Each error needs code, when and fix.');
    end;

    local procedure Initialize(LanguageId: Integer)
    begin
        // Assumption: Foundation Tests installed and EULA approved on the worker's own tenant.
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(LanguageId);
        TemplateName := 'XPOST';
        BatchName := 'XDEFAULT';
        AccountNo := 'XPOST';
    end;

    local procedure SetBatchSeries(SeriesCode: Code[20])
    var
        Batch: Record "Sustainability Jnl. Batch";
    begin
        Batch.Get(TemplateName, BatchName);
        Batch."No Series" := SeriesCode;
        Batch.Modify();
        Commit();
    end;

    local procedure AssertMissingSeriesEntry(Response: JsonObject; ExpectedEntries: Integer)
    var
        Batch: Record "Sustainability Jnl. Batch";
        Token: JsonToken;
        Row: JsonToken;
        Next: JsonToken;
    begin
        Assert.IsTrue(Response.Get('journalErrors', Token), 'The journal errors must be returned.');
        Assert.AreEqual(ExpectedEntries, Token.AsArray().Count(), 'Unexpected number of journal errors.');
        Token.AsArray().Get(0, Row);
        AssertText(Row.AsObject(), 'lineNo', '0');
        AssertText(Row.AsObject(), 'fieldName', Batch.FieldCaption("No Series"));
        if GlobalLanguage() = 1039 then
            AssertText(Row.AsObject(), 'message', StrSubstNo('Keyrsla sjálfbærnibókar %1/%2 hefur enga númeraröð og því er ekki hægt að bóka hana.', TemplateName, BatchName))
        else
            AssertText(Row.AsObject(), 'message', StrSubstNo('Sustainability journal batch %1/%2 has no number series, so it cannot be posted.', TemplateName, BatchName));
        Assert.IsTrue(Response.Get('nextStep', Next), 'A missing series needs a next step.');
        Assert.IsTrue(Next.AsValue().AsText().Contains(TemplateName + '/' + BatchName), 'The next step must name the batch.');
        Assert.IsTrue(Next.AsValue().AsText().Contains('Data.Records.Set'), 'The next step must say how to set the series.');
    end;

    local procedure LastNoUsed(): Code[20]
    var
        SeriesLine: Record "No. Series Line";
    begin
        SeriesLine.Get(TemplateName, 10000);
        exit(SeriesLine."Last No. Used");
    end;

    local procedure Languages() Result: List of [Integer]
    begin
        Result.Add(1033);
        Result.Add(1039);
    end;

    local procedure Seed()
    var
        Setup: Record "Sustainability Setup";
        Category: Record "Sustain. Account Category";
        Subcategory: Record "Sustain. Account Subcategory";
        Account: Record "Sustainability Account";
        JournalTemplate: Record "Sustainability Jnl. Template";
        Batch: Record "Sustainability Jnl. Batch";
        Line: Record "Sustainability Jnl. Line";
        UOM: Record "Unit of Measure";
        NoSeries: Record "No. Series";
        SeriesLine: Record "No. Series Line";
    begin
        if not Setup.Get() then
            Setup.Insert();
        Setup."Country/Region Mandatory" := false;
        Setup."Resp. Center Mandatory" := false;
        Setup.Modify();
        if not UOM.Get('XKG') then begin
            UOM.Code := 'XKG';
            UOM.Insert();
        end;
        if not Category.Get(AccountNo) then begin
            Category.Code := AccountNo;
            Category."Emission Scope" := Category."Emission Scope"::"Scope 1";
            Category.CO2 := true;
            Category.CH4 := true;
            Category.N2O := true;
            Category.Insert();
        end;
        if not Subcategory.Get(AccountNo, AccountNo) then begin
            Subcategory."Category Code" := AccountNo;
            Subcategory.Code := AccountNo;
            Subcategory.Insert();
        end;
        if not Account.Get(AccountNo) then begin
            Account."No." := AccountNo;
            Account.Name := 'CRONUS posting test';
            Account.Category := AccountNo;
            Account.Subcategory := AccountNo;
            Account."Account Type" := Account."Account Type"::Posting;
            Account."Direct Posting" := true;
            Account.Insert();
        end;
        if not NoSeries.Get(TemplateName) then begin
            NoSeries.Code := TemplateName;
            NoSeries."Default Nos." := true;
            NoSeries."Manual Nos." := true;
            NoSeries.Insert();
            SeriesLine."Series Code" := TemplateName;
            SeriesLine."Line No." := 10000;
            SeriesLine."Starting No." := 'XPOST-001';
            SeriesLine."Ending No." := 'XPOST-999';
            SeriesLine."Increment-by No." := 1;
            SeriesLine.Open := true;
            SeriesLine.Insert();
        end;
        if not JournalTemplate.Get(TemplateName) then begin
            JournalTemplate.Name := TemplateName;
            JournalTemplate.Insert();
        end;
        if not Batch.Get(TemplateName, BatchName) then begin
            Batch."Journal Template Name" := TemplateName;
            Batch.Name := BatchName;
            Batch.Insert();
        end;
        Batch."No Series" := TemplateName;
        Batch.Modify();
        Line.SetRange("Journal Template Name", TemplateName);
        Line.SetRange("Journal Batch Name", BatchName);
        Line.DeleteAll();
        Line.Init();
        Line."Journal Template Name" := TemplateName;
        Line."Journal Batch Name" := BatchName;
        Line."Line No." := 10000;
        Line."Posting Date" := DMY2Date(15, 1, 2026);
        Line."Document No." := 'XPOST-001';
        Line.Description := 'CRONUS posting test';
        Line."Account No." := AccountNo;
        Line."Account Category" := AccountNo;
        Line."Account Subcategory" := AccountNo;
        Line."Unit of Measure" := 'XKG';
        Line."Manual Input" := true;
        Line."Emission CO2" := 10;
        Line."Emission CH4" := 2;
        Line."Emission N2O" := 1;
        Line.Insert();
        Commit();
    end;

    local procedure AddLine(LineNo: Integer; CO2: Decimal)
    var
        Line: Record "Sustainability Jnl. Line";
    begin
        Line.Get(TemplateName, BatchName, 10000);
        Line."Line No." := LineNo;
        Line."Emission CO2" := CO2;
        Line.Insert();
        Commit();
    end;

    local procedure TotalOf(Response: JsonObject; Name: Text): Decimal
    var
        Token: JsonToken;
    begin
        Response.Get('totals', Token);
        Token.AsObject().Get(Name, Token);
        exit(Token.AsValue().AsDecimal());
    end;

    local procedure IntegerOf(Response: JsonObject; Name: Text): Integer
    var
        Token: JsonToken;
        ActualResponse: Text;
    begin
        Response.WriteTo(ActualResponse);
        Assert.IsTrue(Response.Get(Name, Token), 'Missing ' + Name + ': ' + ActualResponse);
        exit(Token.AsValue().AsInteger());
    end;

    local procedure LineCount(): Integer
    var
        Line: Record "Sustainability Jnl. Line";
    begin
        Line.SetRange("Journal Template Name", TemplateName);
        Line.SetRange("Journal Batch Name", BatchName);
        exit(Line.Count());
    end;

    local procedure PostRequest(ExpectedCount: Integer): Text
    begin
        exit(StrSubstNo('{"templateName":"XPOST","batchName":"XDEFAULT","expectedCount":%1}', ExpectedCount));
    end;

    local procedure Dispatch(RequestText: Text) Response: JsonObject
    begin
        Response := DispatchType(Enum::"Message Type ori"::"Sustainability.Journal.Post", RequestText);
    end;

    local procedure Preview() Response: JsonObject
    begin
        Response := DispatchType(Enum::"Message Type ori"::"Sustainability.Journal.PreviewPost", '{"templateName":"XPOST","batchName":"XDEFAULT"}');
    end;

    local procedure DispatchType(MessageType: Enum "Message Type ori"; RequestText: Text) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        Input: BigText;
        Output: BigText;
        ContentType: Text[100];
        ResponseText: Text;
        MessageId: Guid;
        TaskId: Guid;
        ResponseTime: Duration;
    begin
        Input.AddText(RequestText);
        Commit();
        Dispatcher.EnqueueAndProcess(MessageType, Enum::"Message Version ori"::"1.0", '', 'XSUSTPOST', 'text/json', Input, TaskId, GlobalLanguage(), MessageId, Output, ContentType, ResponseTime);
        Output.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), 'Dispatcher must return JSON: ' + ResponseText);
    end;

    local procedure IsInRoster(): Boolean
    var
        Dispatcher: Codeunit "Dispatcher ori";
        Input: BigText;
        Output: BigText;
        ContentType: Text[100];
        ResponseText: Text;
        MessageId: Guid;
        TaskId: Guid;
        ResponseTime: Duration;
        Response: JsonObject;
        Token: JsonToken;
        Row: JsonToken;
        Name: JsonToken;
    begin
        Input.AddText('{"onlyEnabled":true}');
        Commit();
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Help.MessageTypes.Get", Enum::"Message Version ori"::"1.0", '', 'XSUSTPOST', 'text/json', Input, TaskId, GlobalLanguage(), MessageId, Output, ContentType, ResponseTime);
        Output.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
        AssertText(Response, 'status', 'Success');
        Response.Get('result', Token);
        foreach Row in Token.AsArray() do begin
            Row.AsObject().Get('name', Name);
            if Name.AsValue().AsText() = 'Sustainability.Journal.Post' then
                exit(true);
        end;
        exit(false);
    end;

    local procedure AssertRefusal(RequestText: Text; ExpectedCode: Text)
    var
        Response: JsonObject;
    begin
        Response := Dispatch(RequestText);
        AssertText(Response, 'status', 'Error');
        AssertText(Response, 'code', ExpectedCode);
    end;

    local procedure AssertText(Response: JsonObject; Name: Text; Expected: Text)
    var
        Token: JsonToken;
        ActualResponse: Text;
    begin
        Response.WriteTo(ActualResponse);
        Assert.IsTrue(Response.Get(Name, Token), 'Missing ' + Name + ': ' + ActualResponse);
        Assert.AreEqual(Expected, Token.AsValue().AsText(), ActualResponse);
    end;
}
