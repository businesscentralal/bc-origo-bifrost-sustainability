namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Origo.Bifrost;
using System.TestLibraries.Utilities;

/// <summary>Self-contained demo fixtures for issue 12, cleaned after each public-dispatch scenario.</summary>
codeunit 98067 "Sust Jnl Update Fixture ori"
{
    EventSubscriberInstance = Manual;

    var
        Assert: Codeunit "Library Assert";
        Policy: RecordRef;
        FailDelete: Boolean;
        DeleteEvents: Integer;
        PolicyExisted: Boolean;
        SavedRestriction: Integer;
        RestrictedField: Integer;
        RestrictTableRead: Boolean;
        RestrictTableWrite: Boolean;

    /// <summary>Creates three lines in the selected batch and one foreign line.</summary>
    procedure Initialize()
    var
        JournalTemplate: Record "Sustainability Jnl. Template";
        Batch: Record "Sustainability Jnl. Batch";
        Account: Record "Sustainability Account";
    begin
        Cleanup();
        JournalTemplate.Name := 'XJU12';
        JournalTemplate.Insert();
        Batch."Journal Template Name" := JournalTemplate.Name;
        Batch.Name := 'XJU12';
        Batch.Insert();
        Batch.Name := 'XOTHER';
        Batch.Insert();
        Account."No." := 'XJU12';
        Account.Insert();
        AddLine('XJU12', 10000, 'XDOC1');
        AddLine('XJU12', 20000, 'XDOC1');
        AddLine('XJU12', 30000, 'XDOC2');
        AddLine('XOTHER', 10000, 'XFOREIGN');
        Commit();
    end;

    local procedure AddLine(BatchName: Code[10]; LineNo: Integer; DocumentNo: Code[20])
    var
        Line: Record "Sustainability Jnl. Line";
    begin
        Line."Journal Template Name" := 'XJU12';
        Line."Journal Batch Name" := BatchName;
        Line."Line No." := LineNo;
        Line."Document No." := DocumentNo;
        Line.Insert();
    end;

    /// <summary>Deletes only the XJU12 fixture data.</summary>
    procedure Cleanup()
    var
        Line: Record "Sustainability Jnl. Line";
        Batch: Record "Sustainability Jnl. Batch";
        JournalTemplate: Record "Sustainability Jnl. Template";
        Account: Record "Sustainability Account";
    begin
        Line.SetRange("Journal Template Name", 'XJU12');
        Line.DeleteAll();
        Batch.SetRange("Journal Template Name", 'XJU12');
        Batch.DeleteAll();
        if JournalTemplate.Get('XJU12') then
            JournalTemplate.Delete();
        if Account.Get('XJU12') then
            Account.Delete();
        Commit();
    end;

    /// <summary>Builds the exact existing batch keys.</summary>
    procedure Request() RequestJson: JsonObject
    begin
        RequestJson.Add('templateName', 'XJU12');
        RequestJson.Add('batchName', 'XJU12');
    end;

    /// <summary>Returns the fixture SystemId in stable JSON format.</summary>
    procedure LineId(BatchName: Code[10]; LineNo: Integer): Text
    var
        Line: Record "Sustainability Jnl. Line";
    begin
        Line.Get('XJU12', BatchName, LineNo);
        exit(Format(Line.SystemId, 0, 4));
    end;

    /// <summary>Counts only lines in the chosen fixture batch.</summary>
    procedure LineCount(BatchName: Code[10]): Integer
    var
        Line: Record "Sustainability Jnl. Line";
    begin
        Line.SetRange("Journal Template Name", 'XJU12');
        Line.SetRange("Journal Batch Name", BatchName);
        exit(Line.Count());
    end;

    /// <summary>Counts posted entries to prove no posting.</summary>
    procedure LedgerCount(): Integer
    var
        Entry: Record "Sustainability Ledger Entry";
    begin
        exit(Entry.Count());
    end;

    /// <summary>Invokes the real public dispatcher, preserving requested language.</summary>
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
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Sustainability.Journal.Update", Enum::"Message Version ori"::"1.0", '', 'XJU12', 'application/json',
            RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseContent, ContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), 'Expected dispatcher JSON: ' + ResponseText);
    end;

    /// <summary>Asserts exact string properties and includes the response on failure.</summary>
    procedure AssertText(Response: JsonObject; PropertyName: Text; Expected: Text)
    var
        Token: JsonToken;
        Serialized: Text;
    begin
        Response.WriteTo(Serialized);
        Assert.IsTrue(Response.Get(PropertyName, Token), Serialized);
        Assert.AreEqual(Expected, Token.AsValue().AsText(), Serialized);
    end;

    /// <summary>Asserts exact integer response properties.</summary>
    procedure AssertCount(Response: JsonObject; PropertyName: Text; Expected: Integer)
    var
        Token: JsonToken;
        Serialized: Text;
    begin
        Response.WriteTo(Serialized);
        Assert.IsTrue(Response.Get(PropertyName, Token), Serialized);
        Assert.AreEqual(Expected, Token.AsValue().AsInteger(), Serialized);
    end;

    /// <summary>Activates a native table event failure on the second line to prove full rollback.</summary>
    procedure RefuseSecondDelete()
    begin
        FailDelete := true;
    end;

    /// <summary>Reports successful native delete trigger events.</summary>
    procedure DeleteEventCount(): Integer
    begin
        exit(DeleteEvents);
    end;

    /// <summary>Temporarily sets the executing test user's exact table restriction, preserving any existing row.</summary>
    procedure SetExplicitWriteRestriction()
    var
        Field: FieldRef;
    begin
        Policy.Open(10077889);
        Field := Policy.Field(1);
        Field.SetRange(UserSecurityId());
        Field := Policy.Field(2);
        Field.SetRange(Database::"Sustainability Jnl. Line");
        Field := Policy.Field(3);
        Field.SetRange(0);
        PolicyExisted := Policy.FindFirst();
        if PolicyExisted then begin
            Field := Policy.Field(10);
            SavedRestriction := Field.Value;
        end else begin
            Policy.Init();
            Field := Policy.Field(1);
            Field.Value := UserSecurityId();
            Field := Policy.Field(2);
            Field.Value := Database::"Sustainability Jnl. Line";
            Field := Policy.Field(3);
            Field.Value := 0;
        end;
        Field := Policy.Field(10);
        // Foundation's internal Restriction Type enum: 2 = Write. Fixture setup only; production uses its public policy.
        Field.Value := 2;
        if PolicyExisted then
            Policy.Modify()
        else
            Policy.Insert();
        Commit();
    end;

    /// <summary>Restores the exact table-policy row changed by the test.</summary>
    procedure RestoreExplicitWriteRestriction()
    var
        Field: FieldRef;
    begin
        if PolicyExisted then begin
            Field := Policy.Field(10);
            Field.Value := SavedRestriction;
            Policy.Modify();
        end else
            Policy.Delete();
        Policy.Close();
        Commit();
    end;

    /// <summary>Closes a field or table through Foundation's public policy events.</summary>
    procedure RestrictPolicy(FieldNo: Integer; TableRead: Boolean; TableWrite: Boolean)
    begin
        RestrictedField := FieldNo;
        RestrictTableRead := TableRead;
        RestrictTableWrite := TableWrite;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Message Argument ori", 'OnAfterIsFieldReadRestrictedForDataRecords', '', false, false)]
    local procedure OnFieldRead(TableNo: Integer; FieldNo: Integer; var IsRestricted: Boolean)
    begin
        if (TableNo = Database::"Sustainability Jnl. Line") and (RestrictedField <> 0) and (FieldNo = RestrictedField) then
            IsRestricted := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Message Argument ori", 'OnAfterIsTableReadRestrictedForDataRecords', '', false, false)]
    local procedure OnTableRead(TableNo: Integer; var IsRestricted: Boolean)
    begin
        if (TableNo = Database::"Sustainability Jnl. Line") and RestrictTableRead then
            IsRestricted := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Message Argument ori", 'OnAfterIsTableWriteRestrictedForDataRecords', '', false, false)]
    local procedure OnTableWrite(TableNo: Integer; Force: Boolean; var IsRestricted: Boolean)
    begin
        if (TableNo = Database::"Sustainability Jnl. Line") and RestrictTableWrite then
            IsRestricted := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sustainability Jnl. Line", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "Sustainability Jnl. Line"; RunTrigger: Boolean)
    begin
        if (Rec."Journal Template Name" <> 'XJU12') or not RunTrigger then
            exit;
        DeleteEvents += 1;
        if FailDelete and (Rec."Line No." = 20000) then
            Error('XJU12 native delete refusal');
    end;
}
