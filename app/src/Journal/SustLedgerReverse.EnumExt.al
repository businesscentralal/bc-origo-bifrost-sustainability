namespace Origo.Bifrost.Sustainability;

using Origo.Bifrost;

/// <summary>Registers the confirmed reversal of sustainability ledger entries.</summary>
enumextension 70009217 "Sust Ledger Reverse ori" extends "Message Type ori"
{
    /// <summary>Reverses sustainability ledger entries after an explicit expected-count confirmation.</summary>
    value(70009217; "Sustainability.LedgerEntry.Reverse")
    {
        Caption = 'Sustainability.LedgerEntry.Reverse', Locked = true;
        Implementation = "Msg Interface ori" = "Sust Ledger Reverse Impl ori", "Msg Discovery ori" = "Sust Ledger Reverse Impl ori", "Msg Contract ori" = "Sust Ledger Reverse Impl ori";
    }
}
