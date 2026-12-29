namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Foundation.NoSeries;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.Automation;
using System.Security.User;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;
using System.Utilities;

/// <summary>Self-contained journal fixtures and public-dispatcher calls for issues 7 and 63.</summary>
codeunit 98042 "Sust Jnl Create Fixture ori"
{
    var
        TempSavedCategory: Record "Sustain. Account Category" temporary;
        TempSavedSubcategory: Record "Sustain. Account Subcategory" temporary;
        TempSavedAccount: Record "Sustainability Account" temporary;
        TempSavedNoSeriesLine: Record "No. Series Line" temporary;
        TempSavedBatch: Record "Sustainability Jnl. Batch" temporary;
        TempSavedJournalLine: Record "Sustainability Jnl. Line" temporary;
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        OwnedApprovalEntryNos: List of [Integer];
        SetupBaseline: Text;
        GuardedSeedResponse: JsonObject;
        GuardedCreateResponse: JsonObject;
        GuardedBeforeLines: Text;
        GuardedAfterLines: Text;
        GuardedSeedCount: Integer;
        GuardedLanguageId: Integer;
        GuardedBatchApprovalEntryNo: Integer;
        GuardedActiveBatch: Boolean;
        GuardedForceFailureAfterGrant: Boolean;
        GuardedPermissionScenario: Boolean;
        GuardedFullAccess: Boolean;
        GuardedStagedInput: Boolean;
        GuardedForcePermissionFailure: Boolean;
        GuardedApprovalStillOpen: Boolean;
        GrantActive: Boolean;
        UserSetupExisted: Boolean;
        WasApprovalAdministrator: Boolean;
        SetupSnapshotTaken: Boolean;
        TemplateExisted: Boolean;
        SetupExisted: Boolean;
        CategoryExisted: Boolean;
        SubcategoryExisted: Boolean;
        AccountExisted: Boolean;
        NoSeriesExisted: Boolean;
        FingerprintPartTok: Label '%1=%2;', Locked = true;
        TwoValuesTok: Label '%1/%2', Locked = true;
        ThreeValuesTok: Label '%1/%2/%3', Locked = true;
        FourValuesTok: Label '%1/%2/%3/%4', Locked = true;
        FiveValuesTok: Label '%1/%2/%3/%4/%5', Locked = true;
        SixValuesTok: Label '%1/%2/%3/%4/%5/%6', Locked = true;
        SnapshotLineTok: Label '%1|%2|%3|%4|%5|%6|%7|%8;', Locked = true;
        ForcedFailureErr: Label 'Forced failure after the Approval Administrator grant.', Locked = true;
        ForcedPermissionFailureErr: Label 'Forced failure after the Full permission checks.', Locked = true;

    /// <summary>Runs the selected test scenario so the caller can capture any error, clean up and re-raise it.</summary>
    trigger OnRun()
    var
        RequestJson: JsonObject;
        InvalidLine: JsonObject;
        Lines: JsonArray;
    begin
        if GuardedPermissionScenario then begin
            RunPermissionScenario();
            exit;
        end;
        // [GIVEN] A seed created with only an unrelated approval; the target batch has no active approval yet.
        LowerPermissions.SetOutsideO365Scope();
        CreateUnrelatedOpenApproval();
        SetFullRole();
        GuardedSeedResponse := Invoke(Request(), GuardedLanguageId);
        LowerPermissions.SetOutsideO365Scope();
        GuardedSeedCount := BatchLineCount('XJ7-001');
        GuardedBeforeLines := BatchLineSnapshot();
        if GuardedActiveBatch then begin
            // An active target-batch approval the caller may cancel as approval administrator.
            GuardedBatchApprovalEntryNo := CreateBatchOpenApproval();
            EnableApprovalAdministrator();
            if GuardedForceFailureAfterGrant then
                Error(ForcedFailureErr);
            RequestJson := Request('XJ7-002');
        end else begin
            // A distinguishable valid line followed by a line failing native country/region validation.
            RequestJson := Request();
            Lines.Add(Line('XJ7-002'));
            InvalidLine := Line('XJ7-003');
            InvalidLine.Add('countryRegionCode', 'XINVALID');
            Lines.Add(InvalidLine);
            RequestJson.Replace('lines', Lines);
        end;
        // [WHEN] The create runs through the public dispatcher under the Full role.
        SetFullRole();
        GuardedCreateResponse := Invoke(RequestJson, GuardedLanguageId);
        LowerPermissions.SetOutsideO365Scope();
        GuardedAfterLines := BatchLineSnapshot();
        if GuardedActiveBatch then
            GuardedApprovalStillOpen := IsOpenBatchApproval(GuardedBatchApprovalEntryNo);
    end;

    /// <summary>Selects the scenario OnRun executes: the invalid-second-line rollback or the active-batch refusal.</summary>
    procedure SetScenario(ActiveBatch: Boolean; LanguageId: Integer; ForceFailureAfterGrant: Boolean)
    begin
        GuardedPermissionScenario := false;
        GuardedActiveBatch := ActiveBatch;
        GuardedLanguageId := LanguageId;
        GuardedForceFailureAfterGrant := ForceFailureAfterGrant;
        GuardedApprovalStillOpen := false;
        GuardedSeedCount := 0;
        GuardedBeforeLines := '';
        GuardedAfterLines := '';
        Clear(GuardedSeedResponse);
        Clear(GuardedCreateResponse);
    end;

    /// <summary>Selects the Full or Read scenario and optionally raises an error after its permission checks.</summary>
    procedure SetPermissionScenario(FullAccess: Boolean; LanguageId: Integer; ForceFailure: Boolean)
    begin
        GuardedStagedInput := false;
        GuardedPermissionScenario := true;
        GuardedFullAccess := FullAccess;
        GuardedLanguageId := LanguageId;
        GuardedForcePermissionFailure := ForceFailure;
    end;

    /// <summary>Selects the Full or Read scenario with the line in a staged file instead of the lines array.</summary>
    procedure SetStagedPermissionScenario(FullAccess: Boolean; LanguageId: Integer)
    begin
        SetPermissionScenario(FullAccess, LanguageId, false);
        GuardedStagedInput := true;
    end;

    local procedure RunPermissionScenario()
    var
        BlobStaging: Codeunit "Blob Staging ori";
        TempBlob: Codeunit "Temp Blob";
        RequestJson: JsonObject;
        StagingId: Guid;
        Handler: Interface "Msg Interface ori";
        Response: JsonObject;
        Visible: Boolean;
    begin
        CreateUnrelatedOpenApproval();
        RequestJson := Request();
        if GuardedStagedInput then begin
            StagingId := StageManualRecord();
            RequestJson := StagedRequest(StagingId);
        end;
        if GuardedFullAccess then
            SetFullRole()
        else begin
            LowerPermissions.SetExactPermissionSet('BIFROST Read ori');
            LowerPermissions.AddPermissionSet('BIFROST SustRead ori');
            LowerPermissions.AddPermissionSet('Sust Jnl Exec ori');
            LowerPermissions.AddPermissionSet('BIFROST API ori');
        end;
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        Visible := Handler.IsEnabled();
        Response := Invoke(RequestJson, GuardedLanguageId);
        LowerPermissions.SetOutsideO365Scope();
        if GuardedStagedInput then
            // The refused file is taken here, so the fixture leaves none behind.
            Assert.AreEqual(not GuardedFullAccess, BlobStaging.Take(StagingId, TempBlob), 'Only a refused call keeps the staged file.');
        Assert.AreEqual(GuardedFullAccess, Visible, 'Discovery must reflect the capability permission.');
        if GuardedFullAccess then begin
            AssertText(Response, 'status', 'Success');
            AssertLineCount(1);
        end else begin
            AssertText(Response, 'status', 'Error');
            AssertText(Response, 'code', 'PermissionDenied');
            AssertNoLines();
        end;
        if GuardedForcePermissionFailure then
            Error(ForcedPermissionFailureErr);
    end;

    /// <summary>Restores the caller's User Setup, removes the fixture-owned approvals and lines and returns the XJ7 setup rows to their state before Initialize; safe after any failure.</summary>
    procedure CleanupOwnedRows()
    var
        EntryNo: Integer;
    begin
        LowerPermissions.SetOutsideO365Scope();
        RestoreApprovalAdministrator();
        foreach EntryNo in OwnedApprovalEntryNos do
            DeleteOpenApproval(EntryNo);
        RestoreSetupRows();
    end;

    local procedure SetupFingerprint() Fingerprint: Text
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
        Fingerprint += StrSubstNo(FingerprintPartTok, 'template', JournalTemplate.Get('XJ7'));
        Fingerprint += StrSubstNo(FingerprintPartTok, 'setup', Setup.Get());
        if Category.Get('XJ7') then
            Fingerprint += StrSubstNo(FingerprintPartTok, 'category', StrSubstNo(FiveValuesTok, Category."Emission Scope".AsInteger(), Category."Calculation Foundation".AsInteger(), Category.CO2, Category.CH4, Category.N2O))
        else
            Fingerprint += StrSubstNo(FingerprintPartTok, 'category', false);
        if Subcategory.Get('XJ7', 'XJ7') then
            Fingerprint += StrSubstNo(FingerprintPartTok, 'subcategory', StrSubstNo(ThreeValuesTok, Subcategory."Emission Factor CO2", Subcategory."Emission Factor CH4", Subcategory."Emission Factor N2O"))
        else
            Fingerprint += StrSubstNo(FingerprintPartTok, 'subcategory', false);
        if Account.Get('XJ7') then
            Fingerprint += StrSubstNo(FingerprintPartTok, 'account', StrSubstNo(SixValuesTok, Account.Name, Account.Category, Account.Subcategory, Account.Blocked, Account."Direct Posting", Account."Account Type".AsInteger()))
        else
            Fingerprint += StrSubstNo(FingerprintPartTok, 'account', false);
        Fingerprint += StrSubstNo(FingerprintPartTok, 'noSeries', NoSeries.Get('XJ7'));
        NoSeriesLine.SetRange("Series Code", 'XJ7');
        if NoSeriesLine.FindSet() then
            repeat
                Fingerprint += StrSubstNo(FingerprintPartTok, 'noSeriesLine', StrSubstNo(FourValuesTok, NoSeriesLine."Line No.", NoSeriesLine."Starting No.", NoSeriesLine."Ending No.", NoSeriesLine.SystemId));
            until NoSeriesLine.Next() = 0;
        Batch.SetRange("Journal Template Name", 'XJ7');
        Batch.SetLoadFields(Name, "No Series", SystemId);
        if Batch.FindSet() then
            repeat
                Fingerprint += StrSubstNo(FingerprintPartTok, Format(Batch.RecordId(), 0, 9), StrSubstNo(TwoValuesTok, Batch."No Series", Batch.SystemId));
            until Batch.Next() = 0;
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.SetLoadFields("Document No.", SystemId);
        if JournalLine.FindSet() then
            repeat
                Fingerprint += StrSubstNo(FingerprintPartTok, Format(JournalLine.RecordId(), 0, 9), StrSubstNo(TwoValuesTok, JournalLine."Document No.", JournalLine.SystemId));
            until JournalLine.Next() = 0;
    end;

    local procedure SnapshotSetupRows()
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
        // Taken once per cleanup cycle, so rows created by an earlier Initialize of the same cycle are never mistaken for pre-existing ones.
        if SetupSnapshotTaken then
            exit;
        SetupBaseline := SetupFingerprint();
        TempSavedCategory.DeleteAll();
        TempSavedSubcategory.DeleteAll();
        TempSavedAccount.DeleteAll();
        TempSavedNoSeriesLine.DeleteAll();
        TempSavedBatch.DeleteAll();
        TempSavedJournalLine.DeleteAll();
        TemplateExisted := JournalTemplate.Get('XJ7');
        SetupExisted := Setup.Get();
        NoSeriesExisted := NoSeries.Get('XJ7');
        CategoryExisted := Category.Get('XJ7');
        if CategoryExisted then begin
            TempSavedCategory := Category;
            TempSavedCategory.Insert();
        end;
        SubcategoryExisted := Subcategory.Get('XJ7', 'XJ7');
        if SubcategoryExisted then begin
            TempSavedSubcategory := Subcategory;
            TempSavedSubcategory.Insert();
        end;
        AccountExisted := Account.Get('XJ7');
        if AccountExisted then begin
            TempSavedAccount := Account;
            TempSavedAccount.Insert();
        end;
        NoSeriesLine.SetRange("Series Code", 'XJ7');
        if NoSeriesLine.FindSet() then
            repeat
                TempSavedNoSeriesLine := NoSeriesLine;
                TempSavedNoSeriesLine.Insert();
            until NoSeriesLine.Next() = 0;
        Batch.SetRange("Journal Template Name", 'XJ7');
        if Batch.FindSet() then
            repeat
                TempSavedBatch := Batch;
                TempSavedBatch.Insert();
            until Batch.Next() = 0;
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        if JournalLine.FindSet() then
            repeat
                TempSavedJournalLine := JournalLine;
                TempSavedJournalLine.Insert();
            until JournalLine.Next() = 0;
        SetupSnapshotTaken := true;
    end;

    local procedure RestoreSetupRows()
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
        // Removes the rows Initialize created and puts back the pre-existing rows it deleted or changed, without triggers.
        // Re-inserted rows keep their saved SystemId (ruling 7574777931), so the tenant keeps the same rows and not copies of them.
        if not SetupSnapshotTaken then
            exit;
        SetupSnapshotTaken := false;
        JournalLine.SetRange("Journal Template Name", 'XJ7');
        JournalLine.DeleteAll();
        if TempSavedJournalLine.FindSet() then
            repeat
                JournalLine := TempSavedJournalLine;
                JournalLine.Insert(false, true);
            until TempSavedJournalLine.Next() = 0;
        Batch.SetRange("Journal Template Name", 'XJ7');
        Batch.DeleteAll();
        if TempSavedBatch.FindSet() then
            repeat
                Batch := TempSavedBatch;
                Batch.Insert(false, true);
            until TempSavedBatch.Next() = 0;
        if not TemplateExisted then
            if JournalTemplate.Get('XJ7') then
                JournalTemplate.Delete();
        if AccountExisted then begin
            // Initialize changes only these fields of a pre-existing account.
            TempSavedAccount.FindFirst();
            Account.Get('XJ7');
            Account.Name := TempSavedAccount.Name;
            Account.Category := TempSavedAccount.Category;
            Account.Subcategory := TempSavedAccount.Subcategory;
            Account.Blocked := TempSavedAccount.Blocked;
            Account."Direct Posting" := TempSavedAccount."Direct Posting";
            Account."Account Type" := TempSavedAccount."Account Type";
            Account.Modify();
        end else
            if Account.Get('XJ7') then
                Account.Delete();
        if SubcategoryExisted then begin
            TempSavedSubcategory.FindFirst();
            Subcategory.Get('XJ7', 'XJ7');
            Subcategory."Emission Factor CO2" := TempSavedSubcategory."Emission Factor CO2";
            Subcategory."Emission Factor CH4" := TempSavedSubcategory."Emission Factor CH4";
            Subcategory."Emission Factor N2O" := TempSavedSubcategory."Emission Factor N2O";
            Subcategory.Modify();
        end else
            if Subcategory.Get('XJ7', 'XJ7') then
                Subcategory.Delete();
        if CategoryExisted then begin
            TempSavedCategory.FindFirst();
            Category.Get('XJ7');
            Category."Emission Scope" := TempSavedCategory."Emission Scope";
            Category."Calculation Foundation" := TempSavedCategory."Calculation Foundation";
            Category.CO2 := TempSavedCategory.CO2;
            Category.CH4 := TempSavedCategory.CH4;
            Category.N2O := TempSavedCategory.N2O;
            Category.Modify();
        end else
            if Category.Get('XJ7') then
                Category.Delete();
        NoSeriesLine.SetRange("Series Code", 'XJ7');
        NoSeriesLine.DeleteAll();
        if TempSavedNoSeriesLine.FindSet() then
            repeat
                NoSeriesLine := TempSavedNoSeriesLine;
                NoSeriesLine.Insert(false, true);
            until TempSavedNoSeriesLine.Next() = 0;
        if not NoSeriesExisted then
            if NoSeries.Get('XJ7') then
                NoSeries.Delete();
        if not SetupExisted then
            if Setup.Get() then
                Setup.Delete();
        Commit();
    end;

    /// <summary>Asserts cleanup removed this run's approvals and restored the pre-Initialize setup and journal rows.</summary>
    procedure AssertNoOwnedRows()
    var
        ApprovalEntry: Record "Approval Entry";
        EntryNo: Integer;
    begin
        foreach EntryNo in OwnedApprovalEntryNos do
            Assert.IsFalse(ApprovalEntry.Get(EntryNo), 'No fixture-owned approval entry may remain after cleanup.');
        Assert.AreEqual(SetupBaseline, SetupFingerprint(), 'Cleanup must restore the pre-Initialize XJ7 setup and journal rows.');
    end;

    /// <summary>Returns the seed response of the last guarded scenario.</summary>
    procedure SeedResponse(): JsonObject
    begin
        exit(GuardedSeedResponse);
    end;

    /// <summary>Returns the create response of the last guarded scenario.</summary>
    procedure CreateResponse(): JsonObject
    begin
        exit(GuardedCreateResponse);
    end;

    /// <summary>Returns the number of identifiable seed lines after the seed of the last guarded scenario.</summary>
    procedure SeedLineCount(): Integer
    begin
        exit(GuardedSeedCount);
    end;

    /// <summary>Returns the batch line snapshot taken before the create of the last guarded scenario.</summary>
    procedure LinesBefore(): Text
    begin
        exit(GuardedBeforeLines);
    end;

    /// <summary>Returns the batch line snapshot taken after the create of the last guarded scenario.</summary>
    procedure LinesAfter(): Text
    begin
        exit(GuardedAfterLines);
    end;

    /// <summary>Returns whether the target batch approval was still open after the create of the last guarded scenario.</summary>
    procedure BatchApprovalStillOpen(): Boolean
    begin
        exit(GuardedApprovalStillOpen);
    end;

    local procedure SetFullRole()
    begin
        LowerPermissions.SetExactPermissionSet('BIFROST Full ori');
        LowerPermissions.AddPermissionSet('BIFROST SustFull ori');
        LowerPermissions.AddPermissionSet('Sust Jnl Exec ori');
        LowerPermissions.AddPermissionSet('BIFROST API ori');
    end;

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
        SnapshotSetupRows();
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
        Clear(OwnedApprovalEntryNos);
        GrantActive := false;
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
        OwnedApprovalEntryNos.Add(EntryNo);
        Commit();
    end;

    /// <summary>Removes only the approval entry created by this test, outside restricted permissions.</summary>
    procedure DeleteOpenApproval(EntryNo: Integer)
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalEntry.Get(EntryNo) then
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
        OwnedApprovalEntryNos.Add(EntryNo);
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

    /// <summary>Stages a bare array of records and returns the id of the file.</summary>
    procedure StageRecords(Records: JsonArray): Guid
    var
        BlobStaging: Codeunit "Blob Staging ori";
        TempBlob: Codeunit "Temp Blob";
        ContentOut: OutStream;
        ContentIn: InStream;
    begin
        TempBlob.CreateOutStream(ContentOut, TextEncoding::UTF8);
        Records.WriteTo(ContentOut);
        TempBlob.CreateInStream(ContentIn, TextEncoding::UTF8);
        exit(BlobStaging.Create(ContentIn, 'xj7-lines.json', 'application/json', 'Sustainability test'));
    end;

    /// <summary>Builds a valid request that names a staged file.</summary>
    procedure StagedRequest(StagingId: Guid) RequestJson: JsonObject
    begin
        RequestJson.Add('templateName', 'XJ7');
        RequestJson.Add('batchName', 'XJ7');
        RequestJson.Add('stagingId', Format(StagingId, 0, 4));
    end;

    local procedure StageManualRecord(): Guid
    var
        FieldsJson: JsonObject;
        RecordJson: JsonObject;
        Records: JsonArray;
    begin
        FieldsJson.Add('PostingDate', '2026-01-15');
        FieldsJson.Add('AccountNo_', 'XJ7');
        FieldsJson.Add('EmissionCO2', 10);
        RecordJson.Add('fields', FieldsJson);
        Records.Add(RecordJson);
        exit(StageRecords(Records));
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

    /// <summary>Makes the caller an approval administrator so the native active-batch check applies; remembers the prior state.</summary>
    procedure EnableApprovalAdministrator()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetupExisted := UserSetup.Get(UserId());
        WasApprovalAdministrator := UserSetupExisted and UserSetup."Approval Administrator";
        if not UserSetupExisted then begin
            UserSetup.Init();
            UserSetup."User ID" := CopyStr(UserId(), 1, MaxStrLen(UserSetup."User ID"));
            UserSetup.Insert();
        end;
        UserSetup."Approval Administrator" := true;
        UserSetup.Modify();
        GrantActive := true;
        Commit();
    end;

    /// <summary>Restores the caller's User Setup exactly as found before EnableApprovalAdministrator; no-op without an active grant.</summary>
    procedure RestoreApprovalAdministrator()
    var
        UserSetup: Record "User Setup";
    begin
        if not GrantActive then
            exit;
        GrantActive := false;
        if UserSetup.Get(UserId()) then
            if UserSetupExisted then begin
                UserSetup."Approval Administrator" := WasApprovalAdministrator;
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
