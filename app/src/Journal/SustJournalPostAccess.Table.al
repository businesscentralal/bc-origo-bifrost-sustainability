namespace Origo.Bifrost.Sustainability;

/// <summary>Permission marker for sustainability journal posting. No records are stored.</summary>
table 70009216 "Sust Journal Post Access ori"
{
    Access = Internal;
    DataClassification = SystemMetadata;
    Caption = 'Sustainability posting access', Comment = 'is-IS=Aðgangur að bókun sjálfbærni';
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
