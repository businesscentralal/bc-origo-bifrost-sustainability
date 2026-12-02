namespace Origo.Bifrost.Sustainability;

using Origo.Bifrost;

/// <summary>Registers the irreversible sustainability journal posting.</summary>
enumextension 70009216 "Sust Journal Post ori" extends "Message Type ori"
{
    /// <summary>Posts a checked journal batch to the sustainability ledger.</summary>
    value(70009216; "Sustainability.Journal.Post")
    {
        Caption = 'Sustainability.Journal.Post', Locked = true;
        Implementation = "Msg Interface ori" = "Sust Journal Post Impl ori", "Msg Discovery ori" = "Sust Journal Post Impl ori", "Msg Contract ori" = "Sust Journal Post Impl ori";
    }
}
