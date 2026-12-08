namespace Origo.Bifrost.Sustainability;

using Origo.Bifrost;

/// <summary>
/// Answers Foundation's Help.Apps.Get status event for Bifrost Sustainability only (#33).
/// Foundation raises the event once for every installed Bifrost app; this subscriber returns at once for
/// any other app id and leaves the answer to "Sust App Status ori".
/// </summary>
codeunit 70009219 "Sust App Status Subs ori"
{
    Access = Internal;
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Help Apps Events ori", OnGetAppStatus, '', false, false)]
    local procedure OnGetAppStatus(AppId: Guid; Detail: Boolean; var AppStatus: Codeunit "Help App Status ori")
    var
        SustAppStatus: Codeunit "Sust App Status ori";
    begin
        if not SustAppStatus.IsOwnApp(AppId) then
            exit;
        SustAppStatus.AddStatus(Detail, AppStatus);
    end;
}
