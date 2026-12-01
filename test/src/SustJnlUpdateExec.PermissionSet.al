namespace Origo.Bifrost.Sustainability.Test;

using Origo.Bifrost.Sustainability;

/// <summary>Test-only execution rights; grants no business data or capability access.</summary>
permissionset 98069 "Sust Upd Exec ori"
{
    Assignable = false;
    Permissions = codeunit "Sust Jnl Update Impl ori" = X,
        codeunit "Sust Jnl Update Fixture ori" = X;
}
