namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Foundation.NoSeries;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.Automation;
using System.Security.User;
using System.TestLibraries.Utilities;

/// <summary>Self-contained journal fixtures and public-dispatcher calls for issue 7.</summary>
codeunit 98042 "Sust Jnl Create Fixture ori"
{
    var
        Assert: Codeunit "Library Assert";
        SnapshotLineTok: Label '%1|%2|%3|%4|%5|%6|%7|%8;', Locked = true;

    /// <summary>Creates isolated X-prefixed demo setup, accounts, a template and a batch.</summary>
    procedure Initialize()
    var
        JournalLine: Record "Sustainability Jnl. Line";
        Batch: Record "Sustainability Jnl. Batch";
        JournalTemplate: Record "Sustainability Jnl. Template";
        Account: Record "Sustainability Account";
        Category: Record "Sustain. Account Category";
        Subcategory: Record "Sustain. Account Subcategory";
        Setup: Record "Sustainability Setup";
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.DeleteAll();
        Batch.SetRange("Journal Template Name", 'XJ7');
        Batch.DeleteAll();
        if not JournalTemplate.Get('XJ7') then begin
            JournalTemplate.Name := 'XJ7';
            JournalTemplate.Insert();
        end;
        if not Setup.Get() then
            Setup.Insert();
        if not Category.Get('XJ7') then begin
            Category.Code := 'XJ7';
            Category.Insert();
        end;
        Category."Emission Scope" := Category."Emission Scope"::"Scope 1";
        Category."Calculation Foundation" := Category."Calculation Foundation"::"Fuel/Electricity";
        Category.CO2 := true;
        Category.CH4 := true;
        Category.N2O := true;
        Category.Modify();
        if not Subcategory.Get('XJ7', 'XJ7') then begin
            Subcategory."Category Code" := 'XJ7';
            Subcategory.Code := 'XJ7';
            Subcategory.Insert();
        end;
        Subcategory."Emission Factor CO2" := 2;
        Subcategory."Emission Factor CH4" := 3;
        Subcategory."Emission Factor N2O" := 4;
        Subcategory.Modify();
        if not Account.Get('XJ7') then begin
            Account."No." := 'XJ7';
            Account.Insert();
        end;
        Account.Name := 'X Journal test';
        Account.Category := 'XJ7';
        Account.Subcategory := 'XJ7';
        Account.Blocked := false;
        Account."Direct Posting" := true;
        Account."Account Type" := Account."Account Type"::Posting;
        Account.Modify();
        if not NoSeries.Get('XJ7') then begin
            NoSeries.Code := 'XJ7';
            NoSeries."Default Nos." := true;
            NoSeries.Insert();
        end;
        NoSeriesLine.SetRange("Series Code", 'XJ7');
        NoSeriesLine.DeleteAll();
        NoSeriesLine.Init();
        NoSeriesLine."Series Code" := 'XJ7';
        NoSeriesLine."Line No." := 10000;
        NoSeriesLine."Starting No." := 'X00001';
        NoSeriesLine."Ending No." := 'X99999';
        NoSeriesLine."Increment-by No." := 1;
        NoSeriesLine.Open := true;
        NoSeriesLine.Insert();
        Batch.Init();
        Batch."Journal Template Name" := 'XJ7';
        Batch.Name := 'XJ7';
        Batch."No Series" := 'XJ7';
        Batch.Insert();
        Commit();
    end;

    /// <summary>Creates an unrelated open approval for another approver before restricting permissions.</summary>
    procedure CreateUnrelatedOpenApproval() EntryNo: Integer
    var
        Account: Record "Sustainability Account";
        ApprovalEntry: Record "Approval Entry";
    begin
        Account.Get('XJ7');
        ApprovalEntry."Table ID" := Database::"Sustainability Account";
        ApprovalEntry."Record ID to Approve" := Account.RecordId();
        ApprovalEntry.Status := ApprovalEntry.Status::Open;
        ApprovalEntry."Sender ID" := 'XJ7-SENDER';
        ApprovalEntry."Approver ID" := 'XJ7-APPROVER';
        Assert.AreNotEqual(UserId(), ApprovalEntry."Approver ID", 'The caller must not be the unrelated approver.');
        ApprovalEntry.Insert();
        EntryNo := ApprovalEntry."Entry No.";
        Commit();
    end;

    /// <summary>Removes only the approval entry created by this test, outside restricted permissions.</summary>
    procedure DeleteOpenApproval(EntryNo: Integer)
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.Get(EntryNo);
        ApprovalEntry.Delete();
        Commit();
    end;

    /// <summary>Creates an open batch approval for another user to exercise the native cancellation-permission read.</summary>
    procedure CreateBatchOpenApproval() EntryNo: Integer
    var
        Batch: Record "Sustainability Jnl. Batch";
        ApprovalEntry: Record "Approval Entry";
    begin
        Batch.Get('XJ7', 'XJ7');
        ApprovalEntry."Table ID" := Database::"Sustainability Jnl. Batch";
        ApprovalEntry."Record ID to Approve" := Batch.RecordId();
        ApprovalEntry.Status := ApprovalEntry.Status::Open;
        ApprovalEntry."Sender ID" := 'XJ7-SENDER';
        ApprovalEntry."Approver ID" := 'XJ7-APPROVER';
        Assert.AreNotEqual(UserId(), ApprovalEntry."Approver ID", 'The caller must not be the batch approver.');
        ApprovalEntry.Insert();
        EntryNo := ApprovalEntry."Entry No.";
        Commit();
    end;

    /// <summary>Checks the fixture's exact line count, including pre-existing lines after a refusal.</summary>
    procedure AssertLineCount(Expected: Integer)
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        Assert.AreEqual(Expected, JournalLine.Count(), 'A request must retain the expected journal line count.');
    end;

    /// <summary>Builds a valid request with one manual-emission line.</summary>
    procedure Request() RequestJson: JsonObject
    begin
        RequestJson := Request('XJ7-001');
    end;

    /// <summary>Builds a valid request with one manual-emission line carrying a document number.</summary>
    procedure Request(DocumentNo: Text) RequestJson: JsonObject
    var
        Lines: JsonArray;
    begin
        Lines.Add(Line(DocumentNo));
        RequestJson.Add('templateName', 'XJ7');
        RequestJson.Add('batchName', 'XJ7');
        RequestJson.Add('lines', Lines);
    end;

    /// <summary>Builds an independent valid line.</summary>
    procedure Line() LineJson: JsonObject
    begin
        LineJson := Line('XJ7-001');
    end;

    /// <summary>Builds an independent valid line with a distinguishable document number.</summary>
    procedure Line(DocumentNo: Text) LineJson: JsonObject
    begin
        LineJson.Add('postingDate', '2026-01-15');
        LineJson.Add('documentNo', DocumentNo);
        LineJson.Add('accountNo', 'XJ7');
        LineJson.Add('emissionCO2', 10);
        LineJson.Add('emissionCH4', 2);
        LineJson.Add('emissionN2O', 3);
    end;

    /// <summary>Runs the real transaction and language path through Foundation's public dispatcher.</summary>
    procedure Invoke(RequestJson: JsonObject; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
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
            RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseContent, ContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), 'The dispatcher must return JSON: ' + ResponseText);
    end;

    /// <summary>Asserts an exact response string property.</summary>
    procedure AssertText(Response: JsonObject; PropertyName: Text; Expected: Text)
    var
        Token: JsonToken;
        ResponseText: Text;
    begin
        Response.WriteTo(ResponseText);
        Assert.IsTrue(Response.Get(PropertyName, Token), ResponseText);
        Assert.AreEqual(Expected, Token.AsValue().AsText(), ResponseText);
    end;

    /// <summary>Asserts no fixture lines survived a refusal.</summary>
    procedure AssertNoLines()
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        Assert.IsTrue(JournalLine.IsEmpty(), 'A refused request must retain no journal lines.');
    end;

    /// <summary>Serializes the exact fixture template and batch line set, including identity and values.</summary>
    procedure BatchLineSnapshot() Snapshot: Text
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.SetRange("Journal Batch Name", 'XJ7');
        if JournalLine.FindSet() then
            repeat
                Snapshot += StrSubstNo(SnapshotLineTok, JournalLine."Line No.", JournalLine."Document No.", JournalLine."Account No.",
                    Format(JournalLine."Posting Date", 0, 9), Format(JournalLine."Emission CO2", 0, 9), Format(JournalLine."Emission CH4", 0, 9),
                    Format(JournalLine."Emission N2O", 0, 9), JournalLine."Country/Region Code");
            until JournalLine.Next() = 0;
    end;

    /// <summary>Counts the exact fixture template and batch lines carrying a document number.</summary>
    procedure BatchLineCount(DocumentNo: Code[20]): Integer
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.SetRange("Journal Batch Name", 'XJ7');
        if DocumentNo <> '' then
            JournalLine.SetRange("Document No.", DocumentNo);
        exit(JournalLine.Count());
    end;

    /// <summary>Removes the fixture-owned lines of the exact template and batch.</summary>
    procedure DeleteBatchLines()
    var
        JournalLine: Record "Sustainability Jnl. Line";
    begin
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.SetRange("Journal Batch Name", 'XJ7');
        JournalLine.DeleteAll();
        Commit();
    end;

    /// <summary>Reads back whether the exact batch approval entry is still open for the fixture batch.</summary>
    procedure IsOpenBatchApproval(EntryNo: Integer): Boolean
    var
        Batch: Record "Sustainability Jnl. Batch";
        ApprovalEntry: Record "Approval Entry";
    begin
        if not ApprovalEntry.Get(EntryNo) then
            exit(false);
        Batch.Get('XJ7', 'XJ7');
        exit((ApprovalEntry.Status = ApprovalEntry.Status::Open) and (ApprovalEntry."Record ID to Approve" = Batch.RecordId()) and
            (ApprovalEntry."Table ID" = Database::"Sustainability Jnl. Batch"));
    end;

    /// <summary>Makes the caller an approval administrator so the native active-batch check applies; returns the prior state.</summary>
    procedure EnableApprovalAdministrator(var Existed: Boolean; var WasAdministrator: Boolean)
    var
        UserSetup: Record "User Setup";
    begin
        Existed := UserSetup.Get(UserId());
        WasAdministrator := Existed and UserSetup."Approval Administrator";
        if not Existed then begin
            UserSetup.Init();
            UserSetup."User ID" := CopyStr(UserId(), 1, MaxStrLen(UserSetup."User ID"));
            UserSetup.Insert();
        end;
        UserSetup."Approval Administrator" := true;
        UserSetup.Modify();
        Commit();
    end;

    /// <summary>Restores the caller's User Setup exactly as found before EnableApprovalAdministrator.</summary>
    procedure RestoreApprovalAdministrator(Existed: Boolean; WasAdministrator: Boolean)
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            exit;
        if Existed then begin
            UserSetup."Approval Administrator" := WasAdministrator;
            UserSetup.Modify();
        end else
            UserSetup.Delete();
        Commit();
    end;

    /// <summary>Asserts a response string property contains a fragment.</summary>
    procedure AssertContains(Response: JsonObject; PropertyName: Text; Fragment: Text)
    var
        Token: JsonToken;
        ResponseText: Text;
    begin
        Response.WriteTo(ResponseText);
        Assert.IsTrue(Response.Get(PropertyName, Token), ResponseText);
        Assert.IsTrue(Token.AsValue().AsText().Contains(Fragment), ResponseText);
    end;

    /// <summary>Asserts the serialized response does not contain a fragment.</summary>
    procedure AssertNotContains(Response: JsonObject; Fragment: Text)
    var
        ResponseText: Text;
    begin
        Response.WriteTo(ResponseText);
        Assert.IsFalse(ResponseText.Contains(Fragment), ResponseText);
    end;
}
