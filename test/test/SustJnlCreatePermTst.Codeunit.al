namespace Origo.Bifrost.Sustainability.Test;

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

    /// <summary>Checks a staged file is refused for a Read-only caller and kept, in English.</summary>
    [Test]
    procedure Scenario_ACP_StagedReadDenied_1033()
    begin
        // Story #63, AC6 | Time: fixed date | Risk: Foundation roles
        Fixture.SetStagedPermissionScenario(false, 1033);
        RunScenario();
    end;

    /// <summary>Checks a staged file is refused for a Read-only caller and kept, in Icelandic.</summary>
    [Test]
    procedure Scenario_ACP_StagedReadDenied_1039()
    begin
        // Story #63, AC6 | Time: fixed date | Risk: Foundation roles
        Fixture.SetStagedPermissionScenario(false, 1039);
        RunScenario();
    end;

    /// <summary>Checks the Full permission set can create lines from a staged file, in English.</summary>
    [Test]
    procedure Scenario_ACP_StagedFullAllowed_1033()
    begin
        // Story #63, AC6 | Time: fixed date | Risk: Foundation roles
        Fixture.SetStagedPermissionScenario(true, 1033);
        RunScenario();
    end;

    /// <summary>Checks the Full permission set can create lines from a staged file, in Icelandic.</summary>
    [Test]
    procedure Scenario_ACP_StagedFullAllowed_1039()
    begin
        // Story #63, AC6 | Time: fixed date | Risk: Foundation roles
        Fixture.SetStagedPermissionScenario(true, 1039);
        RunScenario();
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

    /// <summary>Checks a failure after the Approval Administrator grant still restores User Setup and removes every fixture-owned row.</summary>
    [Test]
    procedure Scenario_AC04_CleanupOnFailureAfterGrant()
    var
        UserSetup: Record "User Setup";
        ErrorText: Text;
        UserSetupExistedBefore: Boolean;
        WasApprovalAdministratorBefore: Boolean;
        Succeeded: Boolean;
    begin
        // Story #43, Change step 4 (ruling 7570588685) | Time: fixed date | Risk: a committed grant or fixture rows left behind on error
        // [GIVEN] The caller's User Setup state before the scenario.
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        UserSetupExistedBefore := UserSetup.Get(UserId());
        WasApprovalAdministratorBefore := UserSetupExistedBefore and UserSetup."Approval Administrator";
        Fixture.SetScenario(true, 1033, true);

        // [WHEN] The active-batch scenario fails right after the committed grant, and the guarded cleanup runs.
        Succeeded := RunAndCleanup(ErrorText);

        // [THEN] The original error surfaced, User Setup is as found, no fixture-owned approval or line remains and the XJ7 setup rows are as found.
        Assert.IsFalse(Succeeded, 'The forced failure must fail the scenario.');
        Assert.AreEqual('Forced failure after the Approval Administrator grant.', ErrorText, 'The captured error must be the original failure.');
        Assert.AreEqual(1, Fixture.SeedLineCount(), 'The failure must happen after the committed seed.');
        Assert.AreEqual(UserSetupExistedBefore, UserSetup.Get(UserId()), 'Cleanup must restore whether the caller has a User Setup row.');
        if UserSetupExistedBefore then
            Assert.AreEqual(WasApprovalAdministratorBefore, UserSetup."Approval Administrator", 'Cleanup must restore the Approval Administrator flag.');
    end;

    /// <summary>Checks fixture cleanup still runs when the Full permission scenario fails after its committed approval.</summary>
    [Test]
    procedure Scenario_ACP_CleanupOnFailure()
    var
        ErrorText: Text;
        Succeeded: Boolean;
    begin
        Fixture.SetPermissionScenario(true, 1033, true);
        Succeeded := RunAndCleanup(ErrorText);

        Assert.IsFalse(Succeeded, 'The forced failure must fail the permission scenario.');
        Assert.AreEqual('Forced failure after the Full permission checks.', ErrorText, 'The captured error must be the original failure.');
    end;

    local procedure VerifyPermission(FullAccess: Boolean; LanguageId: Integer)
    begin
        Fixture.SetPermissionScenario(FullAccess, LanguageId, false);
        RunScenario();
    end;

    local procedure VerifyApprovalRollback(LanguageId: Integer)
    var
        Response: JsonObject;
    begin
        // [GIVEN] Only an unrelated open approval; the target batch has no active approval.
        // [WHEN] A distinguishable valid line is followed by a line failing native country/region validation.
        RunGuardedScenario(false, LanguageId);

        // [THEN] The seed succeeded; the refusal comes from the second line and the batch line set is unchanged.
        Fixture.AssertText(Fixture.SeedResponse(), 'status', 'Success');
        Assert.AreEqual(1, Fixture.SeedLineCount(), 'The seed must create exactly one identifiable line in the target batch.');
        Response := Fixture.CreateResponse();
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'BusinessCentralError');
        Fixture.AssertText(Response, 'parameter', 'lines');
        Fixture.AssertContains(Response, 'error', 'XINVALID');
        Fixture.AssertNotContains(Response, 'Unhandled UI');
        Assert.AreEqual(Fixture.LinesBefore(), Fixture.LinesAfter(), 'The refused request must leave the exact target batch line set unchanged.');
    end;

    local procedure VerifyActiveBatchRefusal(LanguageId: Integer)
    var
        Response: JsonObject;
    begin
        // [GIVEN] A seed created with only an unrelated approval, then an active target-batch approval the caller may cancel.
        // [WHEN] An otherwise valid create runs while the batch approval is active and cancellation is declined.
        ConfirmCount := 0;
        ConfirmQuestion := '';
        RunGuardedScenario(true, LanguageId);

        // [THEN] The native approval check refuses once, the line set is unchanged and the approval stays open.
        Fixture.AssertText(Fixture.SeedResponse(), 'status', 'Success');
        Assert.AreEqual(1, Fixture.SeedLineCount(), 'The seed must create exactly one identifiable line in the target batch.');
        Assert.AreEqual(1, ConfirmCount, 'The native active-batch approval prompt must be asked exactly once.');
        Assert.IsTrue(ConfirmQuestion in [ActiveApprovalPromptEnuTxt, ActiveApprovalPromptIslTxt], 'Unexpected prompt: ' + ConfirmQuestion);
        Response := Fixture.CreateResponse();
        Fixture.AssertText(Response, 'status', 'Error');
        Fixture.AssertText(Response, 'code', 'BusinessCentralError');
        Fixture.AssertText(Response, 'parameter', 'lines');
        Fixture.AssertNotContains(Response, 'Unhandled UI');
        Assert.AreEqual(Fixture.LinesBefore(), Fixture.LinesAfter(), 'The refused request must leave the exact target batch line set unchanged.');
        Assert.IsTrue(Fixture.BatchApprovalStillOpen(), 'The declined cancellation must leave the target batch approval open.');
    end;

    local procedure RunGuardedScenario(ActiveBatch: Boolean; LanguageId: Integer)
    begin
        Fixture.SetScenario(ActiveBatch, LanguageId, false);
        RunScenario();
    end;

    local procedure RunScenario()
    var
        ErrorText: Text;
    begin
        if not RunAndCleanup(ErrorText) then
            Error(ErrorText);
    end;

    local procedure RunAndCleanup(var ErrorText: Text) Succeeded: Boolean
    begin
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        Fixture.Initialize();
        Succeeded := Fixture.Run();
        if not Succeeded then
            ErrorText := GetLastErrorText();
        Fixture.CleanupOwnedRows();
        Fixture.AssertNoOwnedRows();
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
