namespace Origo.Bifrost.Sustainability.Test;

using Origo.Bifrost.Sustainability;

/// <summary>Allows invoking the reversal implementation without its capability read permission.</summary>
permissionset 98062 "Sust Rev Denied ori"
{
    Assignable = false;
    Permissions = codeunit "Sust Ledger Reverse Impl ori" = X;
}
