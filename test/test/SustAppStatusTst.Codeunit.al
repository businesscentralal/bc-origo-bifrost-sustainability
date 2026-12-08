namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using Origo.Bifrost.Sustainability;
using System.TestLibraries.Utilities;

/// <summary>
/// Bifrost Sustainability reports its own setup state to Help.Apps.Get (#33). Every scenario goes through
/// the Dispatcher in 1033 and 1039. The tests own their data; the test runner rolls every change back.
/// The app catalogue cannot be read in tests, so Help.Apps.Get uses its installed-apps fallback, which asks
/// the app the same way.
/// </summary>
codeunit 98070 "Sust App Status Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        AppNameTok: Label 'Bifrost Sustainability', Locked = true;
        FoundationNameTok: Label 'Bifrost Foundation', Locked = true;
        UnitTok: Label 'KG', Locked = true;
        CategoryTok: Label 'BFSUST98070', Locked = true;
        AccountNoTok: Label 'BFSUST98070', Locked = true;
        TemplateTok: Label 'BFS98070', Locked = true;
        EmissionSummaryTok: Label 'Sustainability.EmissionSummary.Get', Locked = true;
        AccountSetTok: Label 'Sustainability.Account.Set', Locked = true;
        SetupActionEnTxt: Label 'Open Sustainability Setup and fill in Emission Unit of Measure Code.', Locked = true;
        SetupActionIsTxt: Label 'Opnaðu uppsetningu sjálfbærni og fylltu út kóða mælieiningar losunar.', Locked = true;
        AccountActionEnTxt: Label 'Create at least one sustainability account with Sustainability.Account.Set or in the Chart of Sustainability Accounts.', Locked = true;
        ReadyActionEnTxt: Label 'Read your emissions with Sustainability.EmissionSummary.Get.', Locked = true;
        ReadyActionIsTxt: Label 'Lestu losunina með Sustainability.EmissionSummary.Get.', Locked = true;

    [Test]
    procedure AC06_NotSetUp_OverviewAndDetail_1033()
    begin
        NotSetUp(1033, SetupActionEnTxt);
    end;

    [Test]
    procedure AC06_NotSetUp_OverviewAndDetail_1039()
    begin
        NotSetUp(1039, SetupActionIsTxt);
    end;

    [Test]
    procedure AC06_FullySetUp_IsReady_1033()
    begin
        FullySetUp(1033, ReadyActionEnTxt);
    end;

    [Test]
    procedure AC06_FullySetUp_IsReady_1039()
    begin
        FullySetUp(1039, ReadyActionIsTxt);
    end;

    [Test]
    procedure AC04_PartlySetUp_NextStepIsFirstOpenStep()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] an emission unit and a category, but no account and no journal template
        ClearSetup();
        SetEmissionUnit(UnitTok);
        InsertCategory();
        // [WHEN] the overview is read
        Entry := FindEntry(Dispatch('', 1033), 'setupNotFinished', AppNameTok);
        // [THEN] the next step is the account step, with its message type (the types are visible now)
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'The app answers for itself.');
        Assert.AreEqual(AccountActionEnTxt, TextOf(Entry, 'nextStep'), 'The first open step is the next step.');
        Assert.AreEqual(AccountSetTok, TextOf(Entry, 'nextMessageType'), 'The account step names Sustainability.Account.Set.');
        Assert.AreNotEqual('', TextOf(Entry, 'nextPageUrl'), 'The account step links the chart of accounts.');
    end;

    [Test]
    procedure AC01_OtherAppIdIsIgnored()
    var
        SustAppStatus: Codeunit "Sust App Status ori";
        Entry: JsonObject;
        EntryText: Text;
    begin
        // [GIVEN] Sustainability not set up
        ClearSetup();
        // [THEN] another app id is not this app's own id
        Assert.IsFalse(SustAppStatus.IsOwnApp(CreateGuid()), 'Another app id is ignored.');
        // [WHEN] the Foundation detail is read
        Entry := ResultOf(Dispatch(FoundationNameTok, 1033));
        Entry.WriteTo(EntryText);
        // [THEN] none of this app's steps or texts reach the Foundation entry
        Assert.IsFalse(EntryText.Contains('EMISSIONUNIT'), 'No Sustainability step on Foundation: ' + EntryText);
        Assert.IsFalse(EntryText.Contains(SetupActionEnTxt), 'No Sustainability next step on Foundation.');
    end;

    local procedure NotSetUp(LanguageId: Integer; ExpectedNextStep: Text)
    var
        Entry: JsonObject;
        Token: JsonToken;
        Steps: JsonArray;
        Step: JsonToken;
        Codes: Text;
    begin
        // [GIVEN] no emission unit, category, account or journal template
        ClearSetup();
        // [WHEN] the overview is read
        Entry := FindEntry(Dispatch('', LanguageId), 'setupNotFinished', AppNameTok);
        // [THEN] the app is not ready, it answered itself and names the setup page as the next step
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'The app answers for itself.');
        Assert.AreEqual(ExpectedNextStep, TextOf(Entry, 'nextStep'), 'Next step text in the session language.');
        Assert.AreNotEqual('', TextOf(Entry, 'nextPageUrl'), 'The next step links Sustainability Setup.');
        Assert.IsFalse(Entry.Contains('setupSteps'), 'The overview has no steps.');
        Assert.IsFalse(Entry.Contains('notes'), 'The overview has no notes.');
        // [WHEN] the detail is read
        Entry := ResultOf(Dispatch(AppNameTok, LanguageId));
        // [THEN] four steps in order, none completed, and the notes
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'Detail: the app answers for itself.');
        Entry.Get('ready', Token);
        Assert.IsFalse(Token.AsValue().AsBoolean(), 'Not ready.');
        Entry.Get('setupSteps', Token);
        Steps := Token.AsArray();
        foreach Step in Steps do begin
            Codes += TextOf(Step.AsObject(), 'code') + ',';
            Step.AsObject().Get('completed', Token);
            Assert.IsFalse(Token.AsValue().AsBoolean(), 'No step is done: ' + TextOf(Step.AsObject(), 'code'));
            Assert.AreNotEqual('', TextOf(Step.AsObject(), 'text'), 'Each step says what to do.');
            Assert.AreNotEqual('', TextOf(Step.AsObject(), 'pageUrl'), 'Each step links its setup page.');
        end;
        Assert.AreEqual('EMISSIONUNIT,CATEGORIES,ACCOUNTS,JOURNALTEMPLATE,', Codes, 'Steps in the order a person does them.');
        Entry.Get('notes', Token);
        Assert.AreEqual(2, Token.AsArray().Count(), 'Two notes in the detail.');
    end;

    local procedure FullySetUp(LanguageId: Integer; ExpectedNextStep: Text)
    var
        Entry: JsonObject;
        Token: JsonToken;
        Step: JsonToken;
    begin
        // [GIVEN] every setup step done
        ClearSetup();
        SetEmissionUnit(UnitTok);
        InsertCategory();
        InsertAccount();
        InsertTemplate();
        // [WHEN] the overview is read
        Entry := FindEntry(Dispatch('', LanguageId), 'ready', AppNameTok);
        // [THEN] the app is ready and points a caller to a read type
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'The app answers for itself.');
        Assert.AreEqual(EmissionSummaryTok, TextOf(Entry, 'nextMessageType'), 'Ready: the next type is a read type.');
        // [WHEN] the detail is read
        Entry := ResultOf(Dispatch(AppNameTok, LanguageId));
        // [THEN] ready, every step completed
        Entry.Get('ready', Token);
        Assert.IsTrue(Token.AsValue().AsBoolean(), 'Ready.');
        Assert.AreEqual(ExpectedNextStep, TextOf(Entry, 'nextStep'), 'Ready next step text in the session language.');
        Entry.Get('setupSteps', Token);
        Assert.AreEqual(4, Token.AsArray().Count(), 'Four steps.');
        foreach Step in Token.AsArray() do begin
            Step.AsObject().Get('completed', Token);
            Assert.IsTrue(Token.AsValue().AsBoolean(), 'Step done: ' + TextOf(Step.AsObject(), 'code'));
        end;
    end;

    local procedure Dispatch(Subject: Text; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseText: Text;
        ResponseContentType: Text[100];
        MessageId: Guid;
        TaskId: Guid;
        ResponseTime: Duration;
    begin
        RequestContent.AddText('{}');
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Help.Apps.Get", Enum::"Message Version ori"::"1.0", CopyStr(Subject, 1, 250), 'sustainability33-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure ResultOf(Response: JsonObject): JsonObject
    var
        Token: JsonToken;
    begin
        if not Response.Get('result', Token) then
            Error(Format(Response));
        exit(Token.AsObject());
    end;

    local procedure FindEntry(Response: JsonObject; Bucket: Text; Name: Text): JsonObject
    var
        Token: JsonToken;
        Entry: JsonToken;
    begin
        if not ResultOf(Response).Get(Bucket, Token) then
            Error('%1 is missing: %2', Bucket, Format(Response));
        foreach Entry in Token.AsArray() do
            if TextOf(Entry.AsObject(), 'name') = Name then
                exit(Entry.AsObject());
        Error('%1 is not in %2: %3', Name, Bucket, Format(Response));
    end;

    local procedure TextOf(Object: JsonObject; Name: Text): Text
    var
        Token: JsonToken;
    begin
        if Object.Get(Name, Token) then
            if Token.IsValue() then
                if not Token.AsValue().IsNull() then
                    exit(Token.AsValue().AsText());
        exit('');
    end;

    local procedure ClearSetup()
    var
        SustainabilityAccount: Record "Sustainability Account";
        SustainAccountCategory: Record "Sustain. Account Category";
        SustainabilityJnlTemplate: Record "Sustainability Jnl. Template";
    begin
        SetEmissionUnit('');
        SustainabilityAccount.DeleteAll(false);
        SustainAccountCategory.DeleteAll(false);
        SustainabilityJnlTemplate.DeleteAll(false);
    end;

    local procedure SetEmissionUnit(UnitCode: Code[10])
    var
        SustainabilitySetup: Record "Sustainability Setup";
    begin
        if not SustainabilitySetup.Get() then begin
            SustainabilitySetup.Init();
            SustainabilitySetup.Insert(false);
        end;
        SustainabilitySetup."Emission Unit of Measure Code" := UnitCode;
        SustainabilitySetup.Modify(false);
    end;

    local procedure InsertCategory()
    var
        SustainAccountCategory: Record "Sustain. Account Category";
    begin
        SustainAccountCategory.Init();
        SustainAccountCategory.Code := CategoryTok;
        SustainAccountCategory.Insert(false);
    end;

    local procedure InsertAccount()
    var
        SustainabilityAccount: Record "Sustainability Account";
    begin
        SustainabilityAccount.Init();
        SustainabilityAccount."No." := AccountNoTok;
        SustainabilityAccount.Category := CategoryTok;
        SustainabilityAccount.Insert(false);
    end;

    local procedure InsertTemplate()
    var
        SustainabilityJnlTemplate: Record "Sustainability Jnl. Template";
    begin
        SustainabilityJnlTemplate.Init();
        SustainabilityJnlTemplate.Name := TemplateTok;
        SustainabilityJnlTemplate.Insert(false);
    end;
}
