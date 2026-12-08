namespace Origo.Bifrost.Sustainability;

using Origo.Bifrost;

/// <summary>
/// Gives the Foundation Read role execute rights on this app's own objects.
/// Microsoft Sustainability table data is not added through this extension (AppSourceCop AS0110/AS0112):
/// role users read it with their own Business Central permissions, and the assignable
/// Bifrost Sustainability sets grant it directly.
/// </summary>
permissionsetextension 70009205 "Sust Read Role ori" extends "BIFROST Read ori"
{
    Permissions = codeunit "Sust Registration ori" = X,
        codeunit "Sust Configured ori" = X,
        codeunit "Sust App Status Subs ori" = X,
        codeunit "Sust App Status ori" = X,
        codeunit "Sust Account Bal Impl ori" = X,
        codeunit "Sust Preview Post Impl ori" = X,
        codeunit "Sust Preview Runner ori" = X,
        table "Sust Preview Access ori" = X,
        tabledata "Sust Preview Access ori" = R,
        codeunit "Sust Scorecard Get Impl ori" = X,
        codeunit "Sust Journal Check Impl ori" = X,
        codeunit "Sust Journal Check Runner ori" = X,
        table "Sust Journal Check Access ori" = X,
        tabledata "Sust Journal Check Access ori" = R,
        codeunit "Sust Emission Sum Impl ori" = X,
        table "Sust Emission Access ori" = X,
        tabledata "Sust Emission Access ori" = R;
}
