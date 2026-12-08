namespace Origo.Bifrost.Sustainability;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;

/// <summary>
/// Reports the Sustainability setup state to Help.Apps.Get (#33). Read-only: it reads one setup field and
/// checks three tables with IsEmpty, writes nothing, calls nothing outside and reports no licence or trial state.
/// Steps, in the order a person does them: emission unit of measure on Sustainability Setup, at least one
/// account category, at least one sustainability account, at least one sustainability journal template.
/// The app is ready when all four are done. A table the caller cannot read counts as not done.
/// </summary>
codeunit 70009220 "Sust App Status ori"
{
    Access = Internal;
    InherentPermissions = X;
    InherentEntitlements = X;

    var
        SetupCodeTok: Label 'EMISSIONUNIT', Locked = true;
        CategoryCodeTok: Label 'CATEGORIES', Locked = true;
        AccountCodeTok: Label 'ACCOUNTS', Locked = true;
        JournalCodeTok: Label 'JOURNALTEMPLATE', Locked = true;
        CategorySetTok: Label 'Sustainability.Category.Set', Locked = true;
        AccountSetTok: Label 'Sustainability.Account.Set', Locked = true;
        EmissionSummaryTok: Label 'Sustainability.EmissionSummary.Get', Locked = true;
        SetupNameLbl: Label 'Emission unit of measure', Comment = 'is-IS=Mælieining losunar';
        CategoryNameLbl: Label 'Account categories', Comment = 'is-IS=Reikningsflokkar';
        AccountNameLbl: Label 'Sustainability accounts', Comment = 'is-IS=Sjálfbærnireikningar';
        JournalNameLbl: Label 'Journal template', Comment = 'is-IS=Sniðmát færslubókar';
        SetupActionLbl: Label 'Open Sustainability Setup and fill in Emission Unit of Measure Code.', Comment = 'is-IS=Opnaðu uppsetningu sjálfbærni og fylltu út kóða mælieiningar losunar.';
        CategoryActionLbl: Label 'Create at least one account category with Sustainability.Category.Set or on the Sustainability Account Categories page.', Comment = 'is-IS=Stofnaðu a.m.k. einn reikningsflokk með Sustainability.Category.Set eða á síðu flokka sjálfbærnireikninga.';
        AccountActionLbl: Label 'Create at least one sustainability account with Sustainability.Account.Set or in the Chart of Sustainability Accounts.', Comment = 'is-IS=Stofnaðu a.m.k. einn sjálfbærnireikning með Sustainability.Account.Set eða í bókhaldslykli sjálfbærni.';
        JournalActionLbl: Label 'Create a journal template on the Sustainability Journal Templates page.', Comment = 'is-IS=Stofnaðu sniðmát á síðu sniðmáta sjálfbærnifærslubóka.';
        ReadyActionLbl: Label 'Read your emissions with Sustainability.EmissionSummary.Get.', Comment = 'is-IS=Lestu losunina með Sustainability.EmissionSummary.Get.';
        VisibilityNoteLbl: Label 'The Sustainability message types are listed once an emission unit of measure or an account exists. A caller that knows a type can run it before that.', Comment = 'is-IS=Skilaboðagerðir sjálfbærni birtast í lista þegar mælieining losunar eða reikningur er til. Sá sem þekkir gerð getur keyrt hana fyrr.';
        JournalNoteLbl: Label 'Sustainability.Journal.Create adds lines to an existing journal template and can create the batch.', Comment = 'is-IS=Sustainability.Journal.Create bætir línum í fyrirliggjandi sniðmát færslubókar og getur stofnað bunkann.';

    /// <summary>True when AppId is this app's own id (from the current module, no GUID literal).</summary>
    procedure IsOwnApp(AppId: Guid): Boolean
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        exit(AppId = Info.Id());
    end;

    /// <summary>
    /// Fills Foundation's builder. The overview (Detail = false) gets the ready state and the next step;
    /// the detail also gets every step with its action and the notes.
    /// </summary>
    procedure AddStatus(Detail: Boolean; var AppStatus: Codeunit "Help App Status ori")
    var
        HasUnit: Boolean;
        HasCategory: Boolean;
        HasAccount: Boolean;
        HasTemplate: Boolean;
    begin
        HasUnit := HasEmissionUnit();
        HasCategory := HasAnyCategory();
        HasAccount := HasAnyAccount();
        HasTemplate := HasAnyJournalTemplate();
        AppStatus.SetReady(HasUnit and HasCategory and HasAccount and HasTemplate);
        case true of
            not HasUnit:
                AppStatus.SetNextStep(SetupActionLbl, '', Page::"Sustainability Setup");
            not HasCategory:
                AppStatus.SetNextStep(CategoryActionLbl, CategorySetTok, Page::"Sustain. Account Categories");
            not HasAccount:
                AppStatus.SetNextStep(AccountActionLbl, AccountSetTok, Page::"Chart of Sustain. Accounts");
            not HasTemplate:
                AppStatus.SetNextStep(JournalActionLbl, '', Page::"Sustainability Jnl. Templates");
            else
                AppStatus.SetNextStep(ReadyActionLbl, EmissionSummaryTok, 0);
        end;
        if not Detail then
            exit;
        AppStatus.AddStep(SetupCodeTok, SetupNameLbl, HasUnit);
        AppStatus.SetStepAction(SetupCodeTok, '', Page::"Sustainability Setup", SetupActionLbl);
        AppStatus.AddStep(CategoryCodeTok, CategoryNameLbl, HasCategory);
        AppStatus.SetStepAction(CategoryCodeTok, CategorySetTok, Page::"Sustain. Account Categories", CategoryActionLbl);
        AppStatus.AddStep(AccountCodeTok, AccountNameLbl, HasAccount);
        AppStatus.SetStepAction(AccountCodeTok, AccountSetTok, Page::"Chart of Sustain. Accounts", AccountActionLbl);
        AppStatus.AddStep(JournalCodeTok, JournalNameLbl, HasTemplate);
        AppStatus.SetStepAction(JournalCodeTok, '', Page::"Sustainability Jnl. Templates", JournalActionLbl);
        AppStatus.AddNote(VisibilityNoteLbl);
        AppStatus.AddNote(JournalNoteLbl);
    end;

    local procedure HasEmissionUnit(): Boolean
    var
        SustainabilitySetup: Record "Sustainability Setup";
    begin
        if not SustainabilitySetup.ReadPermission() then
            exit(false);
        SustainabilitySetup.ReadIsolation := IsolationLevel::ReadCommitted;
        SustainabilitySetup.SetLoadFields("Emission Unit of Measure Code");
        if not SustainabilitySetup.Get() then
            exit(false);
        exit(SustainabilitySetup."Emission Unit of Measure Code" <> '');
    end;

    local procedure HasAnyCategory(): Boolean
    var
        SustainAccountCategory: Record "Sustain. Account Category";
    begin
        if not SustainAccountCategory.ReadPermission() then
            exit(false);
        SustainAccountCategory.ReadIsolation := IsolationLevel::ReadCommitted;
        exit(not SustainAccountCategory.IsEmpty());
    end;

    local procedure HasAnyAccount(): Boolean
    var
        SustainabilityAccount: Record "Sustainability Account";
    begin
        if not SustainabilityAccount.ReadPermission() then
            exit(false);
        SustainabilityAccount.ReadIsolation := IsolationLevel::ReadCommitted;
        exit(not SustainabilityAccount.IsEmpty());
    end;

    local procedure HasAnyJournalTemplate(): Boolean
    var
        SustainabilityJnlTemplate: Record "Sustainability Jnl. Template";
    begin
        if not SustainabilityJnlTemplate.ReadPermission() then
            exit(false);
        SustainabilityJnlTemplate.ReadIsolation := IsolationLevel::ReadCommitted;
        exit(not SustainabilityJnlTemplate.IsEmpty());
    end;
}
