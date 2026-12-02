namespace Origo.Bifrost.Sustainability;

using Microsoft.Finance.Dimension;
using Microsoft.Foundation.NoSeries;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Posting;
using System.Automation;
using System.Security.User;

/// <summary>
/// Posting gate for Sustainability.Journal.Post. Not included in BIFROST SustFull ori or BIFROST Full ori:
/// assign it explicitly, as the posting sets of the other Bifrost apps.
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
                  codeunit "Sustainability Jnl.-Post" = X,
                  tabledata "Sustainability Jnl. Template" = R,
                  tabledata "Sustainability Jnl. Batch" = R,
                  tabledata "Sustainability Jnl. Line" = RIMD,
                  tabledata "Sustainability Ledger Entry" = RI,
                  tabledata "Sustainability Value Entry" = RI,
                  tabledata "No. Series" = R,
                  tabledata "No. Series Line" = RM,
                  tabledata "Dimension Set Entry" = RI,
                  tabledata "Dimension Set Tree Node" = RI,
                  tabledata "Approval Entry" = R,
                  tabledata "User Setup" = R;
}
