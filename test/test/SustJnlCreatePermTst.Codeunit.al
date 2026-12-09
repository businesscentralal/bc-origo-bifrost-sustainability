namespace Origo.Bifrost.Sustainability.Test;

using Origo.Bifrost;
using System.Security.User;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 7: the empty capability enforces Full even when API roles grant wildcard execution.</summary>
codeunit 98041 "Sust Jnl Create Perm Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        Fixture: Codeunit "Sust Jnl Create Fixture ori";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        PermissionsMock: Codeunit "Permissions Mock";
        ConfirmCount: Integer;
        ConfirmQuestion: Text;
        ActiveApprovalPromptEnuTxt: Label 'You can''t insert a record that has active approval request. Do you want to cancel the batch approval request first?', Locked = true;
        ActiveApprovalPromptIslTxt: Label 'Ekki er hægt að setja inn færslu sem er með virka samþykktarbeiðni. Á að hætta við beiðni um runusamþykkt fyrst?', Locked = true;

    /// <summary>Checks the feature role supplies the native approval read without other installed role extensions.</summary>
    [Test]
    procedure Scenario_ACP_FullGrantsApprovalRead()
    var
        UserSetup: Record "User Setup";
        CanReadUserSetup: Boolean;
    begin
        // Story #7, AC-P | Time: none | Risk: other apps masking a missing feature-role permission
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetExactPermissionSet('BIFROST SustFull ori');
        CanReadUserSetup := UserSetup.ReadPermission();
        LowerPermissions.SetOutsideO365Scope();
        Assert.IsTrue(CanReadUserSetup, 'The Sustainability Full role must supply the native approval User Setup read.');
    end;

    /// <summary>Checks Read-only refusal and visibility in English.</summary>
    [Test]
    procedure Scenario_ACP_ReadDenied_1033()
    begin
        // Story #7, AC-P | Time: fixed date | Risk: Foundation Read role
        VerifyPermission(false, 1033);
    end;

    /// <summary>Checks Read-only refusal and visibility in Icelandic.</summary>
    [Test]
    procedure Scenario_ACP_ReadDenied_1039()
    begin
        // Story #7, AC-P | Time: fixed date | Risk: Foundation Read role
        VerifyPermission(false, 1039);
    end;

    /// <summary>Checks the Full permission set can create journal lines in English.</summary>
    [Test]
    procedure Scenario_ACP_FullAllowed_1033()
    begin
        // Story #7, AC-P | Time: fixed date | Risk: Foundation Full role
        VerifyPermission(true, 1033);
    end;

    /// <summary>Checks the Full permission set can create journal lines in Icelandic.</summary>
    [Test]
    procedure Scenario_ACP_FullAllowed_1039()
    begin
        // Story #7, AC-P | Time: fixed date | Risk: Foundation Full role
        VerifyPermission(true, 1039);
    end;

    /// <summary>Checks the seed and an invalid-second-line rollback with no active target-batch approval in English.</summary>
    [Test]
    procedure Scenario_AC01_AC02_AC03_ApprovalRollback_1033()
    begin
        // Story #43, AC01/AC02/AC03 | Time: fixed date | Risk: a first-line refusal passing as rollback
        VerifyApprovalRollback(1033);
    end;

    /// <summary>Checks the seed and an invalid-second-line rollback with no active target-batch approval in Icelandic.</summary>
    [Test]
    procedure Scenario_AC01_AC02_AC03_ApprovalRollback_1039()
    begin
        // Story #43, AC01/AC02/AC03 | Time: fixed date | Risk: a first-line refusal passing as rollback
        VerifyApprovalRollback(1039);
    end;

    /// <summary>Checks the native active-batch approval refusal keeps the line set and the approval in English.</summary>
    [Test]
    [HandlerFunctions('DeclineBatchApprovalCancel')]
    procedure Scenario_AC04_AC05_AC06_ActiveBatchRefusal_1033()
    begin
        // Story #43, AC04/AC05/AC06 | Time: fixed date | Risk: unhandled native confirm or cancelled approval
        VerifyActiveBatchRefusal(1033);
    end;

    /// <summary>Checks the native active-batch approval refusal keeps the line set and the approval in Icelandic.</summary>
    [Test]
    [HandlerFunctions('DeclineBatchApprovalCancel')]
    procedure Scenario_AC04_AC05_AC06_ActiveBatchRefusal_1039()
    begin
        // Story #43, AC04/AC05/AC06 | Time: fixed date | Risk: unhandled native confirm or cancelled approval
        VerifyActiveBatchRefusal(1039);
    end;

    local procedure VerifyPermission(FullAccess: Boolean; LanguageId: Integer)
    var
        Handler: Interface "Msg Interface ori";
        Response: JsonObject;
        RequestJson: JsonObject;
        Visible: Boolean;
        ApprovalEntryNo: Integer;
    begin
        // [GIVEN] Fixture setup outside mocked permissions, then exactly the intended role.
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        Fixture.Initialize();
        ApprovalEntryNo := Fixture.CreateUnrelatedOpenApproval();
        RequestJson := Fixture.Request();
        if FullAccess then begin
            LowerPermissions.SetExactPermissionSet('BIFROST Full ori');
            LowerPermissions.AddPermissionSet('BIFROST SustFull ori');
        end else begin
            LowerPermissions.SetExactPermissionSet('BIFROST Read ori');
            LowerPermissions.AddPermissionSet('BIFROST SustRead ori');
        end;
        // Test-only object execution grants no business data or capability permissions.
        LowerPermissions.AddPermissionSet('Sust Jnl Exec ori');
        LowerPermissions.AddPermissionSet('BIFROST API ori');
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Create";
        // [WHEN] Discovery and the real public dispatcher run under the restricted role.
        Visible := Handler.IsEnabled();
        Response := Fixture.Invoke(RequestJson, LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        Fixture.DeleteOpenApproval(ApprovalEntryNo);
        // [THEN] Read cannot discover or execute the write, while Full can do both.
        Assert.AreEqual(FullAccess, Visible, 'Discovery must reflect the capability permission.');
        if FullAccess then begin
            Fixture.AssertText(Response, 'status', 'Success');
            Fixture.AssertLineCount(1);
        end else begin
            Fixture.AssertText(Response, 'status', 'Error');
            Fixture.AssertText(Response, 'code', 'PermissionDenied');
            Fixture.AssertNoLines();
        end;
    end;

    local procedure VerifyApprovalRollback(LanguageId: Integer)
    var
        RequestJson: JsonObject;
        InvalidLine: JsonObject;
        SeedResponse: JsonObject;
        Response: JsonObject;
        Lines: JsonArray;
        BeforeLines: Text;
        AfterLines: Text;
        SeedCount: Integer;
        ApprovalEntryNo: Integer;
    begin
        // [GIVEN] Only an unrelated open approval; the target batch has no active approval.
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        Fixture.Initialize();
        ApprovalEntryNo := Fixture.CreateUnrelatedOpenApproval();
        SetFullRole();
        SeedResponse := Fixture.Invoke(Fixture.Request(), LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        SeedCount := Fixture.BatchLineCount('XJ7-001');
        BeforeLines := Fixture.BatchLineSnapshot();

        // [WHEN] A distinguishable valid line is followed by a line failing native country/region validation.
        RequestJson := Fixture.Request();
        Lines.Add(Fixture.Line('XJ7-002'));
        InvalidLine := Fixture.Line('XJ7-003');
        InvalidLine.Add('countryRegionCode', 'XINVALID');
        Lines.Add(InvalidLine);
        RequestJson.Replace('lines', Lines);
        SetFullRole();
        Response := Fixture.Invoke(RequestJson, LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        AfterLines := Fixture.BatchLineSnapshot();
        Fixture.DeleteOpenApproval(ApprovalEntryNo);
        Fixture.DeleteBatchLines();

        // [THEN] The seed succeeded; the refusal comes from the second line and the batch line set is unchanged.
        Fixture.AssertText(SeedResponse, 'status', 'Success');
        Assert.AreEqual(1, SeedCount, 'The seed must create exactly one identifiable line in the target batch.');
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'BusinessCentralError');
        Fixture.AssertText(Response, 'parameter', 'lines');
        Fixture.AssertContains(Response, 'error', 'XINVALID');
        Fixture.AssertNotContains(Response, 'Unhandled UI');
        Assert.AreEqual(BeforeLines, AfterLines, 'The refused request must leave the exact target batch line set unchanged.');
    end;

    local procedure VerifyActiveBatchRefusal(LanguageId: Integer)
    var
        SeedResponse: JsonObject;
        Response: JsonObject;
        BeforeLines: Text;
        AfterLines: Text;
        SeedCount: Integer;
        ApprovalEntryNo: Integer;
        BatchApprovalEntryNo: Integer;
        ApprovalStillOpen: Boolean;
        UserSetupExisted: Boolean;
        WasApprovalAdministrator: Boolean;
    begin
        // [GIVEN] A seed created with only an unrelated approval, then an active target-batch approval the caller may cancel.
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        Fixture.Initialize();
        ApprovalEntryNo := Fixture.CreateUnrelatedOpenApproval();
        SetFullRole();
        SeedResponse := Fixture.Invoke(Fixture.Request(), LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        SeedCount := Fixture.BatchLineCount('XJ7-001');
        BeforeLines := Fixture.BatchLineSnapshot();
        BatchApprovalEntryNo := Fixture.CreateBatchOpenApproval();
        Fixture.EnableApprovalAdministrator(UserSetupExisted, WasApprovalAdministrator);
        ConfirmCount := 0;
        ConfirmQuestion := '';

        // [WHEN] An otherwise valid create runs while the batch approval is active and cancellation is declined.
        SetFullRole();
        Response := Fixture.Invoke(Fixture.Request('XJ7-002'), LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        AfterLines := Fixture.BatchLineSnapshot();
        ApprovalStillOpen := Fixture.IsOpenBatchApproval(BatchApprovalEntryNo);
        Fixture.RestoreApprovalAdministrator(UserSetupExisted, WasApprovalAdministrator);
        Fixture.DeleteOpenApproval(ApprovalEntryNo);
        Fixture.DeleteOpenApproval(BatchApprovalEntryNo);
        Fixture.DeleteBatchLines();

        // [THEN] The native approval check refuses once, the line set is unchanged and the approval stays open.
        Fixture.AssertText(SeedResponse, 'status', 'Success');
        Assert.AreEqual(1, SeedCount, 'The seed must create exactly one identifiable line in the target batch.');
        Assert.AreEqual(1, ConfirmCount, 'The native active-batch approval prompt must be asked exactly once.');
        Assert.IsTrue(ConfirmQuestion in [ActiveApprovalPromptEnuTxt, ActiveApprovalPromptIslTxt], 'Unexpected prompt: ' + ConfirmQuestion);
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'BusinessCentralError');
        Fixture.AssertText(Response, 'parameter', 'lines');
        Fixture.AssertNotContains(Response, 'Unhandled UI');
        Assert.AreEqual(BeforeLines, AfterLines, 'The refused request must leave the exact target batch line set unchanged.');
        Assert.IsTrue(ApprovalStillOpen, 'The declined cancellation must leave the target batch approval open.');
    end;

    local procedure SetFullRole()
    begin
        LowerPermissions.SetExactPermissionSet('BIFROST Full ori');
        LowerPermissions.AddPermissionSet('BIFROST SustFull ori');
        LowerPermissions.AddPermissionSet('Sust Jnl Exec ori');
        LowerPermissions.AddPermissionSet('BIFROST API ori');
    end;

    /// <summary>Declines only the native active-batch approval cancellation prompt and records it.</summary>
    [ConfirmHandler]
    procedure DeclineBatchApprovalCancel(Question: Text[1024]; var Reply: Boolean)
    begin
        ConfirmCount += 1;
        ConfirmQuestion := Question;
        Reply := false;
    end;
}
