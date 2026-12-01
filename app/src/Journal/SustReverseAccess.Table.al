namespace Origo.Bifrost.Sustainability;

/// <summary>Permission marker for ledger entry reversal. No records are stored.</summary>
table 70009217 "Sust Reverse Access ori"
{
    Access = Internal;
    DataClassification = SystemMetadata;
    Caption = 'Sustainability reversal access', Comment = 'is-IS=Aðgangur að bakfærslu sjálfbærni';
    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.', Comment = 'is-IS=Færslunr.';
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
