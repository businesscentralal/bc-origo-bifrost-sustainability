namespace Origo.Bifrost.Sustainability;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Ledger;
using Origo.Bifrost;

/// <summary>Reverses sustainability ledger entries after an expected-count confirmation.</summary>
codeunit 70009217 "Sust Ledger Reverse Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";

    trigger OnRun()
    begin
        Reverse(Rec);
    end;

    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        DescriptionLbl: Label 'Reverse sustainability ledger entries after an explicit expected-count confirmation. This posts reversal entries and cannot be undone.', MaxLength = 250, Comment = 'is-IS=Bakfæra sjálfbærnifærslur eftir skýrri staðfestingu á fjölda. Þetta bókar bakfærslur og er óafturkræft.';
        KeywordsLbl: Label 'reverse sustainability entries, correct emissions posting, undo sustainability ledger entry', Comment = 'is-IS=bakfæra sjálfbærnifærslur, leiðrétta bókun losunar, afturkalla sjálfbærnifærslu';
        PermissionErr: Label 'You do not have permission to reverse sustainability ledger entries.', Comment = 'is-IS=Þú hefur ekki heimild til að bakfæra sjálfbærnifærslur.';
        PermissionFixLbl: Label 'Ask an administrator for BIFROST SustPost ori and the required Business Central permissions.', Comment = 'is-IS=Biðjið kerfisstjóra um BIFROST SustPost ori og nauðsynlegar Business Central heimildir.';
        UnknownErr: Label 'Unknown request parameter: %1.', Comment = '%1 = parameter||is-IS=Óþekkt færibreyta beiðni: %1.';
        SelectorErr: Label 'Supply exactly one of entryNos (a non-empty array of entry numbers, at most 100) or glEntryNo (a positive number).', Comment = 'is-IS=Tilgreindu nákvæmlega eitt af entryNos (ekki tómt fylki færslunúmera, mest 100) eða glEntryNo (jákvæð tala).';
        SelectorFixLbl: Label 'Send only one selector with valid whole numbers, plus expectedCount.', Comment = 'is-IS=Sendu aðeins einn valmöguleika með gildum heiltölum, auk expectedCount.';
        ConfirmRequiredErr: Label 'expectedCount is required and must be a whole number of at least 1. Nothing was reversed.', Comment = 'is-IS=expectedCount er nauðsynlegt og verður að vera heiltala, að minnsta kosti 1. Engu var bakfært.';
        ConfirmRequiredFixLbl: Label 'Send expectedCount with the number of entries you intend to reverse.', Comment = 'is-IS=Sendu expectedCount með fjölda þeirra færslna sem þú ætlar að bakfæra.';
        ConfirmMismatchErr: Label 'expectedCount is %1 but %2 entries would be reversed. Nothing was reversed.', Comment = '%1 = expected, %2 = actual||is-IS=expectedCount er %1 en %2 færslur yrðu bakfærðar. Engu var bakfært.';
        ConfirmMismatchFixLbl: Label 'Read the entries again and send expectedCount equal to the number that would be reversed.', Comment = 'is-IS=Lestu færslurnar aftur og sendu expectedCount jafnt og fjöldi færslna sem yrðu bakfærðar.';
        NotFoundErr: Label 'Sustainability ledger entry %1 does not exist.', Comment = '%1 = entry number||is-IS=Sjálfbærnifærsla %1 er ekki til.';
        NoEntriesErr: Label 'No unreversed sustainability ledger entries exist for G/L entry %1.', Comment = '%1 = G/L entry number||is-IS=Engar óbakfærðar sjálfbærnifærslur eru til fyrir aðalbókarfærslu %1.';
        NotFoundFixLbl: Label 'Choose existing sustainability ledger entries.', Comment = 'is-IS=Veldu fyrirliggjandi sjálfbærnifærslur.';
        AlreadyReversedErr: Label 'Entry %1 is already reversed or is a correction entry. Nothing was reversed.', Comment = '%1 = entry number||is-IS=Færsla %1 er þegar bakfærð eða er leiðréttingarfærsla. Engu var bakfært.';
        AccountNotPostableErr: Label 'Sustainability account %1 is blocked or does not allow direct posting. Nothing was reversed.', Comment = '%1 = account number||is-IS=Sjálfbærnireikningur %1 er lokaður eða leyfir ekki beina bókun. Engu var bakfært.';
        AlreadyReversedFixLbl: Label 'Remove entries that are already reversed or are correction entries from the request.', Comment = 'is-IS=Fjarlægðu færslur sem eru þegar bakfærðar eða eru leiðréttingarfærslur úr beiðninni.';
        BcErrorFixLbl: Label 'Correct the cause reported by Business Central and send the request again.', Comment = 'is-IS=Lagfærðu orsökina sem Business Central tilkynnir og sendu beiðnina aftur.';
        BcErrorFallbackErr: Label 'Business Central could not reverse the entries. Nothing was reversed.', Comment = 'is-IS=Business Central gat ekki bakfært færslurnar. Engu var bakfært.';

    /// <summary>Executes the public message contract and converts posting failures to a response.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    begin
        Argument.AssertVersion1();
        if not HasPermission() then begin
            Refuse(Argument, 'PermissionDenied', PermissionErr, PermissionFixLbl);
            exit;
        end;
        Argument.AssertIsLicensed();
        if Argument."Omit Commit" then begin
            Reverse(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Sust Ledger Reverse Impl ori", Argument) then
            Refuse(Argument, 'BusinessCentralError', LastErrorOrFallback(), BcErrorFixLbl);
    end;

    /// <summary>Visibility affects discovery only; a known type still executes when unconfigured.</summary>
    procedure IsEnabled(): Boolean
    var
        Configured: Codeunit "Sust Configured ori";
    begin
        exit(HasPermission() and Configured.IsConfigured());
    end;

    local procedure LastErrorOrFallback(): Text
    begin
        if GetLastErrorText() <> '' then
            exit(GetLastErrorText());
        exit(BcErrorFallbackErr);
    end;

    local procedure HasPermission(): Boolean
    var
        Capability: Record "Sust Reverse Access ori";
        Entry: Record "Sustainability Ledger Entry";
    begin
        exit(Capability.ReadPermission() and Entry.ReadPermission());
    end;

    local procedure ReverseEntry(var Entry: Record "Sustainability Ledger Entry")
    var
        Reversal: Record "Sustainability Ledger Entry";
        Account: Record "Sustainability Account";
    begin
        Account.Get(Entry."Account No.");
        if Account.Blocked or not Account."Direct Posting" then
            Error(AccountNotPostableErr, Entry."Account No.");
        // The Microsoft reversal codeunit is not part of the supported BC 28 symbols, so the same correction entry is built here.
        Reversal := Entry;
        Reversal."Entry No." := 0;
        Reversal."Emission CO2" := -Entry."Emission CO2";
        Reversal."Emission CH4" := -Entry."Emission CH4";
        Reversal."Emission N2O" := -Entry."Emission N2O";
        Reversal."CO2e Emission" := -Entry."CO2e Emission";
        Reversal."Carbon Fee" := -Entry."Carbon Fee";
        Reversal."Discharged Into Water" := -Entry."Discharged Into Water";
        Reversal."Water Intensity" := -Entry."Water Intensity";
        Reversal."Waste Intensity" := -Entry."Waste Intensity";
        Reversal."Energy Consumption" := -Entry."Energy Consumption";
        Reversal.Correction := true;
        Reversal."Reversed Entry No." := Entry."Entry No.";
        Reversal."Reversed by Entry No." := 0;
        Reversal."User ID" := CopyStr(UserId(), 1, MaxStrLen(Reversal."User ID"));
        Reversal.Insert(true);
        Entry.Reversed := true;
        Entry."Reversed by Entry No." := Reversal."Entry No.";
        Entry.Modify(true);
    end;

    local procedure Reverse(var Argument: Record "Message Argument ori")
    var
        Entry: Record "Sustainability Ledger Entry";
        Selected: Record "Sustainability Ledger Entry";
        Request: JsonObject;
        Response: JsonObject;
        Rows: JsonArray;
        Row: JsonObject;
        Token: JsonToken;
        Item: JsonToken;
        KeyName: Text;
        EntryNos: List of [Integer];
        EntryNo: Integer;
        GLEntryNo: Integer;
        ExpectedCount: Integer;
        ActualCount: Integer;
    begin
        Request := Argument.GetRequestJson();
        foreach KeyName in Request.Keys() do
            if not (KeyName in ['entryNos', 'glEntryNo', 'expectedCount']) then begin
                Refuse(Argument, 'UnknownParameter', StrSubstNo(UnknownErr, KeyName), SelectorFixLbl);
                exit;
            end;
        if Request.Contains('entryNos') = Request.Contains('glEntryNo') then begin
            Refuse(Argument, 'InvalidParameter', SelectorErr, SelectorFixLbl);
            exit;
        end;
        if Request.Get('entryNos', Token) then begin
            if not Token.IsArray() then begin
                Refuse(Argument, 'InvalidParameter', SelectorErr, SelectorFixLbl);
                exit;
            end;
            if (Token.AsArray().Count() = 0) or (Token.AsArray().Count() > 100) then begin
                Refuse(Argument, 'InvalidParameter', SelectorErr, SelectorFixLbl);
                exit;
            end;
            foreach Item in Token.AsArray() do begin
                if not ReadWholeNumber(Item, EntryNo) then begin
                    Refuse(Argument, 'InvalidParameter', SelectorErr, SelectorFixLbl);
                    exit;
                end;
                if not EntryNos.Contains(EntryNo) then
                    EntryNos.Add(EntryNo);
            end;
        end else begin
            Request.Get('glEntryNo', Token);
            if not ReadWholeNumber(Token, GLEntryNo) then begin
                Refuse(Argument, 'InvalidParameter', SelectorErr, SelectorFixLbl);
                exit;
            end;
        end;
        if not Request.Get('expectedCount', Token) then begin
            Refuse(Argument, 'ConfirmationRequired', ConfirmRequiredErr, ConfirmRequiredFixLbl);
            exit;
        end;
        if not ReadWholeNumber(Token, ExpectedCount) then begin
            Refuse(Argument, 'ConfirmationRequired', ConfirmRequiredErr, ConfirmRequiredFixLbl);
            exit;
        end;

        Selected.SetCurrentKey("Entry No.");
        if EntryNos.Count() > 0 then begin
            foreach EntryNo in EntryNos do begin
                if not Entry.Get(EntryNo) then begin
                    Refuse(Argument, 'RecordNotFound', StrSubstNo(NotFoundErr, EntryNo), NotFoundFixLbl);
                    exit;
                end;
                if Entry.Reversed or (Entry."Reversed Entry No." <> 0) then begin
                    Refuse(Argument, 'PreconditionFailed', StrSubstNo(AlreadyReversedErr, EntryNo), AlreadyReversedFixLbl);
                    exit;
                end;
            end;
            ActualCount := EntryNos.Count();
        end else begin
            Entry.SetRange("G/L Entry No.", GLEntryNo);
            Entry.SetRange(Reversed, false);
            Entry.SetRange("Reversed Entry No.", 0);
            ActualCount := Entry.Count();
            if ActualCount = 0 then begin
                Refuse(Argument, 'RecordNotFound', StrSubstNo(NoEntriesErr, GLEntryNo), NotFoundFixLbl);
                exit;
            end;
            Entry.FindSet();
            repeat
                EntryNos.Add(Entry."Entry No.");
            until Entry.Next() = 0;
        end;
        if ExpectedCount <> ActualCount then begin
            Refuse(Argument, 'ConfirmationMismatch', StrSubstNo(ConfirmMismatchErr, ExpectedCount, ActualCount), ConfirmMismatchFixLbl);
            exit;
        end;

        // Every entry is reversed in this transaction; any error aborts the whole request.
        foreach EntryNo in EntryNos do begin
            Entry.Reset();
            Entry.Get(EntryNo);
            ReverseEntry(Entry);
        end;

        foreach EntryNo in EntryNos do begin
            Entry.Get(EntryNo);
            Clear(Row);
            Row.Add('entryNo', Entry."Entry No.");
            Row.Add('reversalEntryNo', Entry."Reversed by Entry No.");
            Row.Add('documentNo', Entry."Document No.");
            Row.Add('accountNo', Entry."Account No.");
            Row.Add('CO2e', Entry."CO2e Emission");
            Rows.Add(Row);
        end;
        Response.Add('status', 'Success');
        Response.Add('reversedCount', EntryNos.Count());
        Response.Add('entries', Rows);
        Argument.SetResponseJson(Response);
    end;

    local procedure ReadWholeNumber(Token: JsonToken; var Value: Integer): Boolean
    var
        Serialized: Text;
        Number: Decimal;
    begin
        if not Token.IsValue() then
            exit(false);
        if Token.AsValue().IsNull() then
            exit(false);
        Token.WriteTo(Serialized);
        if CopyStr(Serialized, 1, 1) = '"' then
            exit(false);
        if not Evaluate(Number, Serialized, 9) then
            exit(false);
        if (Number <> Round(Number, 1)) or (Number < 1) or (Number > 2147483647) then
            exit(false);
        Value := Number;
        exit(true);
    end;

    local procedure Refuse(var Argument: Record "Message Argument ori"; Code: Text; Message: Text; Fix: Text)
    var
        Response: JsonObject;
        Errors: JsonArray;
        Entry: JsonObject;
    begin
        Response.Add('status', 'Error');
        Response.Add('code', Code);
        Response.Add('error', Message);
        Response.Add('nextStep', Fix);
        Response.Add('rollback', true);
        Entry.Add('code', Code);
        Entry.Add('when', Message);
        Entry.Add('fix', Fix);
        Errors.Add(Entry);
        Response.Add('errors', Errors);
        Argument.SetResponseJson(Response);
    end;

    /// <summary>Provides GetDescription for the public reversal contract.</summary>
    procedure GetDescription() Description: Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetSelectionDescription for the public reversal contract.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides GetKeywords for the public reversal contract.</summary>
    procedure GetKeywords(): Text
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Provides GetFilterTableNo for the public reversal contract.</summary>
    procedure GetFilterTableNo() FilterTableId: Integer
    begin
        exit(Database::"Sustainability Ledger Entry");
    end;

    /// <summary>Provides GetMessageDirection for the public reversal contract.</summary>
    procedure GetMessageDirection() MessageDirection: Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Provides GetEnvelope for the public reversal contract.</summary>
    procedure GetEnvelope(var Envelope: JsonObject): Boolean
    var
        Subject: JsonObject;
    begin
        Subject.Add('use', 'notUsed');
        Envelope.Add('subject', Subject);
        Envelope.Add('dataRequired', true);
        Envelope.Add('version', '1.0');
        Envelope.Add('contentType', 'text/json');
        exit(true);
    end;

    /// <summary>Provides GetParameters for the public reversal contract.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        EntryNosLbl: Label 'Entry numbers of the sustainability ledger entries to reverse (1 to 100). Use either entryNos or glEntryNo.', Comment = 'is-IS=Færslunúmer sjálfbærnifærslna sem á að bakfæra (1 til 100). Notaðu annaðhvort entryNos eða glEntryNo.';
        GlEntryLbl: Label 'G/L entry number; reverses every unreversed sustainability entry collected from it. Use either entryNos or glEntryNo.', Comment = 'is-IS=Aðalbókarfærslunúmer; bakfærir allar óbakfærðar sjálfbærnifærslur sem voru sóttar úr henni. Notaðu annaðhvort entryNos eða glEntryNo.';
        ExpectedLbl: Label 'Confirmation: the exact number of entries that will be reversed. A missing or different number refuses the request and reverses nothing.', Comment = 'is-IS=Staðfesting: nákvæmur fjöldi færslna sem verða bakfærðar. Vantar talan eða er önnur er beiðni hafnað og engu bakfært.';
    begin
        Parameters.Add(ContractMgt.Parameter('entryNos', 'array', false, EntryNosLbl));
        Parameters.Add(ContractMgt.Parameter('glEntryNo', 'integer', false, GlEntryLbl));
        Parameters.Add(ContractMgt.Parameter('expectedCount', 'integer', true, ExpectedLbl));
        exit(true);
    end;

    /// <summary>Provides GetEffect for the public reversal contract.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
        ChangesLbl: Label 'Inserts one correction entry with negated emission, water, waste, energy and carbon fee values per selected entry and marks the original reversed, using the standard Sustainability reversal. The request is all-or-nothing. Irreversible: a reversal cannot be undone through this type. The reversal calls no Commit of its own.', Comment = 'is-IS=Stofnar eina leiðréttingarfærslu með neikvæðum gildum losunar, vatns, úrgangs, orku og kolefnisgjalds fyrir hverja valda færslu og merkir upprunalegu færsluna bakfærða með stöðluðu bakfærslunni. Beiðnin er allt eða ekkert. Óafturkræft: ekki er hægt að afturkalla bakfærslu með þessari gerð. Bakfærslan kallar ekki á Commit sjálf.';
        PreconditionLbl: Label 'Entries were posted from a sustainability journal, are not already reversed, and their account, dimensions and permissions still allow posting. The caller confirms the count with expectedCount.', Comment = 'is-IS=Færslur voru bókaðar úr sjálfbærnibók, eru ekki þegar bakfærðar og reikningur, víddir og heimildir leyfa enn bókun. Kallandi staðfestir fjölda með expectedCount.';
    begin
        Effect.Add('effect', 'write');
        Effect.Add('changes', ChangesLbl);
        Effect.Add('idempotent', false);
        Effect.Add('permissionSet', 'BIFROST SustPost ori');
        Preconditions.Add(PreconditionLbl);
        Effect.Add('preconditions', Preconditions);
        exit(true);
    end;

    /// <summary>Provides GetErrors for the public reversal contract.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    begin
        AddError(Errors, 'PermissionDenied', PermissionErr, PermissionFixLbl);
        AddError(Errors, 'UnknownParameter', UnknownErr, SelectorFixLbl);
        AddError(Errors, 'InvalidParameter', SelectorErr, SelectorFixLbl);
        AddError(Errors, 'ConfirmationRequired', ConfirmRequiredErr, ConfirmRequiredFixLbl);
        AddError(Errors, 'ConfirmationMismatch', ConfirmMismatchErr, ConfirmMismatchFixLbl);
        AddError(Errors, 'RecordNotFound', NotFoundErr, NotFoundFixLbl);
        AddError(Errors, 'PreconditionFailed', AlreadyReversedErr, AlreadyReversedFixLbl);
        AddError(Errors, 'BusinessCentralError', BcErrorFallbackErr, BcErrorFixLbl);
        exit(true);
    end;

    local procedure AddError(var Errors: JsonArray; Code: Text; When: Text; Fix: Text)
    var
        Entry: JsonObject;
    begin
        Entry.Add('code', Code);
        Entry.Add('when', When);
        Entry.Add('fix', Fix);
        Errors.Add(Entry);
    end;

    /// <summary>Provides GetResponse for the public reversal contract.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        Fields: JsonArray;
        CountLbl: Label 'Number of entries reversed.', Comment = 'is-IS=Fjöldi færslna sem voru bakfærðar.';
        EntriesLbl: Label 'One row per reversed entry: entryNo, reversalEntryNo, documentNo, accountNo and CO2e of the original.', Comment = 'is-IS=Ein lína fyrir hverja bakfærða færslu: entryNo, reversalEntryNo, documentNo, accountNo og CO2e upprunalegu færslunnar.';
    begin
        Fields.Add(ContractMgt.ResponseField('status', 'string', 'Success'));
        Fields.Add(ContractMgt.ResponseField('reversedCount', 'integer', CountLbl));
        Fields.Add(ContractMgt.ResponseField('entries', 'array', EntriesLbl));
        Response.Add('contentType', 'text/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Provides GetExamples for the public reversal contract.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    var
        TitleLbl: Label 'Reverse two entries', Comment = 'is-IS=Bakfæra tvær færslur';
    begin
        Examples.Add(ContractMgt.Example(TitleLbl,
            '{"type":"Sustainability.LedgerEntry.Reverse","data":{"entryNos":[41,42],"expectedCount":2}}',
            '{"status":"Success","reversedCount":2,"entries":[{"entryNo":41,"reversalEntryNo":43,"documentNo":"CRONUS-001","accountNo":"1000","CO2e":10},{"entryNo":42,"reversalEntryNo":44,"documentNo":"CRONUS-001","accountNo":"1000","CO2e":5}]}'));
        exit(true);
    end;

    /// <summary>Provides GetOverview for the public reversal contract.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := DescriptionLbl;
        exit(true);
    end;

    /// <summary>Provides GetNotes for the public reversal contract.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    var
        NotesLbl: Label 'Send exactly one of entryNos or glEntryNo, plus expectedCount. Entries posted from documents are refused by Business Central; use a corrective document. Hidden types remain callable when Sustainability is unconfigured.', Comment = 'is-IS=Sendu nákvæmlega eitt af entryNos eða glEntryNo, auk expectedCount. Business Central hafnar færslum sem bókaðar voru úr skjölum; notaðu leiðréttingarskjal. Faldar gerðir eru áfram kallanlegar þegar sjálfbærni er óstillt.';
    begin
        Notes := NotesLbl;
        exit(true);
    end;

    /// <summary>Provides GetTarget for the public reversal contract.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetMetering for the public reversal contract.</summary>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetRelated for the public reversal contract.</summary>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>Provides GetWorkflow for the public reversal contract.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;
}
