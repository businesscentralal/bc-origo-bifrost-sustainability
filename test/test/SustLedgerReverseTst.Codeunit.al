namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Exercises Sustainability.LedgerEntry.Reverse through the public dispatcher in English and Icelandic.</summary>
codeunit 98060 "Sust Ledger Reverse Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        AccountNo: Code[20];

    /// <summary>A confirmed request reverses the selected entries with negated values.</summary>
    [Test]
    procedure Scenario_AC03_ReverseByEntryNos()
    var
        Entry: Record "Sustainability Ledger Entry";
        Correction: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        First: Integer;
        Second: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            First := InsertEntry(0);
            Second := InsertEntry(0);
            Response := Dispatch(StrSubstNo('{"entryNos":[%1,%2],"expectedCount":2}', First, Second));
            AssertText(Response, 'status', 'Success');
            AssertNumber(Response, 'reversedCount', 2);
            Entry.Get(First);
            Assert.IsTrue(Entry.Reversed, 'The original must be marked reversed.');
            Correction.Get(Entry."Reversed by Entry No.");
            Assert.AreEqual(-10, Correction."Emission CO2", 'The correction entry must negate CO2.');
            Assert.AreEqual(First, Correction."Reversed Entry No.", 'The correction must refer to the original.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>A G/L entry selector reverses its unreversed sustainability entries.</summary>
    [Test]
    procedure Scenario_AC03_ReverseByGLEntryNo()
    var
        Entry: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(990001);
            Response := Dispatch('{"glEntryNo":990001,"expectedCount":1}');
            AssertText(Response, 'status', 'Success');
            Entry.Get(EntryNo);
            Assert.IsTrue(Entry.Reversed, 'The entry for the G/L entry must be reversed.');
            AssertRefusal('{"glEntryNo":990001,"expectedCount":1}', 'RecordNotFound');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>Already reversed entries and correction entries are refused and nothing changes.</summary>
    [Test]
    procedure Scenario_AC04_AlreadyReversedAndCorrection()
    var
        Entry: Record "Sustainability Ledger Entry";
        Ledger: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        First: Integer;
        Fresh: Integer;
        Count: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            First := InsertEntry(0);
            Dispatch(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', First));
            Entry.Get(First);
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', First), 'PreconditionFailed');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', Entry."Reversed by Entry No."), 'PreconditionFailed');
            Fresh := InsertEntry(0);
            Count := Ledger.Count();
            Response := Dispatch(StrSubstNo('{"entryNos":[%1,%2],"expectedCount":2}', Fresh, First));
            AssertText(Response, 'status', 'Error');
            Assert.AreEqual(Count, Ledger.Count(), 'A refusal must leave no partial data.');
            Entry.Get(Fresh);
            Assert.IsFalse(Entry.Reversed, 'The unreversed entry must stay untouched.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>A missing or wrong expectedCount reverses nothing.</summary>
    [Test]
    procedure Scenario_AC04_ExpectedCountRefusals()
    var
        Entry: Record "Sustainability Ledger Entry";
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(0);
            AssertRefusal(StrSubstNo('{"entryNos":[%1]}', EntryNo), 'ConfirmationRequired');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":"1"}', EntryNo), 'ConfirmationRequired');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":2}', EntryNo), 'ConfirmationMismatch');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":0}', EntryNo), 'ConfirmationRequired');
            Entry.Get(EntryNo);
            Assert.IsFalse(Entry.Reversed, 'Nothing may be reversed without a correct confirmation.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>Unknown keys, bad selectors and missing entries are refused.</summary>
    [Test]
    procedure Scenario_AC05_InputRefusals()
    var
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(0);
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":1,"entryNo":1}', EntryNo), 'UnknownParameter');
            AssertRefusal('{"expectedCount":1}', 'InvalidParameter');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"glEntryNo":5,"expectedCount":1}', EntryNo), 'InvalidParameter');
            AssertRefusal('{"entryNos":[],"expectedCount":1}', 'InvalidParameter');
            AssertRefusal('{"entryNos":["a"],"expectedCount":1}', 'InvalidParameter');
            AssertRefusal('{"entryNos":[2147483000],"expectedCount":1}', 'RecordNotFound');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>Business Central's own validation refuses entries of a blocked account and nothing is reversed.</summary>
    [Test]
    procedure Scenario_AC03_NativeValidationRollsBack()
    var
        Account: Record "Sustainability Account";
        Entry: Record "Sustainability Ledger Entry";
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(0);
            Account.Get(AccountNo);
            Account."Direct Posting" := false;
            Account.Modify();
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', EntryNo), 'BusinessCentralError');
            Entry.Get(EntryNo);
            Assert.IsFalse(Entry.Reversed, 'A native validation error must leave the entry unreversed.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>The posting permission set alone allows reversal; a user without the capability is refused and cannot discover it.</summary>
    [Test]
    procedure Scenario_ACP_Permissions()
    var
        Discovery: Interface "Msg Interface ori";
        MessageType: Enum "Message Type ori";
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(0);
            MessageType := MessageType::"Sustainability.LedgerEntry.Reverse";
            Discovery := MessageType;
            LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
            LowerPermissions.AddPermissionSet('Sust Rev Denied ori');
            Assert.IsFalse(Discovery.IsEnabled(), 'A user without the posting set must not discover the type.');
            AssertRefusal(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', EntryNo), 'PermissionDenied');
            LowerPermissions.SetOutsideO365Scope();
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>The posting set grants reversal without the Full role.</summary>
    [Test]
    procedure Scenario_ACP_PostingSetAllowsReversal()
    var
        Entry: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        EntryNo: Integer;
        LanguageId: Integer;
    begin
        foreach LanguageId in Languages() do begin
            Initialize(LanguageId);
            Seed();
            EntryNo := InsertEntry(0);
            LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
            LowerPermissions.AddPermissionSet('BIFROST SustPost ori');
            Response := Dispatch(StrSubstNo('{"entryNos":[%1],"expectedCount":1}', EntryNo));
            LowerPermissions.SetOutsideO365Scope();
            AssertText(Response, 'status', 'Success');
            Entry.Get(EntryNo);
            Assert.IsTrue(Entry.Reversed, 'The posting set must allow reversal.');
        end;
        GlobalLanguage(1033);
    end;

    /// <summary>Hidden is not blocked: an unconfigured company hides the type but a known call still runs.</summary>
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
            MessageType := MessageType::"Sustainability.LedgerEntry.Reverse";
            Discovery := MessageType;
            Assert.IsFalse(Discovery.IsEnabled(), 'Unconfigured type must be hidden.');
            Assert.IsFalse(IsInRoster(), 'The public roster must omit the unconfigured type.');
            AssertRefusal('{"entryNos":[2147483000],"expectedCount":1}', 'RecordNotFound');
            Seed();
            Assert.IsTrue(Discovery.IsEnabled(), 'A configured company must expose the type.');
            Assert.IsTrue(IsInRoster(), 'The public roster must include the configured type.');
        end;
        GlobalLanguage(1033);
    end;

    local procedure Initialize(LanguageId: Integer)
    begin
        // Assumption: Foundation Tests installed and EULA approved on the worker's own tenant.
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(LanguageId);
        AccountNo := 'XREVERSE';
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
    begin
        if not Setup.Get() then
            Setup.Insert();
        Setup."Country/Region Mandatory" := false;
        Setup."Resp. Center Mandatory" := false;
        Setup.Modify();
        if not Category.Get(AccountNo) then begin
            Category.Code := AccountNo;
            Category."Emission Scope" := Category."Emission Scope"::"Scope 1";
            Category.CO2 := true;
            Category.Insert();
        end;
        if not Subcategory.Get(AccountNo, AccountNo) then begin
            Subcategory."Category Code" := AccountNo;
            Subcategory.Code := AccountNo;
            Subcategory.Insert();
        end;
        if not Account.Get(AccountNo) then begin
            Account."No." := AccountNo;
            Account.Name := 'CRONUS reverse test';
            Account.Category := AccountNo;
            Account.Subcategory := AccountNo;
            Account."Account Type" := Account."Account Type"::Posting;
            Account.Insert();
        end;
        Account."Direct Posting" := true;
        Account.Blocked := false;
        Account.Modify();
        Commit();
    end;

    local procedure InsertEntry(GLEntryNo: Integer) EntryNo: Integer
    var
        Entry: Record "Sustainability Ledger Entry";
    begin
        Entry.Init();
        Entry."Entry No." := 0;
        Entry."Journal Template Name" := 'XREVERSE';
        Entry."Journal Batch Name" := 'XREVERSE';
        Entry."Posting Date" := DMY2Date(15, 1, 2026);
        Entry."Document No." := 'XREVERSE-001';
        Entry."Account No." := AccountNo;
        Entry."Emission CO2" := 10;
        Entry."CO2e Emission" := 10;
        Entry."G/L Entry No." := GLEntryNo;
        Entry.Insert();
        EntryNo := Entry."Entry No.";
        Commit();
    end;

    local procedure Dispatch(RequestText: Text) Response: JsonObject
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
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Sustainability.LedgerEntry.Reverse", Enum::"Message Version ori"::"1.0", '', 'XSUSTREVERSE', 'text/json', Input, TaskId, GlobalLanguage(), MessageId, Output, ContentType, ResponseTime);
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
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Help.MessageTypes.Get", Enum::"Message Version ori"::"1.0", '', 'XSUSTREVERSE', 'text/json', Input, TaskId, GlobalLanguage(), MessageId, Output, ContentType, ResponseTime);
        Output.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
        AssertText(Response, 'status', 'Success');
        Response.Get('result', Token);
        foreach Row in Token.AsArray() do begin
            Row.AsObject().Get('name', Name);
            if Name.AsValue().AsText() = 'Sustainability.LedgerEntry.Reverse' then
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

    local procedure AssertNumber(Response: JsonObject; Name: Text; Expected: Integer)
    var
        Token: JsonToken;
    begin
        Assert.IsTrue(Response.Get(Name, Token), 'Missing ' + Name);
        Assert.AreEqual(Expected, Token.AsValue().AsInteger(), Name);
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
