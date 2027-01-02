namespace Origo.Bifrost.Sustainability.Test;

using Microsoft.Foundation.Address;
using Microsoft.Sustainability.Ledger;
using Microsoft.Sustainability.Scorecard;
using Microsoft.Sustainability.Setup;
using Origo.Bifrost;
using System.Security.User;
using System.TestLibraries.Utilities;

/// <summary>Issue 6: Sustainability.Goal.Set creates and updates scorecards and goals through the public dispatcher.</summary>
codeunit 98035 "Sust Goal Set Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    /// <summary>A new scorecard with one main goal is created with the standard rules and nothing is posted.</summary>
    [Test]
    procedure Scenario_AC03_NewScorecardAndGoal_Created()
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        LedgerEntry: Record "Sustainability Ledger Entry";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
        LedgerCount: Integer;
    begin
        // Story #6, AC03/AC06 | Time: fixed dates | Risk: owned fixture deleted before asserts
        Initialize(ScorecardNo, OwnerId);
        LedgerCount := LedgerEntry.Count();
        Response := Invoke(FullRequest(ScorecardNo, OwnerId, true), 0);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.IsTrue(Scorecard.Get(ScorecardNo), 'The scorecard must be created.');
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.AreEqual(1, Goal.Count(), 'One goal must be created.');
        Goal.FindFirst();
        Assert.AreEqual('Cut CO2', Goal.Name, 'Goal name');
        Assert.AreEqual(OwnerId, Goal.Owner, 'Goal owner');
        Assert.AreEqual(500, Goal."Target Value for CO2", 'CO2 target');
        Assert.AreEqual(12.5, Goal."Target Value for Water Int.", 'Water intensity target');
        Assert.AreEqual(DMY2Date(1, 1, 2030), Goal."Start Date", 'Start date');
        Assert.AreEqual(DMY2Date(31, 12, 2024), Goal."Baseline End Date", 'Baseline end date');
        Assert.IsTrue(Goal."Main Goal", 'Main goal');
        Assert.AreEqual(OwnerId, Scorecard.Owner, 'Scorecard owner');
        Assert.AreEqual(LedgerCount, LedgerEntry.Count(), 'Goal.Set must not post sustainability ledger entries.');
        Assert.IsTrue(Serialize(Response).Contains('"goals":[{"no":"G-CO2"'), Serialize(Response));
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>The same request again (here in Icelandic) succeeds and changes nothing, also for the main goal.</summary>
    [Test]
    procedure Scenario_AC03_Icelandic_SecondCall_IsIdempotent()
    var
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
        RequestText: Text;
        MainGoal: Boolean;
    begin
        // Story #6, AC03/AC-L | Time: fixed dates | Risk: owned fixture deleted before asserts
        Initialize(ScorecardNo, OwnerId);
        RequestText := FullRequest(ScorecardNo, OwnerId, true);
        Response := Invoke(RequestText, 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        MainGoal := Goal."Main Goal";
        Response := Invoke(RequestText, 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.AreEqual(1, Goal.Count(), 'A second call must update the same goal, not add one.');
        Goal.FindFirst();
        Assert.AreEqual(MainGoal, Goal."Main Goal", 'The main goal flag must not change on a repeated call.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A goal that is not listed is left as it is when another goal is updated.</summary>
    [Test]
    procedure Scenario_AC03_UnlistedGoal_IsUnchanged()
    var
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        // Story #6, AC03 | Time: fixed dates | Risk: owned fixture deleted before asserts
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(FullRequest(ScorecardNo, OwnerId, false), 0);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G-CH4","name":"Methane","targetCH4":7}]}', ScorecardNo), 0);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.AreEqual(2, Goal.Count(), 'The second goal is added.');
        Goal.SetRange("No.", 'G-CO2');
        Goal.FindFirst();
        Assert.AreEqual(500, Goal."Target Value for CO2", 'The goal that is not listed keeps its target.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A missing scorecardNo is refused with MissingParameter in English and Icelandic.</summary>
    [Test]
    procedure Scenario_AC04_MissingScorecardNo_Refused()
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardCount: Integer;
    begin
        // Story #6, AC04/AC-L | Time: no date-dependent inputs | Risk: read-only refusal
        EnsureSetup();
        ScorecardCount := Scorecard.Count();
        Response := Invoke('{"name":"No number"}', 0);
        AssertRefusal(Response, 'MissingParameter');
        Response := Invoke('{"name":"No number"}', 1039);
        AssertRefusal(Response, 'MissingParameter');
        Assert.IsTrue(Response.GetText('error').Contains('Engu var breytt'), 'The refusal must be translated: ' + Serialize(Response));
        Assert.AreEqual(ScorecardCount, Scorecard.Count(), 'A refusal must not create a scorecard.');
    end;

    /// <summary>An end date before the start date is refused as an invalid period and nothing is written.</summary>
    [Test]
    procedure Scenario_AC04_EndBeforeStart_Refused()
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        // Story #6, AC04 | Time: fixed dates | Risk: refusal leaves no data
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","baselineStartDate":"2024-01-01","baselineEndDate":"2024-12-31","startDate":"2030-12-31","endDate":"2030-01-01"}]}', ScorecardNo), 0);
        AssertRefusal(Response, 'InvalidParameter');
        Assert.IsTrue(Response.GetText('error').StartsWith('InvalidPeriod'), Serialize(Response));
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A baseline period after the goal period is refused as an invalid period.</summary>
    [Test]
    procedure Scenario_AC04_BaselineAfterGoal_Refused()
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        // Story #6, AC04 | Time: fixed dates | Risk: refusal leaves no data
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","baselineStartDate":"2031-01-01","baselineEndDate":"2031-12-31","startDate":"2030-01-01","endDate":"2030-12-31"}]}', ScorecardNo), 1039);
        AssertRefusal(Response, 'InvalidParameter');
        Assert.IsTrue(Response.GetText('error').StartsWith('InvalidPeriod'), Serialize(Response));
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>An unknown owner is refused with the Business Central message and the scorecard insert is rolled back.</summary>
    [Test]
    procedure Scenario_AC04_UnknownOwner_RolledBack()
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        // Story #6, AC04 | Time: no date-dependent inputs | Risk: refusal leaves no partial data
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"Owner test","owner":"NOSUCHUSER-%2"}', ScorecardNo, CopyStr(ScorecardNo, 3, 8)), 0);
        AssertRefusal(Response, 'BusinessCentralError');
        Assert.AreNotEqual('', Response.GetText('error'), 'The Business Central message must be returned.');
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'The scorecard insert must be rolled back.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>Unknown keys at the top level and inside a goal are refused before anything is written.</summary>
    [Test]
    procedure Scenario_AC05_UnknownKeys_Refused()
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        // Story #6, AC05 | Time: no date-dependent inputs | Risk: refusal leaves no data
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","nmae":"Typo"}', ScorecardNo), 0);
        AssertRefusal(Response, 'UnknownParameter');
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","targetC02":1}]}', ScorecardNo), 0);
        AssertRefusal(Response, 'UnknownParameter');
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A start date without baseline dates is MissingParameter on the first blank baseline date, and nothing is created.</summary>
    [Test]
    procedure Scenario_56_MissingBaselineDates_Refused()
    begin
        VerifyMissingDate('"startDate":"2030-01-01","endDate":"2030-12-31"', 'baselineStartDate', 'baselineEndDate', 1033);
        VerifyMissingDate('"startDate":"2030-01-01","endDate":"2030-12-31"', 'baselineStartDate', 'baselineEndDate', 1039);
        VerifyMissingDate('"startDate":"2030-01-01","baselineStartDate":"2024-01-01"', 'baselineEndDate', 'baselineEndDate', 1033);
        VerifyMissingDate('"startDate":"2030-01-01","baselineStartDate":"","baselineEndDate":"2024-12-31"', 'baselineStartDate', 'baselineEndDate', 1039);
        VerifyMissingDate('"startDate":"2030-01-01","baselineStartDate":"2024-01-01","baselineEndDate":null', 'baselineEndDate', 'baselineEndDate', 1033);
    end;

    /// <summary>An end date without a start date is MissingParameter on startDate.</summary>
    [Test]
    procedure Scenario_56_EndDateWithoutStartDate_Refused()
    begin
        VerifyMissingDate('"endDate":"2030-12-31"', 'startDate', 'startDate', 1033);
        VerifyMissingDate('"endDate":"2030-12-31","startDate":null,"baselineStartDate":"2024-01-01","baselineEndDate":"2024-12-31"', 'startDate', 'startDate', 1039);
    end;

    /// <summary>The path follows the goal's position; a later invalid goal leaves no scorecard change and no earlier goal.</summary>
    [Test]
    procedure Scenario_56_LaterGoalRefused_WholeRequestRolledBack()
    begin
        VerifyLaterGoalRefused('"startDate":"2030-01-01"', 'MissingParameter', 'goals[1].baselineStartDate', 1033);
        VerifyLaterGoalRefused('"startDate":"2030-01-01"', 'MissingParameter', 'goals[1].baselineStartDate', 1039);
        VerifyLaterGoalRefused('"countryRegionCode":"X56NONE"', 'InvalidParameter', 'goals[1].countryRegionCode', 1033);
        VerifyLaterGoalRefused('"countryRegionCode":"X56NONE"', 'InvalidParameter', 'goals[1].countryRegionCode', 1039);
    end;

    /// <summary>An existing country/region is accepted and an empty code clears it.</summary>
    [Test]
    procedure Scenario_56_ExistingAndEmptyCountry_Accepted()
    var
        CountryRegion: Record "Country/Region";
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        CountryRegion.FindFirst();
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","countryRegionCode":"%2"}]}', ScorecardNo, CountryRegion.Code), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        Assert.AreEqual(CountryRegion.Code, Goal."Country/Region Code", 'Country code');
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","countryRegionCode":""}]}', ScorecardNo), 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.FindFirst();
        Assert.AreEqual('', Goal."Country/Region Code", 'Cleared country code');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>Clearing a required baseline date of a stored goal is refused without writes; clearing all four dates is allowed.</summary>
    [Test]
    procedure Scenario_56_ClearingDatesOnStoredGoal()
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(FullRequest(ScorecardNo, OwnerId, false), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"Must not be saved","goals":[{"no":"G-CO2","targetCO2":1,"baselineStartDate":null}]}', ScorecardNo), 1033);
        AssertRefusal(Response, 'MissingParameter');
        Assert.AreEqual('goals[0].baselineStartDate', Response.GetText('parameter'), Serialize(Response));
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual('Net zero test', Scorecard.Name, 'The scorecard is unchanged.');
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        Assert.AreEqual(500, Goal."Target Value for CO2", 'The target is unchanged.');
        Assert.AreEqual(DMY2Date(1, 1, 2024), Goal."Baseline Start Date", 'The baseline is unchanged.');
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G-CO2","startDate":"","endDate":"","baselineStartDate":"","baselineEndDate":""}]}', ScorecardNo), 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.FindFirst();
        Assert.AreEqual(0D, Goal."Start Date", 'Cleared start date');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A target-only update of a goal with a start date and no baseline dates still succeeds.</summary>
    [Test]
    procedure Scenario_56_TargetOnlyUpdate_OfOlderGoal_Succeeds()
    var
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1"}]}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        Goal."Start Date" := DMY2Date(1, 1, 2030);
        Goal.Modify();
        Commit();
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","targetCO2":42}]}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.FindFirst();
        Assert.AreEqual(42, Goal."Target Value for CO2", 'Target');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>Dates of an earlier entry for the same goal count: the same goal twice in one request still succeeds.</summary>
    [Test]
    procedure Scenario_56_SameGoalTwice_Succeeds()
    var
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","baselineStartDate":"2024-01-01","baselineEndDate":"2024-12-31"},{"no":"g1","startDate":"2030-01-01","endDate":"2030-12-31"}]}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.AreEqual(1, Goal.Count(), 'One goal');
        Goal.FindFirst();
        Assert.AreEqual(DMY2Date(1, 1, 2030), Goal."Start Date", 'Start date');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>The goal number is a Code value: entries that differ only in case and surrounding spaces are one goal.</summary>
    [Test]
    procedure Scenario_56_SameGoalWithSpaces_Succeeds()
    var
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1","baselineStartDate":"2024-01-01","baselineEndDate":"2024-12-31"},{"no":" g1 ","startDate":"2030-01-01","endDate":"2030-12-31"}]}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.AreEqual(1, Goal.Count(), 'One goal');
        Goal.FindFirst();
        Assert.AreEqual(DMY2Date(1, 1, 2024), Goal."Baseline Start Date", 'Baseline start date');
        Assert.AreEqual(DMY2Date(31, 12, 2024), Goal."Baseline End Date", 'Baseline end date');
        Assert.AreEqual(DMY2Date(1, 1, 2030), Goal."Start Date", 'Start date');
        Assert.AreEqual(DMY2Date(31, 12, 2030), Goal."End Date", 'End date');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>An unknown owner, a user without the mark and filter characters get one structured refusal, on the scorecard and on a goal.</summary>
    [Test]
    procedure Scenario_66_OwnerNotAllowed_Refused_English()
    begin
        VerifyOwnerRefused('X66ABSENT', 1033, 'is not a User Setup user marked', 'an existing User Setup user');
        VerifyOwnerRefused('*', 1033, 'is not a User Setup user marked', 'an existing User Setup user');
        VerifyOwnerRefused('', 1033, 'is not a User Setup user marked', 'an existing User Setup user');
    end;

    [Test]
    procedure Scenario_66_OwnerNotAllowed_Refused_Icelandic()
    begin
        VerifyOwnerRefused('X66ABSENT', 1039, 'er ekki í notandauppsetningu', 'notandakenni');
        VerifyOwnerRefused('', 1039, 'er ekki í notandauppsetningu', 'notandakenni');
    end;

    /// <summary>A marked owner is accepted in any letter case, and an empty owner clears the field, on the scorecard and on a goal.</summary>
    [Test]
    procedure Scenario_66_MarkedAndEmptyOwner_Accepted()
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","owner":"%2","goals":[{"no":"G1","owner":"%2"}]}', ScorecardNo, LowerCase(OwnerId)), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual(OwnerId, Scorecard.Owner, 'Scorecard owner');
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        Assert.AreEqual(OwnerId, Goal.Owner, 'Goal owner');

        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","owner":"","goals":[{"no":"G1","owner":""}]}', ScorecardNo), 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual('', Scorecard.Owner, 'Cleared scorecard owner');
        Goal.FindFirst();
        Assert.AreEqual('', Goal.Owner, 'Cleared goal owner');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>A stored owner who lost the mark: Business Central refuses the same value again, so the check does too; a request without owner succeeds.</summary>
    [Test]
    procedure Scenario_66_StoredOwnerWithoutMark()
    var
        Scorecard: Record "Sustainability Scorecard";
        UserSetup: Record "User Setup";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","owner":"%2"}', ScorecardNo, OwnerId), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        UserSetup.Get(OwnerId);
        UserSetup."Sustainability Manager" := false;
        UserSetup.Modify();
        Commit();

        Scorecard.Get(ScorecardNo);
        asserterror Scorecard.Validate(Owner, Scorecard.Owner);
        Assert.AreNotEqual('', GetLastErrorText(), 'Business Central itself refuses the unchanged owner.');

        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","owner":"%2"}', ScorecardNo, OwnerId), 1033);
        AssertRefusal(Response, 'BusinessCentralError');
        Assert.AreEqual('owner', Response.GetText('parameter'), Serialize(Response));
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"Renamed"}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>The owner check comes last, so a request that another check refuses keeps that refusal.</summary>
    [Test]
    procedure Scenario_66_EarlierCheckAnswersFirst()
    var
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","owner":"X66ABSENT","goals":[{"no":"G1","countryRegionCode":"X56NONE"}]}', ScorecardNo), 1033);
        AssertRefusal(Response, 'InvalidParameter');
        Assert.AreEqual('goals[0].countryRegionCode', Response.GetText('parameter'), Serialize(Response));
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>Issue 70: an object, array, number or Boolean in scorecardNo, name or owner is refused before anything is written.</summary>
    [Test]
    procedure Scenario_70_WrongJsonType_Refused_English()
    begin
        VerifyWrongTypesRefused(1033, 'The value of %1 must be a text value (a JSON string). Nothing was changed.', 'a JSON string', 'Send %1 as a JSON string, then resend the request.');
    end;

    [Test]
    procedure Scenario_70_WrongJsonType_Refused_Icelandic()
    begin
        VerifyWrongTypesRefused(1039, 'Gildið í %1 verður að vera textagildi (JSON-strengur). Engu var breytt.', 'JSON-strengur', 'Sendu %1 sem JSON-streng í nýrri beiðni.');
    end;

    /// <summary>Null, empty and overlong values keep their answers, an empty string clears, and goals[i] still reads a number or Boolean as text.</summary>
    [Test]
    procedure Scenario_70_OtherValues_WorkAsBefore()
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
        KeyName: Text;
        Value: Text;
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"Kept","owner":"%2","goals":[{"no":5,"name":true}]}', ScorecardNo, OwnerId), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.FindFirst();
        Assert.AreEqual('5', Goal."No.", 'A number in goals[i].no is read as before.');
        Assert.AreEqual('TRUE', UpperCase(Goal.Name), 'A Boolean in goals[i].name is read as before.');

        // Omitted: both values stay. Null: refused as before.
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1"}', ScorecardNo), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        foreach KeyName in 'name,owner'.Split(',') do begin
            Response := Invoke(StrSubstNo('{"scorecardNo":"%1","%2":null}', ScorecardNo, KeyName), 1033);
            AssertRefusal(Response, 'InvalidParameter');
            Assert.AreEqual(KeyName, Response.GetText('parameter'), Serialize(Response));
            Assert.AreEqual('The value of ' + KeyName + ' is not valid. Nothing was changed.', Response.GetText('error'), 'The refusal of null is unchanged.');
        end;
        foreach Value in 'null,"","123456789012345678901"'.Split(',') do begin
            Response := Invoke('{"scorecardNo":' + Value + ',"name":"X"}', 1039);
            AssertRefusal(Response, 'MissingParameter');
            Assert.AreEqual('scorecardNo', Response.GetText('parameter'), Serialize(Response));
        end;
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual('Kept', Scorecard.Name, 'The stored name stays.');
        Assert.AreEqual(OwnerId, Scorecard.Owner, 'The stored owner stays.');

        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"","owner":""}', ScorecardNo), 1039);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual('', Scorecard.Name, 'An empty string clears the name.');
        Assert.AreEqual('', Scorecard.Owner, 'An empty string clears the owner.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    local procedure VerifyWrongTypesRefused(LanguageId: Integer; ExpectedError: Text; ExpectedText: Text; ExpectedNextStep: Text)
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        Request: JsonObject;
        Response: JsonObject;
        ScorecardNo: Code[20];
        NewNo: Code[20];
        OwnerId: Code[50];
        KeyName: Text;
        Value: Text;
        Mode: Text;
        Snapshot: Text;
        CaseText: Text;
        ScorecardCount: Integer;
        GoalCount: Integer;
    begin
        // [GIVEN] A stored scorecard with a goal, and the number of a scorecard that does not exist
        Initialize(ScorecardNo, OwnerId);
        NewNo := CopyStr('N' + ScorecardNo, 1, MaxStrLen(NewNo));
        Response := Invoke(FullRequest(ScorecardNo, OwnerId, false), 1033);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Snapshot := ScorecardSnapshot(ScorecardNo);
        ScorecardCount := Scorecard.Count();
        GoalCount := Goal.Count();

        foreach KeyName in 'scorecardNo,name,owner'.Split(',') do
            foreach Value in WrongTypes() do
                foreach Mode in 'update,create,omitCommit'.Split(',') do begin
                    CaseText := KeyName + ' = ' + Value + ', ' + Mode;
                    // [WHEN] One key has a wrong type next to a changed name, owner and goal target
                    Request.ReadFrom(FullRequest(ScorecardNo, OwnerId, false).Replace('500', '777'));
                    Request.Replace('name', 'Must not be saved');
                    Request.Replace('owner', '');
                    if Mode <> 'update' then
                        Request.Replace('scorecardNo', NewNo);
                    SetToken(Request, KeyName, Value);
                    if Mode = 'omitCommit' then
                        Response := InvokeOmitCommit(Serialize(Request))
                    else
                        Response := Invoke(Serialize(Request), LanguageId);

                    // [THEN] The refusal names the key, the value sent, the expected type and the next step
                    AssertRefusal(Response, 'InvalidParameter');
                    Assert.AreEqual(KeyName, Response.GetText('parameter'), 'parameter: ' + CaseText);
                    Assert.AreEqual(Value, Response.GetText('received'), 'received: ' + CaseText);
                    if Mode <> 'omitCommit' then begin
                        Assert.AreEqual(ExpectedText, Response.GetText('expected'), 'expected: ' + CaseText);
                        Assert.AreEqual(StrSubstNo(ExpectedError, KeyName), Response.GetText('error'), 'error: ' + CaseText);
                        Assert.AreEqual(StrSubstNo(ExpectedNextStep, KeyName), Response.GetText('nextStep'), 'nextStep: ' + CaseText);
                    end;

                    // [THEN] The stored rows are the same and nothing was created
                    Assert.AreEqual(Snapshot, ScorecardSnapshot(ScorecardNo), 'Stored values: ' + CaseText);
                    Assert.AreEqual(ScorecardCount, Scorecard.Count(), 'Number of scorecards: ' + CaseText);
                    Assert.AreEqual(GoalCount, Goal.Count(), 'Number of goals: ' + CaseText);
                end;
        Cleanup(ScorecardNo, OwnerId);
    end;

    local procedure ScorecardSnapshot(ScorecardNo: Code[20]) Snapshot: Text
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
    begin
        Scorecard.Get(ScorecardNo);
        Snapshot := Scorecard.Name + '|' + Scorecard.Owner + '|' + Format(Scorecard.SystemRowVersion) + ';';
        Goal.SetRange("Scorecard No.", ScorecardNo);
        if Goal.FindSet() then
            repeat
                Snapshot += Goal."No." + '|' + Goal.Name + '|' + Goal.Owner + '|' + Format(Goal."Target Value for CO2", 0, 9) + '|' + Format(Goal.SystemRowVersion) + ';';
            until Goal.Next() = 0;
    end;

    local procedure InvokeOmitCommit(RequestText: Text) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseContentType: Text[100];
        ResponseText: Text;
    begin
        RequestContent.AddText(RequestText);
        Dispatcher.Execute(Enum::"Message Type ori"::"Sustainability.Goal.Set", Enum::"Message Version ori"::"1.0", '', 'issue70-tests', 'application/json', RequestContent, ResponseContent, ResponseContentType, true);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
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

    local procedure VerifyMissingDate(DateProperties: Text; ExpectedKey: Text; NextStepKey: Text; LanguageId: Integer)
    var
        Scorecard: Record "Sustainability Scorecard";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
    begin
        Initialize(ScorecardNo, OwnerId);
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","goals":[{"no":"G1",%2}]}', ScorecardNo, DateProperties), LanguageId);
        AssertRefusal(Response, 'MissingParameter');
        Assert.AreEqual('goals[0].' + ExpectedKey, Response.GetText('parameter'), Serialize(Response));
        Assert.IsTrue(Response.GetText('error').Contains('goals[0].' + ExpectedKey), Serialize(Response));
        Assert.IsTrue(Response.GetText('nextStep').Contains(NextStepKey), Serialize(Response));
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    /// <summary>BadOwner empty: uses a User Setup user without the Sustainability Manager mark.</summary>
    local procedure VerifyOwnerRefused(BadOwner: Text; LanguageId: Integer; ExpectedError: Text; ExpectedNextStep: Text)
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        UserSetup: Record "User Setup";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
        ScorecardVersion: BigInteger;
        GoalVersion: BigInteger;
        RequestText: Text;
        ParameterPath: Text;
        ParameterPaths: List of [Text];
    begin
        Initialize(ScorecardNo, OwnerId);
        if BadOwner = '' then begin
            UserSetup.Get(OwnerId);
            UserSetup."Sustainability Manager" := false;
            UserSetup.Modify();
            Commit();
            BadOwner := OwnerId;
        end;
        Goal.SetRange("Scorecard No.", ScorecardNo);
        ParameterPaths.Add('owner');
        ParameterPaths.Add('goals[1].owner');

        // Create: neither the scorecard nor the valid first goal is stored.
        foreach ParameterPath in ParameterPaths do begin
            AssertOwnerRefusal(Invoke(OwnerRequest(ScorecardNo, ParameterPath, BadOwner), LanguageId), ParameterPath, BadOwner, ExpectedError, ExpectedNextStep);
            Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
            Assert.IsTrue(Goal.IsEmpty(), 'A refusal must not create a goal.');
        end;

        // Update: the stored scorecard and goal are not written.
        RequestText := StrSubstNo('{"scorecardNo":"%1","name":"Original","goals":[{"no":"G1","targetCO2":5}]}', ScorecardNo);
        Response := Invoke(RequestText, LanguageId);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Scorecard.Get(ScorecardNo);
        ScorecardVersion := Scorecard.SystemRowVersion;
        Goal.FindFirst();
        GoalVersion := Goal.SystemRowVersion;
        foreach ParameterPath in ParameterPaths do begin
            AssertOwnerRefusal(Invoke(OwnerRequest(ScorecardNo, ParameterPath, BadOwner), LanguageId), ParameterPath, BadOwner, ExpectedError, ExpectedNextStep);
            Scorecard.Get(ScorecardNo);
            Assert.AreEqual(ScorecardVersion, Scorecard.SystemRowVersion, 'The scorecard must not be written.');
            Assert.AreEqual(1, Goal.Count(), 'No goal is added.');
            Goal.FindFirst();
            Assert.AreEqual(GoalVersion, Goal.SystemRowVersion, 'The first goal must not be written.');
        end;
        Cleanup(ScorecardNo, OwnerId);
    end;

    local procedure OwnerRequest(ScorecardNo: Code[20]; ParameterPath: Text; BadOwner: Text): Text
    begin
        if ParameterPath = 'owner' then
            exit(StrSubstNo('{"scorecardNo":"%1","name":"Changed","owner":"%2","goals":[{"no":"G1","targetCO2":9},{"no":"G2"}]}', ScorecardNo, BadOwner));
        exit(StrSubstNo('{"scorecardNo":"%1","name":"Changed","goals":[{"no":"G1","targetCO2":9},{"no":"G2","owner":"%2"}]}', ScorecardNo, BadOwner));
    end;

    local procedure AssertOwnerRefusal(Response: JsonObject; ParameterPath: Text; BadOwner: Text; ExpectedError: Text; ExpectedNextStep: Text)
    begin
        AssertRefusal(Response, 'BusinessCentralError');
        Assert.AreEqual(ParameterPath, Response.GetText('parameter'), Serialize(Response));
        Assert.AreEqual(BadOwner, Response.GetText('received'), Serialize(Response));
        Assert.AreNotEqual('', Response.GetText('expected'), Serialize(Response));
        Assert.IsTrue(Response.GetText('error').Contains(ExpectedError), Serialize(Response));
        Assert.IsTrue(Response.GetText('error').Contains('''' + BadOwner + ''''), Serialize(Response));
        Assert.IsTrue(Response.GetText('error').Contains(ParameterPath), Serialize(Response));
        Assert.IsTrue(Response.GetText('nextStep').Contains(ExpectedNextStep), Serialize(Response));
        Assert.IsTrue(Response.GetText('nextStep').Contains(ParameterPath), Serialize(Response));
    end;

    local procedure VerifyLaterGoalRefused(BadProperties: Text; ExpectedCode: Text; ExpectedParameter: Text; LanguageId: Integer)
    var
        Scorecard: Record "Sustainability Scorecard";
        Goal: Record "Sustainability Goal";
        Response: JsonObject;
        ScorecardNo: Code[20];
        OwnerId: Code[50];
        RequestText: Text;
    begin
        Initialize(ScorecardNo, OwnerId);
        RequestText := StrSubstNo('{"scorecardNo":"%1","name":"Changed","goals":[{"no":"G1","targetCO2":9},{"no":"G2",%2}]}', ScorecardNo, BadProperties);

        // Create: no scorecard and no first goal remain.
        Response := Invoke(RequestText, LanguageId);
        AssertRefusal(Response, ExpectedCode);
        Assert.AreEqual(ExpectedParameter, Response.GetText('parameter'), Serialize(Response));
        Assert.AreNotEqual('', Response.GetText('nextStep'), Serialize(Response));
        Assert.IsFalse(Scorecard.Get(ScorecardNo), 'A refusal must not create the scorecard.');
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Assert.IsTrue(Goal.IsEmpty(), 'A refusal must not create a goal.');

        // Update: the stored scorecard and goal keep their values.
        Response := Invoke(StrSubstNo('{"scorecardNo":"%1","name":"Original","goals":[{"no":"G1","targetCO2":5}]}', ScorecardNo), LanguageId);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Response := Invoke(RequestText, LanguageId);
        AssertRefusal(Response, ExpectedCode);
        Scorecard.Get(ScorecardNo);
        Assert.AreEqual('Original', Scorecard.Name, 'The scorecard is unchanged.');
        Assert.AreEqual(1, Goal.Count(), 'No goal is added.');
        Goal.FindFirst();
        Assert.AreEqual(5, Goal."Target Value for CO2", 'The first goal is unchanged.');
        Cleanup(ScorecardNo, OwnerId);
    end;

    local procedure Initialize(var ScorecardNo: Code[20]; var OwnerId: Code[50])
    var
        UserSetup: Record "User Setup";
        Suffix: Text;
    begin
        EnsureSetup();
        Suffix := DelChr(Format(CreateGuid(), 0, 4), '=', '-');
        ScorecardNo := CopyStr('SC6-' + Suffix, 1, MaxStrLen(ScorecardNo));
        OwnerId := CopyStr('SUST6-' + Suffix, 1, 20);
        UserSetup.Init();
        UserSetup."User ID" := OwnerId;
        UserSetup."Sustainability Manager" := true;
        UserSetup.Insert();
        Commit();
    end;

    local procedure EnsureSetup()
    var
        SustainabilitySetup: Record "Sustainability Setup";
        BifrostSetup: Record "Setup ori";
    begin
        BifrostSetup.InsertIfNotExists();
        if not SustainabilitySetup.Get() then begin
            SustainabilitySetup.Init();
            SustainabilitySetup.Insert();
        end;
        Commit();
    end;

    local procedure Cleanup(ScorecardNo: Code[20]; OwnerId: Code[50])
    var
        Goal: Record "Sustainability Goal";
        Scorecard: Record "Sustainability Scorecard";
        UserSetup: Record "User Setup";
    begin
        Goal.SetRange("Scorecard No.", ScorecardNo);
        Goal.DeleteAll();
        if Scorecard.Get(ScorecardNo) then
            Scorecard.Delete();
        if UserSetup.Get(OwnerId) then
            UserSetup.Delete();
        Commit();
    end;

    local procedure FullRequest(ScorecardNo: Code[20]; OwnerId: Code[50]; MainGoal: Boolean): Text
    var
        Request: JsonObject;
        Goal: JsonObject;
        Goals: JsonArray;
    begin
        Request.Add('scorecardNo', ScorecardNo);
        Request.Add('name', 'Net zero test');
        Request.Add('owner', OwnerId);
        Goal.Add('no', 'G-CO2');
        Goal.Add('name', 'Cut CO2');
        Goal.Add('baselineStartDate', '2024-01-01');
        Goal.Add('baselineEndDate', '2024-12-31');
        Goal.Add('startDate', '2030-01-01');
        Goal.Add('endDate', '2030-12-31');
        Goal.Add('targetCO2', 500);
        Goal.Add('targetWaterIntensity', 12.5);
        if MainGoal then
            Goal.Add('mainGoal', not AnotherMainGoalExists());
        Goals.Add(Goal);
        Request.Add('goals', Goals);
        exit(Serialize(Request));
    end;

    local procedure AnotherMainGoalExists(): Boolean
    var
        Goal: Record "Sustainability Goal";
    begin
        Goal.SetRange("Main Goal", true);
        exit(not Goal.IsEmpty());
    end;

    local procedure AssertRefusal(Response: JsonObject; ExpectedCode: Text)
    begin
        Assert.AreEqual('Error', Response.GetText('status'), Serialize(Response));
        Assert.AreEqual(ExpectedCode, Response.GetText('code'), Serialize(Response));
    end;

    local procedure Serialize(Value: JsonObject) Result: Text
    begin
        Value.WriteTo(Result);
    end;

    local procedure Invoke(RequestText: Text; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseContentType: Text[100];
        ResponseText: Text;
        EmptyTaskId: Guid;
        MessageId: Guid;
        ResponseTime: Duration;
    begin
        RequestContent.AddText(RequestText);
        if LanguageId = 0 then
            Dispatcher.Execute(Enum::"Message Type ori"::"Sustainability.Goal.Set", Enum::"Message Version ori"::"1.0", '', 'issue6-tests', 'application/json', RequestContent, ResponseContent, ResponseContentType, false)
        else
            Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Sustainability.Goal.Set", Enum::"Message Version ori"::"1.0", '', 'issue6-tests', 'application/json', RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;
}
