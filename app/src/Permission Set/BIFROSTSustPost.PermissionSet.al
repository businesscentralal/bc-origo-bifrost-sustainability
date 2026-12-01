namespace Origo.Bifrost.Sustainability;

using Microsoft.Finance.Dimension;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Ledger;

/// <summary>
/// Posting role of Bifrost Sustainability. It is not included in BIFROST SustFull ori: assign it explicitly to users who may
/// commit or reverse sustainability ledger entries. Shared by the posting message types.
/// </summary>
permissionset 70009219 "BIFROST SustPost ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Sustainability Posting', MaxLength = 30, Comment = 'is-IS=Bifröst - sjálfbærni (bókun)';
    IncludedPermissionSets = "BIFROST Sustain ori";
    Permissions = codeunit "Sust Ledger Reverse Impl ori" = X,
                  table "Sust Reverse Access ori" = X,
                  tabledata "Sust Reverse Access ori" = R,
                  tabledata "Sustainability Ledger Entry" = RIM,
                  tabledata "Sustainability Account" = R,
                  tabledata Dimension = R,
                  tabledata "Dimension Value" = R,
                  tabledata "Dimension Set Entry" = R,
                  tabledata "Dimension Combination" = R,
                  tabledata "Dimension Value Combination" = R,
                  tabledata "Default Dimension" = R;
}
