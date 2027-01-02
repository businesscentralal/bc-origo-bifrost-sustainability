namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Finance.Dimension;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Sustainability.Account;
using Microsoft.Sustainability.Journal;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.TestLibraries.Utilities;

/// <summary>
/// Tests Sustainability.Account.Set (#14) through Foundation's public Dispatcher ori: the happy path and idempotency,
/// every refusal of the story, no ledger posting (D2) and the visibility rule (D5), in languages 1033 and 1039.
/// </summary>
codeunit 98025 "Sust Account Set Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        CategoryTok: Label 'TSTCAT', Locked = true;
        OtherCategoryTok: Label 'TSTCAT2', Locked = true;
        SubcategoryTok: Label 'TSTSUB', Locked = true;
        CaseTok: Label '%1 = %2, would create: %3', Locked = true;
        OtherSubcategoryTok: Label 'TSTSUB2', Locked = true;

    [Test]
    procedure Scenario_AC03_CreatesAccountWithCategory_English()
    begin
        VerifyCreatesAccount(1033);
    end;

    [Test]
    procedure Scenario_AC03_CreatesAccountWithCategory_Icelandic()
    begin
        VerifyCreatesAccount(1039);
    end;

    [Test]
    procedure Scenario_AC03_SameRequestTwice_IsIdempotent()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] A category with a subcategory
        Initialize();
        AccountNo := NewAccountNo();
        Request := NewRequest(AccountNo, CategoryTok, SubcategoryTok);

        // [WHEN] The same request is sent twice
        Invoke(Request, '', 1033);
        Response := Invoke(Request, '', 1033);

        // [THEN] The second call succeeds as an update and the account is the same
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The second call must succeed.');
        Assert.IsFalse(GetBool(Response, 'created'), 'The second call must update, not create.');
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual(SubcategoryTok, SustainabilityAccount.Subcategory, 'The subcategory must be kept.');
        SustainabilityAccount.SetRange("No.", AccountNo);
        Assert.RecordCount(SustainabilityAccount, 1);
    end;

    [Test]
    procedure Scenario_AC03_UpdatesExistingAccountBySubject()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] An existing account
        Initialize();
        AccountNo := NewAccountNo();
        Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', 1033);

        // [WHEN] Only the name and the blocked flag are sent, with the number as the subject
        Request.Add('name', 'Renamed account');
        Request.Add('blocked', true);
        Response := Invoke(Request, AccountNo, 1033);

        // [THEN] Those fields change and the category stays
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The update must succeed.');
        Assert.IsFalse(GetBool(Response, 'created'), 'An existing account is updated.');
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual('Renamed account', SustainabilityAccount.Name, 'The name must be updated.');
        Assert.IsTrue(SustainabilityAccount.Blocked, 'The account must be blocked.');
        Assert.AreEqual(CategoryTok, SustainabilityAccount.Category, 'Fields not sent keep their values.');
    end;

    [Test]
    procedure Scenario_AC04_MissingNo_IsRefused_English()
    begin
        VerifyMissingNo(1033, 'missing the required parameter');
    end;

    [Test]
    procedure Scenario_AC04_MissingNo_IsRefused_Icelandic()
    begin
        VerifyMissingNo(1039, 'vantar nauðsynlega færibreytu');
    end;

    [Test]
    procedure Scenario_AC04_UnknownCategory_IsRefused()
    var
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] A category code that does not exist
        Initialize();
        AccountNo := NewAccountNo();

        // [WHEN] An account is set with it
        Response := Invoke(NewRequest(AccountNo, 'NOSUCHCAT', ''), '', 1033);

        // [THEN] InvalidCategory is refused as InvalidParameter on category and nothing is created
        VerifyRefusal(Response, 'InvalidParameter', 'category');
        VerifyAccountMissing(AccountNo);
    end;

    [Test]
    procedure Scenario_AC04_SubcategoryOfOtherCategory_IsRefused_Icelandic()
    var
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] A subcategory that belongs to another category
        Initialize();
        AccountNo := NewAccountNo();

        // [WHEN] An account is set with the category and the foreign subcategory, in Icelandic
        Response := Invoke(NewRequest(AccountNo, CategoryTok, OtherSubcategoryTok), '', 1039);

        // [THEN] The refusal names the subcategory in Icelandic and nothing is created
        VerifyRefusal(Response, 'InvalidParameter', 'subcategory');
        Assert.IsTrue(GetText(Response, 'error').Contains('tilheyrir ekki'), 'The refusal must be Icelandic: ' + GetText(Response, 'error'));
        VerifyAccountMissing(AccountNo);
    end;

    [Test]
    procedure Scenario_AC04_BlockingAccountInUse_IsRefused()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
        BatchName: Code[10];
    begin
        // [GIVEN] An account with an open journal line
        Initialize();
        AccountNo := NewAccountNo();
        Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', 1033);
        BatchName := CreateJournalLine(AccountNo);

        // [WHEN] The account is blocked
        Request.Add('no', AccountNo);
        Request.Add('blocked', true);
        Request.Add('name', 'Must not be saved');
        Response := Invoke(Request, '', 1033);

        // [THEN] AccountInUse is refused as PreconditionFailed with the batch name, and nothing changes
        VerifyRefusal(Response, 'PreconditionFailed', 'blocked');
        Assert.IsTrue(GetText(Response, 'error').Contains(BatchName), 'The refusal must name the batch: ' + GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.IsFalse(SustainabilityAccount.Blocked, 'The account must not be blocked.');
        Assert.AreNotEqual('Must not be saved', SustainabilityAccount.Name, 'A refusal leaves nothing changed.');
    end;

    [Test]
    procedure Scenario_AC04_BusinessCentralValidationError_SavesNothing()
    var
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] A new posting account with a totaling filter, which Business Central refuses
        Initialize();
        AccountNo := NewAccountNo();
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Posting');
        Request.Add('totaling', '10000..19999');

        // [WHEN] The account is set
        Response := Invoke(Request, '', 1033);

        // [THEN] The answer is a BusinessCentralError and the insert is rolled back
        Assert.AreEqual('Error', GetText(Response, 'status'), 'A validation error must answer Error.');
        Assert.AreEqual('BusinessCentralError', GetText(Response, 'code'), 'A Business Central error keeps its code.');
        Assert.AreNotEqual('', GetText(Response, 'error'), 'The Business Central message must be carried.');
        VerifyAccountMissing(AccountNo);
    end;

    [Test]
    procedure Scenario_AC04_InvalidAccountType_IsRefused()
    var
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] An account type outside the allowed set
        Initialize();
        AccountNo := NewAccountNo();
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Sideways');

        // [WHEN] The account is set
        Response := Invoke(Request, '', 1033);

        // [THEN] It is refused before anything is written
        VerifyRefusal(Response, 'InvalidParameter', 'accountType');
        VerifyAccountMissing(AccountNo);
    end;

    [Test]
    procedure Scenario_AC03_TotalAccountNeedsNoCategory()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] An End-Total account with a totaling filter and no category
        Initialize();
        AccountNo := NewAccountNo();
        Request.Add('no', AccountNo);
        Request.Add('name', 'Total emissions');
        Request.Add('accountType', 'End-Total');
        Request.Add('totaling', '10000..19999');

        // [WHEN] The account is set
        Response := Invoke(Request, '', 1033);

        // [THEN] It is created with the totaling and no category
        Assert.AreEqual('Success', GetText(Response, 'status'), 'A total account needs no category: ' + GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual('10000..19999', SustainabilityAccount.Totaling, 'The totaling must be stored.');
        Assert.AreEqual('', SustainabilityAccount.Category, 'No category is set.');
    end;

    [Test]
    procedure Scenario_AC06_PostsNoLedgerEntry()
    var
        SustainabilityLedgerEntry: Record "Sustainability Ledger Entry";
        Request: JsonObject;
        CountBefore: Integer;
    begin
        // [GIVEN] The current number of sustainability ledger entries
        Initialize();
        CountBefore := SustainabilityLedgerEntry.Count();
        Request := NewRequest(NewAccountNo(), CategoryTok, SubcategoryTok);
        Request.Add('blocked', false);

        // [WHEN] An account is created and updated
        Invoke(Request, '', 1033);
        Invoke(Request, '', 1033);

        // [THEN] No ledger entry is written
        Assert.AreEqual(CountBefore, SustainabilityLedgerEntry.Count(), 'Sustainability.Account.Set must post nothing (D2).');
    end;

    [Test]
    procedure Scenario_ACV_ConfiguredCompany_TypeIsVisible()
    var
        SustainabilitySetup: Record "Sustainability Setup";
        SustainabilityAccount: Record "Sustainability Account";
        MessageInterface: Interface "Msg Interface ori";
    begin
        // [GIVEN] No accounts, but the setup names an emission unit of measure
        Initialize();
        SustainabilityAccount.DeleteAll();
        if not SustainabilitySetup.Get() then
            SustainabilitySetup.Insert();
        SustainabilitySetup."Emission Unit of Measure Code" := 'KG';
        SustainabilitySetup.Modify();

        // [WHEN] Foundation asks the type whether it is enabled
        MessageInterface := Enum::"Message Type ori"::"Sustainability.Account.Set";

        // [THEN] It is visible for a user with the Full grant
        Assert.IsTrue(MessageInterface.IsEnabled(), 'The type must be visible in a configured company.');
    end;

    [Test]
    procedure Scenario_ACV_UnconfiguredCompany_TypeIsHiddenButRuns()
    var
        SustainabilitySetup: Record "Sustainability Setup";
        SustainabilityAccount: Record "Sustainability Account";
        MessageInterface: Interface "Msg Interface ori";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] A company without accounts and with a blank setup
        Initialize();
        SustainabilityAccount.DeleteAll();
        if SustainabilitySetup.Get() then begin
            SustainabilitySetup."Emission Unit of Measure Code" := '';
            SustainabilitySetup.Modify();
        end;

        // [WHEN] Foundation asks the type whether it is enabled
        MessageInterface := Enum::"Message Type ori"::"Sustainability.Account.Set";

        // [THEN] It is hidden, yet a caller that knows the type can still run it
        Assert.IsFalse(MessageInterface.IsEnabled(), 'The type must be hidden in an unconfigured company.');
        AccountNo := NewAccountNo();
        Request.Add('no', AccountNo);
        Request.Add('name', 'First account');
        Response := Invoke(Request, '', 1033);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'Hidden is not blocked: ' + GetText(Response, 'error'));
        Assert.IsTrue(MessageInterface.IsEnabled(), 'The first account makes the type visible.');
    end;

    [Test]
    procedure Scenario_56_UnknownDimensionValue_IsRefused_English()
    begin
        VerifyDimensionRefused('globalDimension1Code', 1, false, 1033);
        VerifyDimensionRefused('globalDimension2Code', 2, false, 1033);
    end;

    [Test]
    procedure Scenario_56_UnknownDimensionValue_IsRefused_Icelandic()
    begin
        VerifyDimensionRefused('globalDimension1Code', 1, false, 1039);
        VerifyDimensionRefused('globalDimension2Code', 2, false, 1039);
    end;

    [Test]
    procedure Scenario_56_BlockedDimensionValue_IsRefused()
    begin
        VerifyDimensionRefused('globalDimension1Code', 1, true, 1033);
        VerifyDimensionRefused('globalDimension2Code', 2, true, 1039);
    end;

    [Test]
    procedure Scenario_56_DimensionValue_ValidUnchangedBlockedAndCleared()
    var
        SustainabilityAccount: Record "Sustainability Account";
        DimensionValue: Record "Dimension Value";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        // [GIVEN] An account with an existing value of global dimension 1
        Initialize();
        AccountNo := NewAccountNo();
        CreateDimensionValue(DimensionValue, 1, false);
        Request := NewRequest(AccountNo, CategoryTok, SubcategoryTok);
        Request.Add('globalDimension1Code', DimensionValue.Code);
        Response := Invoke(Request, '', 1033);
        Assert.AreEqual('Success', GetText(Response, 'status'), GetText(Response, 'error'));

        // [WHEN] The value is blocked afterwards and the same request is sent again
        DimensionValue.Blocked := true;
        DimensionValue.Modify();
        Commit();
        Response := Invoke(Request, '', 1033);

        // [THEN] The unchanged stored value stays accepted, and an empty value clears it
        Assert.AreEqual('Success', GetText(Response, 'status'), GetText(Response, 'error'));
        Request.Replace('globalDimension1Code', '');
        Response := Invoke(Request, '', 1039);
        Assert.AreEqual('Success', GetText(Response, 'status'), GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual('', SustainabilityAccount."Global Dimension 1 Code", 'The empty value clears the dimension.');
        SustainabilityAccount.Delete(true);
        DimensionValue.Delete();
        Commit();
    end;

    /// <summary>A Posting account with ledger entries keeps its type: every other type is refused with a next step and nothing is written.</summary>
    [Test]
    procedure Scenario_66_TypeChangeWithEntries_IsRefused_English()
    begin
        VerifyTypeChangeRefused('Heading', 1033, 'has ledger entries', 'Leave accountType out');
        VerifyTypeChangeRefused('total', 1033, 'has ledger entries', 'Leave accountType out');
        VerifyTypeChangeRefused('Begin-Total', 1033, 'has ledger entries', 'Leave accountType out');
        VerifyTypeChangeRefused('End-Total', 1033, 'has ledger entries', 'Leave accountType out');
    end;

    [Test]
    procedure Scenario_66_TypeChangeWithEntries_IsRefused_Icelandic()
    begin
        VerifyTypeChangeRefused('Heading', 1039, 'er með bókaðar færslur', 'Slepptu accountType');
    end;

    /// <summary>The same type and a name-only update still succeed on an account with ledger entries.</summary>
    [Test]
    procedure Scenario_66_SameTypeAndNameOnly_WithEntries_Succeed()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        AccountNo := CreateAccountWithEntry();

        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Posting');
        Response := Invoke(Request, '', 1033);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The stored type may be sent again: ' + GetText(Response, 'error'));

        Clear(Request);
        Request.Add('no', AccountNo);
        Request.Add('name', 'Renamed with entries');
        Response := Invoke(Request, '', 1039);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The name may be changed: ' + GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual('Renamed with entries', SustainabilityAccount.Name, 'The name must be stored.');
        Assert.IsTrue(SustainabilityAccount."Account Type" = SustainabilityAccount."Account Type"::Posting, 'The type must be unchanged.');
        DeleteAccountAndEntries(AccountNo);
    end;

    /// <summary>A Posting account without ledger entries, and a Heading account with entries, change type as before.</summary>
    [Test]
    procedure Scenario_66_TypeChange_StillAllowed()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        Initialize();
        AccountNo := NewAccountNo();
        Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', 1033);
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Heading');
        Response := Invoke(Request, '', 1033);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'No ledger entries, so the type may change: ' + GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.IsTrue(SustainabilityAccount."Account Type" = SustainabilityAccount."Account Type"::Heading, 'Heading must be stored.');

        CreateLedgerEntry(AccountNo);
        Clear(Request);
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Total');
        Response := Invoke(Request, '', 1039);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'Business Central only protects Posting accounts: ' + GetText(Response, 'error'));
        DeleteAccountAndEntries(AccountNo);
    end;

    /// <summary>Under Omit Commit the new refusal leaves the handler like the other refusals of the type: as a raised error, with nothing written.</summary>
    [Test]
    procedure Scenario_66_OmitCommit_BehavesLikeOtherRefusals()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        AccountNo: Code[20];
        VersionBefore: BigInteger;
    begin
        AccountNo := CreateAccountWithEntry();
        SustainabilityAccount.Get(AccountNo);
        VersionBefore := SustainabilityAccount.SystemRowVersion;

        Request.Add('no', AccountNo);
        Request.Add('category', 'X66NOSUCHCATEGORY');
        asserterror InvokeOmitCommit(Request);
        Assert.IsTrue(GetLastErrorText().Contains('X66NOSUCHCATEGORY'), 'The existing refusal is raised: ' + GetLastErrorText());

        Clear(Request);
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Heading');
        asserterror InvokeOmitCommit(Request);
        Assert.IsTrue(GetLastErrorText().Contains('accountType'), 'The new refusal is raised the same way: ' + GetLastErrorText());
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual(VersionBefore, SustainabilityAccount.SystemRowVersion, 'The account must not be written.');
        DeleteAccountAndEntries(AccountNo);
    end;

    /// <summary>A request that an earlier check refuses keeps that refusal.</summary>
    [Test]
    procedure Scenario_66_EarlierCheckAnswersFirst()
    var
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
    begin
        AccountNo := CreateAccountWithEntry();
        Request.Add('no', AccountNo);
        Request.Add('accountType', 'Heading');
        Request.Add('category', 'X66NOSUCHCATEGORY');
        Response := Invoke(Request, '', 1033);
        VerifyRefusal(Response, 'InvalidParameter', 'category');
        DeleteAccountAndEntries(AccountNo);
    end;

    /// <summary>Issue 70: an object, array, number or Boolean in any string parameter is refused before anything is written.</summary>
    [Test]
    procedure Scenario_70_WrongJsonType_IsRefused_English()
    begin
        VerifyWrongTypesRefused(1033, 'The parameter ''%1'' must be a text value (a JSON string).', 'A JSON string.', 'Send ''%1'' as a JSON string, then resend the request. Nothing was changed.');
    end;

    [Test]
    procedure Scenario_70_WrongJsonType_IsRefused_Icelandic()
    begin
        VerifyWrongTypesRefused(1039, 'Færibreytan ''%1'' verður að vera textagildi (JSON-strengur).', 'JSON-strengur.', 'Sendu ''%1'' sem JSON-streng í nýrri beiðni. Engu var breytt.');
    end;

    /// <summary>Omission keeps the stored value; an empty string and null clear it, as before.</summary>
    [Test]
    procedure Scenario_70_OmittedNullAndEmpty_WorkAsBefore()
    begin
        VerifyClearing('""', 1033);
        VerifyClearing('null', 1039);
    end;

    /// <summary>An omitted, null or empty number and an empty or null accountType keep their refusals, and Boolean texts are still accepted.</summary>
    [Test]
    procedure Scenario_70_EarlierRefusalsAndBooleanTexts_AreUnchanged()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        AccountNo: Code[20];
        Value: Text;
        Values: List of [Text];
    begin
        Initialize();
        Values.Add('""');
        Values.Add('null');
        foreach Value in Values do begin
            AccountNo := NewAccountNo();
            Request := NewRequest(AccountNo, CategoryTok, SubcategoryTok);
            SetToken(Request, 'no', Value);
            VerifyRefusal(Invoke(Request, '', 1033), 'MissingParameter', 'no');
            SetToken(Request, 'no', '"' + AccountNo + '"');
            SetToken(Request, 'accountType', Value);
            VerifyRefusal(Invoke(Request, '', 1039), 'InvalidParameter', 'accountType');
            VerifyAccountMissing(AccountNo);
        end;
        Request.Replace('accountType', 'Posting');
        Request.Add('blocked', 'true');
        Request.Add('directPosting', 'false');
        AssertSuccess(Invoke(Request, '', 1033));
        SustainabilityAccount.Get(AccountNo);
        Assert.IsTrue(SustainabilityAccount.Blocked, 'The text "true" blocks the account.');
        Assert.IsFalse(SustainabilityAccount."Direct Posting", 'The text "false" switches direct posting off.');
        SustainabilityAccount.Delete(true);
        Commit();
    end;

    /// <summary>Under Omit Commit the refusal is raised before the first write too.</summary>
    [Test]
    procedure Scenario_70_OmitCommit_IsRefusedBeforeWrite()
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        AccountNo: Code[20];
        AccountCount: Integer;
        KeyName: Text;
    begin
        Initialize();
        AccountCount := SustainabilityAccount.Count();
        Commit();
        foreach KeyName in TextKeys() do begin
            AccountNo := NewAccountNo();
            Request := NewRequest(AccountNo, CategoryTok, SubcategoryTok);
            SetToken(Request, KeyName, '{"a":1}');
            asserterror InvokeOmitCommit(Request);
            Assert.IsTrue(GetLastErrorText().Contains(KeyName), 'The refusal names the parameter: ' + GetLastErrorText());
            VerifyAccountMissing(AccountNo);
        end;
        Assert.AreEqual(AccountCount, SustainabilityAccount.Count(), 'No account may be created.');
    end;

    /// <summary>The help describes the new refusal and what an empty string and null do, in English for every caller.</summary>
    [Test]
    procedure Scenario_70_Help_DescribesTypesAndClearing()
    var
        Contract: Interface "Msg Contract ori";
        Errors: JsonArray;
        Parameters: JsonArray;
        ErrorsText: Text;
        ParametersText: Text;
    begin
        Contract := Enum::"Message Type ori"::"Sustainability.Account.Set";
        Contract.GetErrors(Errors);
        Contract.GetParameters(Parameters);
        Errors.WriteTo(ErrorsText);
        Parameters.WriteTo(ParametersText);
        Assert.IsTrue(ErrorsText.Contains('is an object, an array, a number or a Boolean'), 'The errors describe the wrong types.');
        Assert.IsTrue(ParametersText.Contains('at most 100 characters. An empty string or null clears it.'), 'The name describes clearing.');
        Assert.IsTrue(ParametersText.Contains('A value of global dimension 1; an empty string or null clears it.'), 'Dimension 1 describes clearing.');
        Assert.IsTrue(ParametersText.Contains('A value of global dimension 2; an empty string or null clears it.'), 'Dimension 2 describes clearing.');
    end;

    local procedure VerifyWrongTypesRefused(LanguageId: Integer; ExpectedError: Text; ExpectedText: Text; ExpectedNextStep: Text)
    var
        SustainabilityAccount: Record "Sustainability Account";
        DimensionValue: array[2] of Record "Dimension Value";
        DefaultDimension: Record "Default Dimension";
        Request: JsonObject;
        Response: JsonObject;
        PostingNo: Code[20];
        TotalNo: Code[20];
        NewNo: Code[20];
        Snapshot: Text;
        KeyName: Text;
        Value: Text;
        Subject: Text[250];
        AccountCount: Integer;
        DefaultDimensionCount: Integer;
        WouldCreate: Boolean;
        CaseText: Text;
    begin
        // [GIVEN] A Posting account with every field filled and a Total account with a totaling filter
        CreateFilledAccounts(PostingNo, TotalNo, DimensionValue);
        NewNo := NewAccountNo();
        Snapshot := AccountSnapshot(PostingNo) + AccountSnapshot(TotalNo);
        AccountCount := SustainabilityAccount.Count();
        DefaultDimensionCount := DefaultDimension.Count();

        foreach KeyName in TextKeys() do
            foreach Value in WrongTypes() do
                foreach WouldCreate in BothFixtures() do begin
                    CaseText := StrSubstNo(CaseTok, KeyName, Value, WouldCreate);
                    // [WHEN] One parameter has a wrong type next to changes that would be visible if they were written
                    Clear(Request);
                    Subject := '';
                    if WouldCreate then
                        Request := NewRequest(NewNo, CategoryTok, SubcategoryTok)
                    else begin
                        Request.Add('no', PostingNo);
                        if KeyName = 'totaling' then
                            Request.Replace('no', TotalNo);
                        Request.Add('name', 'Must not be saved');
                        Request.Add('blocked', true);
                    end;
                    SetToken(Request, KeyName, Value);
                    if (KeyName = 'no') and not WouldCreate then
                        // The subject names the account, and the malformed data.no is still refused.
                        Subject := PostingNo;
                    Response := Invoke(Request, Subject, LanguageId);

                    // [THEN] The refusal names the parameter, the value sent, the expected type and the next step
                    VerifyRefusal(Response, 'InvalidParameterFormat', KeyName);
                    Assert.AreEqual(Value, GetText(Response, 'received'), 'received: ' + CaseText);
                    Assert.AreEqual(ExpectedText, GetText(Response, 'expected'), 'expected: ' + CaseText);
                    Assert.AreEqual(StrSubstNo(ExpectedError, KeyName), GetText(Response, 'error'), 'error: ' + CaseText);
                    Assert.AreEqual(StrSubstNo(ExpectedNextStep, KeyName), GetText(Response, 'nextStep'), 'nextStep: ' + CaseText);

                    // [THEN] The stored accounts and default dimensions are the same, and no account was created
                    Assert.AreEqual(Snapshot, AccountSnapshot(PostingNo) + AccountSnapshot(TotalNo), 'Stored values: ' + CaseText);
                    Assert.AreEqual(AccountCount, SustainabilityAccount.Count(), 'Number of accounts: ' + CaseText);
                    Assert.AreEqual(DefaultDimensionCount, DefaultDimension.Count(), 'Number of default dimensions: ' + CaseText);
                    VerifyAccountMissing(NewNo);
                end;

        // [THEN] The same request with valid texts is accepted
        AssertSuccess(Invoke(NewRequest(NewNo, CategoryTok, SubcategoryTok), '', LanguageId));
        SustainabilityAccount.Get(NewNo);
        SustainabilityAccount.Delete(true);
        DeleteFilledAccounts(PostingNo, TotalNo, DimensionValue);
    end;

    local procedure VerifyClearing(EmptyValue: Text; LanguageId: Integer)
    var
        SustainabilityAccount: Record "Sustainability Account";
        DimensionValue: array[2] of Record "Dimension Value";
        DefaultDimension: Record "Default Dimension";
        Request: JsonObject;
        PostingNo: Code[20];
        TotalNo: Code[20];
        Snapshot: Text;
    begin
        CreateFilledAccounts(PostingNo, TotalNo, DimensionValue);
        Snapshot := AccountSnapshot(PostingNo);

        // Nothing but the number: every stored value stays.
        Request.Add('no', PostingNo);
        AssertSuccess(Invoke(Request, '', LanguageId));
        SustainabilityAccount.Get(PostingNo);
        Assert.AreEqual(DimensionValue[1].Code, SustainabilityAccount."Global Dimension 1 Code", 'Omitted dimension 1');
        Assert.AreEqual(DimensionValue[2].Code, SustainabilityAccount."Global Dimension 2 Code", 'Omitted dimension 2');
        Assert.AreEqual('Kept name', SustainabilityAccount.Name, 'Omitted name');
        Assert.AreEqual(SubcategoryTok, SustainabilityAccount.Subcategory, 'Omitted subcategory');
        Assert.AreNotEqual('', Snapshot, 'The account was filled.');

        SetToken(Request, 'name', EmptyValue);
        SetToken(Request, 'globalDimension1Code', EmptyValue);
        SetToken(Request, 'globalDimension2Code', EmptyValue);
        SetToken(Request, 'subcategory', EmptyValue);
        AssertSuccess(Invoke(Request, '', LanguageId));
        SustainabilityAccount.Get(PostingNo);
        Assert.AreEqual('', SustainabilityAccount.Name, 'Cleared name');
        Assert.AreEqual('', SustainabilityAccount."Global Dimension 1 Code", 'Cleared dimension 1');
        Assert.AreEqual('', SustainabilityAccount."Global Dimension 2 Code", 'Cleared dimension 2');
        Assert.AreEqual('', SustainabilityAccount.Subcategory, 'Cleared subcategory');
        Assert.AreEqual(CategoryTok, SustainabilityAccount.Category, 'Omitted category');
        DefaultDimension.SetRange("Table ID", Database::"Sustainability Account");
        DefaultDimension.SetRange("No.", PostingNo);
        DefaultDimension.SetFilter("Dimension Value Code", '<>%1', '');
        Assert.IsTrue(DefaultDimension.IsEmpty(), 'No default dimension value is left.');

        Clear(Request);
        Request.Add('no', PostingNo);
        SetToken(Request, 'category', EmptyValue);
        AssertSuccess(Invoke(Request, '', LanguageId));
        SustainabilityAccount.Get(PostingNo);
        Assert.AreEqual('', SustainabilityAccount.Category, 'Cleared category');

        Clear(Request);
        Request.Add('no', TotalNo);
        SetToken(Request, 'totaling', EmptyValue);
        AssertSuccess(Invoke(Request, '', LanguageId));
        SustainabilityAccount.Get(TotalNo);
        Assert.AreEqual('', SustainabilityAccount.Totaling, 'Cleared totaling');
        DeleteFilledAccounts(PostingNo, TotalNo, DimensionValue);
    end;

    local procedure CreateFilledAccounts(var PostingNo: Code[20]; var TotalNo: Code[20]; var DimensionValue: array[2] of Record "Dimension Value")
    var
        Request: JsonObject;
    begin
        Initialize();
        CreateDimensionValue(DimensionValue[1], 1, false);
        CreateDimensionValue(DimensionValue[2], 2, false);
        PostingNo := NewAccountNo();
        Request := NewRequest(PostingNo, CategoryTok, SubcategoryTok);
        Request.Replace('name', 'Kept name');
        Request.Add('globalDimension1Code', DimensionValue[1].Code);
        Request.Add('globalDimension2Code', DimensionValue[2].Code);
        AssertSuccess(Invoke(Request, '', 1033));
        Clear(Request);
        TotalNo := NewAccountNo();
        Request.Add('no', TotalNo);
        Request.Add('name', 'Kept total');
        Request.Add('accountType', 'Total');
        Request.Add('totaling', '10000..19999');
        AssertSuccess(Invoke(Request, '', 1033));
    end;

    local procedure DeleteFilledAccounts(PostingNo: Code[20]; TotalNo: Code[20]; var DimensionValue: array[2] of Record "Dimension Value")
    var
        SustainabilityAccount: Record "Sustainability Account";
    begin
        SustainabilityAccount.Get(PostingNo);
        SustainabilityAccount.Delete(true);
        SustainabilityAccount.Get(TotalNo);
        SustainabilityAccount.Delete(true);
        DimensionValue[1].Delete();
        DimensionValue[2].Delete();
        Commit();
    end;

    local procedure AccountSnapshot(AccountNo: Code[20]) Snapshot: Text
    var
        SustainabilityAccount: Record "Sustainability Account";
        DefaultDimension: Record "Default Dimension";
    begin
        SustainabilityAccount.Get(AccountNo);
        Snapshot := SustainabilityAccount."No." + '|' + SustainabilityAccount.Name + '|' + Format(SustainabilityAccount."Account Type") + '|' + SustainabilityAccount.Totaling + '|' +
            SustainabilityAccount.Category + '|' + SustainabilityAccount.Subcategory + '|' + Format(SustainabilityAccount.Blocked) + '|' + Format(SustainabilityAccount."Direct Posting") + '|' +
            SustainabilityAccount."Global Dimension 1 Code" + '|' + SustainabilityAccount."Global Dimension 2 Code" + '|' + Format(SustainabilityAccount.SystemRowVersion) + ';';
        DefaultDimension.SetRange("Table ID", Database::"Sustainability Account");
        DefaultDimension.SetRange("No.", AccountNo);
        if DefaultDimension.FindSet() then
            repeat
                Snapshot += DefaultDimension."Dimension Code" + '=' + DefaultDimension."Dimension Value Code" + '|' + Format(DefaultDimension.SystemRowVersion) + ';';
            until DefaultDimension.Next() = 0;
    end;

    local procedure TextKeys() Keys: List of [Text]
    begin
        Keys.Add('no');
        Keys.Add('name');
        Keys.Add('accountType');
        Keys.Add('totaling');
        Keys.Add('category');
        Keys.Add('subcategory');
        Keys.Add('globalDimension1Code');
        Keys.Add('globalDimension2Code');
    end;

    local procedure BothFixtures() Values: List of [Boolean]
    begin
        Values.Add(false);
        Values.Add(true);
    end;

    local procedure WrongTypes() Values: List of [Text]
    begin
        Values.Add('{"a":1}');
        Values.Add('[1]');
        Values.Add('123');
        Values.Add('true');
    end;

    local procedure SetToken(var Request: JsonObject; KeyName: Text; Serialized: Text)
    var
        Token: JsonToken;
    begin
        Token.ReadFrom(Serialized);
        if Request.Contains(KeyName) then
            Request.Replace(KeyName, Token)
        else
            Request.Add(KeyName, Token);
    end;

    local procedure AssertSuccess(Response: JsonObject)
    begin
        Assert.AreEqual('Success', GetText(Response, 'status'), GetText(Response, 'error'));
    end;

    local procedure VerifyDimensionRefused(ParameterName: Text; GlobalDimensionNo: Integer; Blocked: Boolean; LanguageId: Integer)
    var
        SustainabilityAccount: Record "Sustainability Account";
        DefaultDimension: Record "Default Dimension";
        DimensionValue: Record "Dimension Value";
        CreateRequest: JsonObject;
        UpdateRequest: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
        BadCode: Code[20];
        NameBefore: Text;
    begin
        // [GIVEN] A value that does not exist, or one that is blocked
        Initialize();
        AccountNo := NewAccountNo();
        if Blocked then begin
            CreateDimensionValue(DimensionValue, GlobalDimensionNo, true);
            BadCode := DimensionValue.Code;
        end else begin
            BadCode := 'X56NOSUCHVALUE';
            DimensionValue.SetRange(Code, BadCode);
            Assert.IsTrue(DimensionValue.IsEmpty(), 'The test value must not exist.');
        end;
        DefaultDimension.SetRange("Table ID", Database::"Sustainability Account");
        DefaultDimension.SetRange("No.", AccountNo);

        // [WHEN] A new account is set with it
        CreateRequest := NewRequest(AccountNo, CategoryTok, SubcategoryTok);
        CreateRequest.Add(ParameterName, BadCode);
        Response := Invoke(CreateRequest, '', LanguageId);

        // [THEN] InvalidParameter names the request parameter and nothing is created
        VerifyRefusal(Response, 'InvalidParameter', ParameterName);
        Assert.IsTrue(GetText(Response, 'error').Contains(ParameterName), 'error names the parameter: ' + GetText(Response, 'error'));
        Assert.IsTrue(GetText(Response, 'nextStep').Contains(ParameterName), 'nextStep names the parameter: ' + GetText(Response, 'nextStep'));
        VerifyAccountMissing(AccountNo);
        Assert.IsTrue(DefaultDimension.IsEmpty(), 'No default dimension is left.');

        // [WHEN] An existing account is updated with it
        Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', LanguageId);
        SustainabilityAccount.Get(AccountNo);
        NameBefore := SustainabilityAccount.Name;
        UpdateRequest.Add('no', AccountNo);
        UpdateRequest.Add('name', 'Must not be saved');
        UpdateRequest.Add(ParameterName, BadCode);
        Response := Invoke(UpdateRequest, '', LanguageId);

        // [THEN] The refusal leaves the account and its default dimensions unchanged
        VerifyRefusal(Response, 'InvalidParameter', ParameterName);
        Assert.IsTrue(GetText(Response, 'error').Contains(ParameterName), 'error names the parameter: ' + GetText(Response, 'error'));
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual(NameBefore, SustainabilityAccount.Name, 'A refusal leaves nothing changed.');
        Assert.IsTrue(DefaultDimension.IsEmpty(), 'No default dimension is added.');
        SustainabilityAccount.Delete(true);
        if Blocked then
            DimensionValue.Delete();
        Commit();
    end;

    local procedure VerifyTypeChangeRefused(NewType: Text; LanguageId: Integer; ExpectedError: Text; ExpectedNextStep: Text)
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        AccountNo: Code[20];
        VersionBefore: BigInteger;
    begin
        // [GIVEN] A Posting account with a ledger entry
        AccountNo := CreateAccountWithEntry();
        SustainabilityAccount.Get(AccountNo);
        VersionBefore := SustainabilityAccount.SystemRowVersion;

        // [WHEN] Another type is sent together with a new name
        Request.Add('no', AccountNo);
        Request.Add('name', 'Must not be saved');
        Request.Add('accountType', NewType);
        Response := Invoke(Request, '', LanguageId);

        // [THEN] The refusal names the parameter, the value sent and both ways forward
        VerifyRefusal(Response, 'BusinessCentralError', 'accountType');
        Assert.AreEqual(NewType, GetText(Response, 'received'), 'received is the value sent.');
        Assert.AreNotEqual('', GetText(Response, 'expected'), 'expected must be given.');
        Assert.IsTrue(GetText(Response, 'error').Contains(ExpectedError), 'Unexpected error: ' + GetText(Response, 'error'));
        Assert.IsTrue(GetText(Response, 'error').Contains(AccountNo), 'error names the account: ' + GetText(Response, 'error'));
        Assert.IsTrue(GetText(Response, 'error').Contains('accountType'), 'error names the parameter: ' + GetText(Response, 'error'));
        Assert.IsTrue(GetText(Response, 'nextStep').Contains(ExpectedNextStep), 'Unexpected nextStep: ' + GetText(Response, 'nextStep'));
        Assert.IsTrue(GetText(Response, 'nextStep').Contains('(no '), 'nextStep names the new number: ' + GetText(Response, 'nextStep'));

        // [THEN] The stored account is not written
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual(VersionBefore, SustainabilityAccount.SystemRowVersion, 'The account must not be written.');
        Assert.AreNotEqual('Must not be saved', SustainabilityAccount.Name, 'The name must be unchanged.');
        Assert.IsTrue(SustainabilityAccount."Account Type" = SustainabilityAccount."Account Type"::Posting, 'The type must be unchanged.');
        DeleteAccountAndEntries(AccountNo);
    end;

    local procedure InvokeOmitCommit(Request: JsonObject)
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        RequestText: Text;
        ResponseContentType: Text[100];
    begin
        Request.WriteTo(RequestText);
        RequestContent.AddText(RequestText);
        Dispatcher.Execute(Enum::"Message Type ori"::"Sustainability.Account.Set", Enum::"Message Version ori"::"1.0", '', 'XSUST', 'application/json', RequestContent, ResponseContent, ResponseContentType, true);
    end;

    local procedure CreateAccountWithEntry() AccountNo: Code[20]
    var
        Response: JsonObject;
    begin
        Initialize();
        AccountNo := NewAccountNo();
        Response := Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', 1033);
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The account must be created: ' + GetText(Response, 'error'));
        CreateLedgerEntry(AccountNo);
    end;

    local procedure CreateLedgerEntry(AccountNo: Code[20])
    var
        SustainabilityLedgerEntry: Record "Sustainability Ledger Entry";
        LastEntryNo: Integer;
    begin
        if SustainabilityLedgerEntry.FindLast() then
            LastEntryNo := SustainabilityLedgerEntry."Entry No.";
        SustainabilityLedgerEntry.Init();
        SustainabilityLedgerEntry."Entry No." := LastEntryNo + 1;
        SustainabilityLedgerEntry."Account No." := AccountNo;
        SustainabilityLedgerEntry."Posting Date" := WorkDate();
        SustainabilityLedgerEntry.Insert(false);
        Commit();
    end;

    local procedure DeleteAccountAndEntries(AccountNo: Code[20])
    var
        SustainabilityAccount: Record "Sustainability Account";
        SustainabilityLedgerEntry: Record "Sustainability Ledger Entry";
    begin
        SustainabilityLedgerEntry.SetRange("Account No.", AccountNo);
        SustainabilityLedgerEntry.DeleteAll(false);
        SustainabilityAccount.Get(AccountNo);
        SustainabilityAccount.Delete(false);
        Commit();
    end;

    local procedure CreateDimensionValue(var DimensionValue: Record "Dimension Value"; GlobalDimensionNo: Integer; Blocked: Boolean)
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        GeneralLedgerSetup.Get();
        DimensionValue.Init();
        if GlobalDimensionNo = 1 then
            DimensionValue."Dimension Code" := GeneralLedgerSetup."Global Dimension 1 Code"
        else
            DimensionValue."Dimension Code" := GeneralLedgerSetup."Global Dimension 2 Code";
        DimensionValue.Code := CopyStr('X56' + DelChr(Format(CreateGuid()), '=', '{}-'), 1, MaxStrLen(DimensionValue.Code));
        DimensionValue.Blocked := Blocked;
        DimensionValue.Insert(true);
        Commit();
    end;

    local procedure VerifyCreatesAccount(LanguageId: Integer)
    var
        SustainabilityAccount: Record "Sustainability Account";
        Response: JsonObject;
        Account: JsonObject;
        Token: JsonToken;
        AccountNo: Code[20];
    begin
        // [GIVEN] A category with a subcategory
        Initialize();
        AccountNo := NewAccountNo();

        // [WHEN] A new account is set with both
        Response := Invoke(NewRequest(AccountNo, CategoryTok, SubcategoryTok), '', LanguageId);

        // [THEN] It is created through Validate and returned as stored
        Assert.AreEqual('Success', GetText(Response, 'status'), 'The call must succeed: ' + GetText(Response, 'error'));
        Assert.IsTrue(GetBool(Response, 'created'), 'A new number creates the account.');
        SustainabilityAccount.Get(AccountNo);
        Assert.AreEqual(CategoryTok, SustainabilityAccount.Category, 'The category must be stored.');
        Assert.AreEqual(SubcategoryTok, SustainabilityAccount.Subcategory, 'The subcategory must be stored.');
        Assert.IsTrue(SustainabilityAccount."Direct Posting", 'Business Central''s default for a posting account must hold.');
        Response.Get('account', Token);
        Account := Token.AsObject();
        Assert.AreEqual(Format(AccountNo), GetText(Account, 'no'), 'The response must carry the account number.');
        Assert.AreEqual('Posting', GetText(Account, 'accountType'), 'The account type is a stable token in every language.');
        Assert.AreEqual(SubcategoryTok, GetText(Account, 'subcategory'), 'The response must carry the subcategory.');
        Assert.AreEqual('', GetText(Account, 'emissionScope'), 'A category without a scope answers an empty emissionScope.');
    end;

    local procedure VerifyMissingNo(LanguageId: Integer; ExpectedText: Text)
    var
        SustainabilityAccount: Record "Sustainability Account";
        Request: JsonObject;
        Response: JsonObject;
        CountBefore: Integer;
    begin
        // [GIVEN] A request without a number and without a subject
        Initialize();
        CountBefore := SustainabilityAccount.Count();
        Request.Add('name', 'No number');

        // [WHEN] It is sent
        Response := Invoke(Request, '', LanguageId);

        // [THEN] MissingParameter is refused in the caller's language and nothing is written
        VerifyRefusal(Response, 'MissingParameter', 'no');
        Assert.IsTrue(GetText(Response, 'error').Contains(ExpectedText), 'Unexpected refusal text: ' + GetText(Response, 'error'));
        Assert.AreEqual(CountBefore, SustainabilityAccount.Count(), 'A refusal leaves nothing changed.');
    end;

    local procedure VerifyRefusal(Response: JsonObject; ExpectedCode: Text; ExpectedParameter: Text)
    begin
        Assert.AreEqual('Error', GetText(Response, 'status'), 'A refusal must answer status Error.');
        Assert.AreEqual(ExpectedCode, GetText(Response, 'code'), 'Unexpected error code: ' + GetText(Response, 'error'));
        Assert.AreEqual(ExpectedParameter, GetText(Response, 'parameter'), 'The refusal must name the parameter.');
        Assert.AreNotEqual('', GetText(Response, 'error'), 'The refusal must carry a message.');
    end;

    local procedure VerifyAccountMissing(AccountNo: Code[20])
    var
        SustainabilityAccount: Record "Sustainability Account";
    begin
        Assert.IsFalse(SustainabilityAccount.Get(AccountNo), 'A refused or failed call must not create the account.');
    end;

    local procedure Initialize()
    var
        SustainAccountSubcategory: Record "Sustain. Account Subcategory";
    begin
        CreateCategory(CategoryTok);
        CreateCategory(OtherCategoryTok);
        if not SustainAccountSubcategory.Get(CategoryTok, SubcategoryTok) then begin
            SustainAccountSubcategory.Init();
            SustainAccountSubcategory."Category Code" := CategoryTok;
            SustainAccountSubcategory.Code := SubcategoryTok;
            SustainAccountSubcategory.Insert();
        end;
        if not SustainAccountSubcategory.Get(OtherCategoryTok, OtherSubcategoryTok) then begin
            SustainAccountSubcategory.Init();
            SustainAccountSubcategory."Category Code" := OtherCategoryTok;
            SustainAccountSubcategory.Code := OtherSubcategoryTok;
            SustainAccountSubcategory.Insert();
        end;
    end;

    local procedure CreateCategory(CategoryCode: Code[20])
    var
        SustainAccountCategory: Record "Sustain. Account Category";
    begin
        if SustainAccountCategory.Get(CategoryCode) then
            exit;
        SustainAccountCategory.Init();
        SustainAccountCategory.Code := CategoryCode;
        SustainAccountCategory.Description := 'Test category';
        SustainAccountCategory.Insert();
    end;

    local procedure CreateJournalLine(AccountNo: Code[20]) BatchName: Code[10]
    var
        SustainabilityJnlTemplate: Record "Sustainability Jnl. Template";
        SustainabilityJnlBatch: Record "Sustainability Jnl. Batch";
        SustainabilityJnlLine: Record "Sustainability Jnl. Line";
    begin
        BatchName := CopyStr('B' + DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10);
        if not SustainabilityJnlTemplate.Get('TSTTMPL') then begin
            SustainabilityJnlTemplate.Init();
            SustainabilityJnlTemplate.Name := 'TSTTMPL';
            SustainabilityJnlTemplate.Insert();
        end;
        SustainabilityJnlBatch.Init();
        SustainabilityJnlBatch."Journal Template Name" := 'TSTTMPL';
        SustainabilityJnlBatch.Name := BatchName;
        SustainabilityJnlBatch.Insert();
        SustainabilityJnlLine.Init();
        SustainabilityJnlLine."Journal Template Name" := 'TSTTMPL';
        SustainabilityJnlLine."Journal Batch Name" := BatchName;
        SustainabilityJnlLine."Line No." := 10000;
        SustainabilityJnlLine."Account No." := AccountNo;
        SustainabilityJnlLine.Insert();
    end;

    local procedure NewAccountNo(): Code[20]
    begin
        exit(CopyStr('T' + DelChr(Format(CreateGuid()), '=', '{}-'), 1, 20));
    end;

    local procedure NewRequest(AccountNo: Code[20]; CategoryCode: Text; SubcategoryCode: Text) Request: JsonObject
    begin
        Request.Add('no', AccountNo);
        Request.Add('name', 'Test account ' + AccountNo);
        Request.Add('category', CategoryCode);
        if SubcategoryCode <> '' then
            Request.Add('subcategory', SubcategoryCode);
    end;

    /// <summary>Runs Sustainability.Account.Set through the public dispatcher in the given language.</summary>
    procedure Invoke(Request: JsonObject; Subject: Text[250]; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        RequestText: Text;
        ResponseText: Text;
        ResponseContentType: Text[100];
        MessageId: Guid;
        EmptyTaskId: Guid;
        ResponseTime: Duration;
    begin
        Request.WriteTo(RequestText);
        RequestContent.AddText(RequestText);
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Sustainability.Account.Set", Enum::"Message Version ori"::"1.0", Subject, 'XSUST', 'application/json',
            RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Assert.IsTrue(Response.ReadFrom(ResponseText), 'The dispatcher must return JSON: ' + ResponseText);
    end;

    local procedure GetText(Json: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
    begin
        if not Json.Get(PropertyName, Token) then
            exit('');
        if not Token.IsValue() then
            exit('');
        if Token.AsValue().IsNull() then
            exit('');
        exit(Token.AsValue().AsText());
    end;

    local procedure GetBool(Json: JsonObject; PropertyName: Text): Boolean
    var
        Token: JsonToken;
    begin
        if not Json.Get(PropertyName, Token) then
            exit(false);
        exit(Token.AsValue().AsBoolean());
    end;
}
