namespace Origo.Bifrost.Sustainability.Test;

using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 12 Full-only access through the real public dispatcher under restricted permissions.</summary>
codeunit 98066 "Sust Jnl Update Perm Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        Fixture: Codeunit "Sust Jnl Update Fixture ori";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        PermissionsMock: Codeunit "Permissions Mock";

    /// <summary>Verifies ReadDenied in language 1033.</summary>
    [Test]
    procedure Scenario_ReadDenied_1033()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('ReadDenied', 1033);
    end;

    /// <summary>Verifies ReadDenied in language 1039.</summary>
    [Test]
    procedure Scenario_ReadDenied_1039()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('ReadDenied', 1039);
    end;

    /// <summary>Verifies FullAllowed in language 1033.</summary>
    [Test]
    procedure Scenario_FullAllowed_1033()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('FullAllowed', 1033);
    end;

    /// <summary>Verifies FullAllowed in language 1039.</summary>
    [Test]
    procedure Scenario_FullAllowed_1039()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('FullAllowed', 1039);
    end;

    /// <summary>Verifies NativeDeleteDenied in language 1033.</summary>
    [Test]
    procedure Scenario_NativeDeleteDenied_1033()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('NativeDeleteDenied', 1033);
    end;

    /// <summary>Verifies NativeDeleteDenied in language 1039.</summary>
    [Test]
    procedure Scenario_NativeDeleteDenied_1039()
    begin
        // Story #12 AC-P | Time: none | Risk: wildcard execution must not bypass capability or data rights
        VerifyPermission('NativeDeleteDenied', 1039);
    end;

    /// <summary>Native Sustainability Edit cannot bypass the Full-only capability in language 1033.</summary>
    [Test]
    procedure Scenario_ReadNativeEditDenied_1033()
    begin
        // Story #12 AC-P: ordinary Microsoft journal rights do not grant this message type.
        VerifyPermission('ReadNativeEditDenied', 1033);
    end;

    /// <summary>Native Sustainability Edit cannot bypass the Full-only capability in language 1039.</summary>
    [Test]
    procedure Scenario_ReadNativeEditDenied_1039()
    begin
        // Story #12 AC-P: ordinary Microsoft journal rights do not grant this message type.
        VerifyPermission('ReadNativeEditDenied', 1039);
    end;

    local procedure VerifyPermission(Mode: Text; LanguageId: Integer)
    var
        Handler: Interface "Msg Interface ori";
        RequestJson: JsonObject;
        Response: JsonObject;
        Ids: JsonArray;
        Visible: Boolean;
    begin
        Assert.IsTrue(PermissionsMock.IsStarted(), 'Permission mocking must be active.');
        LowerPermissions.SetOutsideO365Scope();
        Fixture.Initialize();
        RequestJson := Fixture.Request();
        Ids.Add(Fixture.LineId('XJU12', 10000));
        RequestJson.Add('deleteLineIds', Ids);
        if Mode in ['ReadDenied', 'ReadNativeEditDenied'] then begin
            LowerPermissions.SetExactPermissionSet('BIFROST Read ori');
            LowerPermissions.AddPermissionSet('BIFROST SustRead ori');
        end else begin
            LowerPermissions.SetExactPermissionSet('BIFROST Full ori');
            if Mode = 'FullAllowed' then begin
                LowerPermissions.AddPermissionSet('BIFROST SustFull ori');
                LowerPermissions.AddPermissionSet('Sustainability Edit');
            end
            else
                LowerPermissions.AddPermissionSet('BIFROST SustRead ori');
        end;
        if Mode = 'ReadNativeEditDenied' then
            LowerPermissions.AddPermissionSet('Sustainability Edit');
        LowerPermissions.AddPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('Sust Upd Exec ori');
        Handler := Enum::"Message Type ori"::"Sustainability.Journal.Update";
        Visible := Handler.IsEnabled();
        Response := Fixture.Invoke(RequestJson, LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        if Mode = 'FullAllowed' then begin
            Assert.IsTrue(Visible, 'Configured Full users see the type.');
            Fixture.AssertText(Response, 'status', 'Success');
            Fixture.AssertCount(Response, 'deletedCount', 1);
            Assert.AreEqual(2, Fixture.LineCount('XJU12'), 'Full deletes the selected line.');
        end else begin
            Assert.IsFalse(Visible, 'Insufficient permissions hide the type.');
            Fixture.AssertText(Response, 'status', 'Error');
            Fixture.AssertText(Response, 'code', 'PermissionDenied');
            Assert.AreEqual(3, Fixture.LineCount('XJU12'), 'Denial leaves all lines intact.');
        end;
        Fixture.Cleanup();
    end;
}
