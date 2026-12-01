namespace Origo.Bifrost.Sustainability.Test;

using Origo.Bifrost.Sustainability;

/// <summary>Allows invoking the posting implementation without its capability read permission.</summary>
permissionset 98056 "Sust Post Denied ori"
{
    Assignable = false;
    Permissions = codeunit "Sust Journal Post Impl ori" = X;
}
