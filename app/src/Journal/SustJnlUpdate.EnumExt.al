namespace Origo.Bifrost.Sustainability;

using Origo.Bifrost;

/// <summary>Registers the journal selective deletion contract without any posting operation.</summary>
enumextension 70009218 "Sust Jnl Update ori" extends "Message Type ori"
{
    /// <summary>Deletes selected unposted sustainability journal lines atomically.</summary>
    value(70009218; "Sustainability.Journal.Update")
    {
        Caption = 'Sustainability.Journal.Update', Locked = true;
        Implementation = "Msg Interface ori" = "Sust Jnl Update Impl ori",
                         "Msg Discovery ori" = "Sust Jnl Update Impl ori",
                         "Msg Contract ori" = "Sust Jnl Update Impl ori";
    }
}
