namespace Origo.Bifrost.Sustainability;

using Microsoft.Finance.Dimension;
using Microsoft.Foundation.NoSeries;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Posting;
using System.Automation;
using System.Security.User;

/// <summary>
/// Posting gate for Sustainability.Journal.Post and Sustainability.LedgerEntry.Reverse. Not included in BIFROST SustFull ori
/// or BIFROST Full ori: assign it explicitly, as the posting sets of the other Bifrost apps, to users who may commit or
/// reverse sustainability ledger entries.
/// </summary>
permissionset 70009216 "BIFROST SustPost ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Sustainability Post', MaxLength = 30, Comment = 'is-IS=Bifröst - sjálfbærni (bókun)';
    IncludedPermissionSets = "BIFROST SustRead ori";
    Permissions = codeunit "Sust Journal Post Impl ori" = X,
                  table "Sust Journal Post Access ori" = X,
                  tabledata "Sust Journal Post Access ori" = R,
                  codeunit "Sust Ledger Reverse Impl ori" = X,
                  table "Sust Reverse Access ori" = X,
                  tabledata "Sust Reverse Access ori" = R,
                  codeunit "Sustainability Jnl.-Post" = X,
                  tabledata "Sustainability Jnl. Template" = R,
                  tabledata "Sustainability Jnl. Batch" = R,
                  tabledata "Sustainability Jnl. Line" = RIMD,
                  tabledata "Sustainability Ledger Entry" = RIM,
                  tabledata "Sustainability Value Entry" = RI,
                  tabledata "Sustainability Account" = R,
                  tabledata "No. Series" = R,
                  tabledata "No. Series Line" = RM,
                  tabledata Dimension = R,
                  tabledata "Dimension Value" = R,
                  tabledata "Dimension Set Entry" = RI,
                  tabledata "Dimension Set Tree Node" = RI,
                  tabledata "Dimension Combination" = R,
                  tabledata "Dimension Value Combination" = R,
                  tabledata "Default Dimension" = R,
                  tabledata "Approval Entry" = R,
                  tabledata "User Setup" = R;
}
