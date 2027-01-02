# Bifröst Sustainability

**App name:** Bifrost Sustainability
**Publisher:** Origo — **Version:** 29.0.0.0 — **Target:** Cloud (BC 29.0, runtime 17.0)
**App ID:** `4610dc38-9c6c-43da-bd9f-b6954d74694a` — **Test app ID:** `09e9f1ab-c3c7-40c8-a4c0-674daa06f066`
**Object ID range:** 70009200–70009249 (tests 98000–98099) — **Namespace:** `Origo.Bifrost.Sustainability`

Bifrost Sustainability makes Microsoft's **Sustainability** app callable from outside Business Central through
Bifröst message types, so an agent can read emissions, maintain the chart of sustainability accounts, categories and
goals, and prepare sustainability journals. It is built on the same basis as
[Bifrost Subscription Billing](https://github.com/businesscentralal/bc-origo-bifrost-subscription-billing) and
[Bifrost Quality Management](https://github.com/businesscentralal/bc-origo-bifrost-quality-management).

**Microsoft source:** <https://github.com/microsoft/BCApps/tree/main/src/Apps/W1/Sustainability>

**Message types:** `Sustainability.AccountBalance.Get` reads net change and balances for selected accounts;
`Sustainability.Account.Set` creates or updates accounts;
`Sustainability.Scorecard.Get` reads a scorecard and the progress of its goals;
`Sustainability.Journal.Check` validates a journal batch without changing it.
The first release adds the other reads, master-data writes and journal types listed in the release tracker
(see the table below for the ones available so far).
Journal posting (`Sustainability.Journal.Post`, unparked by Gunnar on 01.12.2026) is built; ledger reversal comes later.

Foundation discovers this app on **Bifrost Setup** through its application registry. All setup notifications stay on
that Foundation page. Bifrost Sustainability has no setup page of its own.

Assign `BIFROST Sustain ori`, `BIFROST SustFull ori` or `BIFROST SustRead ori` alongside the appropriate Foundation
role. Foundation Full and Read receive this app's execute and capability grants; Microsoft table reads come from the assignable Sustainability sets or the user's existing Business Central roles. The complete object allocation is
recorded in [.claude/CLAUDE.md](.claude/CLAUDE.md).

---

## Object ranges

| Object | Range |
| --- | --- |
| App (`app/`) | 70009200-70009249 |
| Test app (`test/`) | 98000-98099 |

---

## Message types

| Type | Effect | Retry behavior | Help |
| --- | --- | --- | --- |
| `Sustainability.Account.Set` | write (idempotent) | Runs in its own transaction; an error rolls everything back, so the same request can be resent. | Contract chapters of `Msg Contract ori` (`Help.MessageType.Get`) |
| `Sustainability.Goal.Set` | Write: creates or updates a scorecard and the listed goals with the standard table rules; no posting, no Commit | Idempotent; a refusal rolls back the whole request | `Help.Implementation.Get` with subject `Sustainability.Goal.Set` |
| `Sustainability.Category.Set` | Create or update a category and its listed subcategories | Idempotent; unlisted subcategories remain | Message contract |
| `Sustainability.AccountBalance.Get` | Read account net change and balance, including totals | Read-only and idempotent | [Contract](docs/account-balance.md) |
| `Sustainability.EmissionSummary.Get` | read (idempotent, no Commit) | Safe to retry | Emissions (CO2, CH4, N2O, CO2e, carbon fee; optional water, waste, energy) per emission scope and period, with a grand total per scope. Needs `BIFROST SustRead ori` and Microsoft's `Sustainability Read`. |
| `Sustainability.Journal.Create` | Write unposted lines from `lines` or from a staged file (`stagingId`); optionally create a batch | Every retry with `lines` adds lines; a used `stagingId` is refused | `Help.Implementation.Get` |
| `Sustainability.Journal.PreviewPost` | Read; rolls back all posting changes | Idempotent | `Help.Implementation.Get` |
| `Sustainability.Journal.Post` | Irreversible: posts the batch to the sustainability ledger; needs `expectedCount` and `BIFROST SustPost ori` | Not idempotent; a refusal or error posts nothing, a success consumes the lines | `Help.Implementation.Get` |
| `Sustainability.LedgerEntry.Reverse` | Write; posts reversal entries (irreversible), needs `BIFROST SustPost ori` | Not idempotent: a second call is refused because the entries are already reversed; requires `expectedCount` | Public message-type help, en-US and is-IS |
| `Sustainability.Journal.Update` | Deletes selected unposted lines atomically; Full capability plus ordinary Microsoft Sustainability Edit rights; never posts | Not idempotent: missing selectors refuse | `Help.Implementation.Get` |
| `Sustainability.Scorecard.Get` | Reads a scorecard and the baseline, current, target and progress of its goals. Posts nothing. | Idempotent. The same request reads the same rows. | [Scorecard](https://docs.bifrost.origo.is/en-us/sustainability/) |
| `Sustainability.Journal.Check` | Read | Idempotent; all validation changes roll back | Public message-type help, en-US and is-IS |

### Preview a journal batch

```json
{"type":"Sustainability.Journal.PreviewPost","data":{"templateName":"GENERAL","batchName":"DEFAULT"}}
```

Returns the entries the standard Sustainability posting engine would create, including emissions,
carbon fees, water, waste, energy, dimensions and totals. Journal lines, number-series state and
ledger entries remain unchanged. The engine processes a temporary copy of the journal; the standard
open-approval check runs before preview stops at line deletion, so Read users need no journal delete right. The response carries `rollback: true`. No page or action is added.

Unknown batches return `RecordNotFound`; invalid or empty journals return `PreconditionFailed`.
A batch with lines but no number series is also `PreconditionFailed`: `journalErrors` has one entry for the
batch (`lineNo` 0, the No. Series field) and `nextStep` says how to set the series.
Validation failures include `journalErrors` with `lineNo`, `fieldName` and `message`, using the
standard journal check. Other posting errors return the Business Central message. All refusals
carry `status: Error` and an error entry with `code`, `when` and `fix`. Unknown request keys are refused.
A successful preview also returns `expectedCount` (the number of journal lines) and a `nextStep` that
names `Sustainability.Journal.Post` with that count.

### Post a journal batch

```json
{"type":"Sustainability.Journal.Post","data":{"templateName":"GENERAL","batchName":"DEFAULT","expectedCount":1}}
```

Runs the same standard posting codeunit (`Sustainability Jnl.-Post`, 6213) as the preview, without the
rollback, and returns the same `entries`, `valueEntries` and `totals` per gas, plus `postedLines`,
`firstEntryNo`/`lastEntryNo` and `firstValueEntryNo`/`lastValueEntryNo`. A missing `expectedCount` is
refused with `ConfirmationRequired`, a count that no longer matches the batch (for example, a line was
added after the preview) with `ConfirmationMismatch`, and an invalid count with `InvalidParameter`.
The batch, parameter and journal-check refusals are the preview's. Posting needs the separate
`BIFROST SustPost ori` permission set (70009216), which `BIFROST SustFull ori` and Foundation Full do
not include. Recurring journals are not supported. No page or action is added.

Assign `BIFROST SustRead ori` with the Foundation role. Foundation Read and Full grant the preview capability; Microsoft table reads come from the Sustainability set or the user's Business Central role. The shared visibility check from #1
hides the type when Sustainability is unconfigured; a caller that knows the type can still call it.
The type does not grant permission to post journals.

### Create journal lines

`Journal.Create` checks the complete request before creating a batch, lines or dimension sets.
Missing required values, null or empty `lines`, and a request with neither `lines` nor `stagingId` return `MissingParameter`.
Wrong JSON shapes and failed date, decimal or boolean conversions return `InvalidParameterFormat`;
text beyond the documented maximum returns `InvalidParameter`. Each input refusal includes
`parameter` (for example `lines[1].postingDate`), `received`, `expected` and a translated `nextStep`
confirming that no lines were created. Dates use `YYYY-MM-DD`, decimal numbers use a point, and
`createBatch` uses `true` or `false`. `templateName` and `batchName` must be JSON strings and `createBatch` must
not be a number; other previously accepted convertible values remain accepted, such as `"true"` for `createBatch`.
Native Business Central validation errors retain `BusinessCentralError` with parameter `lines`.

```json
{"type":"Sustainability.Journal.Create","data":{"templateName":"GENERAL","batchName":"DEFAULT","lines":[{"postingDate":"2026-01-15","documentNo":"SUST0001","accountNo":"1000","emissionCO2":10}]}}
```

The template must exist. `createBatch: true` creates a missing batch; otherwise the batch must exist too.
The new batch has no number series. Set one on it (for example with `Data.Records.Set`) before you preview or post;
`Sustainability.Journal.Check` reports a batch without one.
Each line requires `postingDate` and `accountNo`. `documentNo` defaults from the batch number series.
Supply either manual `emissionCO2`, `emissionCH4`, `emissionN2O`, or formula inputs `fuelOrElectricity`,
`distance`, `customAmount`, `installationMultiplier`, `timeFactor`. Native account/category/subcategory
validation calculates the emissions. Optional metadata: `description`, `unitOfMeasure`, `energySourceCode`,
`countryRegionCode`, `responsibilityCenter`, and `dimensions` (a map of dimension codes to value codes).

The response contains `lines`, each with `lineNo`, `CO2`, `CH4`, `N2O` and `CO2e`. CO2e uses Microsoft's
emission factors for the date, scope and country and is zero if no applicable factor exists.
Refusals use Foundation error `code` values and retain the named business refusal in `reason`:
`BatchNotFound` (`RecordNotFound`), `InvalidAccount` / `AmbiguousInput` (`InvalidParameter`),
and `ScopeMismatch` (`PreconditionFailed`). Unknown keys are refused. All lines, a newly created batch and any dimension sets belong to one transaction;
a validation failure leaves no partial data. This operation never posts a ledger entry. A successful retry
adds more lines, so check the previous result before retrying.

`BIFROST SustFull ori` grants the write and its empty capability table; Read does not. Visibility uses the
shared `Sust Configured ori` check: an emission unit of measure or at least one sustainability account,
and the caller's write permissions. Hidden means absent from the roster; a caller who knows the type
can still run it, subject to permissions and native validation.

#### Lines from a staged file

Send `stagingId` instead of `lines` to create any number of lines in one call. The staged file is a bare JSON array of
`{"fields":{"<jsonName>":<value>}}` records, with the value rules of `Data.Records.Set`. Any writable field of the journal
line may be sent; the template, the batch and the line number are refused in a record.

```json
[{"fields":{"PostingDate":"2026-01-15","AccountNo_":"1000","Fuel_Electricity":5,"DocumentType":"Invoice"}}]
```

- `PostingDate` and `AccountNo_` are required. A blank or missing `DocumentNo_` defaults from the batch number series.
- A record holds manual values (`EmissionCO2`, `EmissionCH4`, `EmissionN2O`, `WaterIntensity`, `WasteIntensity`,
  `DischargedIntoWater`) or formula inputs (`Fuel_Electricity`, `Distance`, `CustomAmount`, `InstallationMultiplier`,
  `TimeFactor`), never both. `ManualInput` is derived; a sent value must agree.
- `DimensionSetID` (an ID or an array of dimensions) replaces the default dimensions of the account, while `dimensions`
  in `lines` merges with them.
- Every record is checked before anything is written. A refusal names `stagingId[n].fields.<jsonName>`, n one-based; one
  problem is answered directly, several as `InvalidLine` with `errors[]`. After a refusal the staged file is kept.
- The file is deleted when the call succeeds (`stagingConsumed: true`), so the same `stagingId` cannot be used twice.
- `output: "staged"` works with both inputs: the created lines go to a new staged file, and the answer holds `staged`,
  `stagingId` and `noOfRecords` instead of `lines`.

### Check a sustainability journal

```json
{"type":"Sustainability.Journal.Check","data":{"templateName":"GENERAL","batchName":"DEFAULT"}}
```

Returns `status: Success`, `ready`, `lineCount`, and `journalErrors` containing `lineNo`, `fieldName`, and `message` from Microsoft's standard journal check. Empty batches return `ready: false`, zero lines and one explanatory message. Invalid lines also return `ready: false` with all collected errors. A batch with lines but no number series returns `ready: false` with one extra entry for the batch (`lineNo` 0, the No. Series field) and a `nextStep`, because posting needs the series. Other number series faults, such as a series that does not exist, are still reported by `Sustainability.Journal.PreviewPost`. The check never posts or changes journal data; its transaction always rolls back and rejects explicit commits.

Unknown templates or batches return `RecordNotFound` with the requested codes and a corrective next step (the story's BatchNotFound reason). Unknown keys and invalid input are refused. Both names must be strings of 1–10 characters. Assign `BIFROST SustRead ori` and the required Business Central read permissions; a user lacking the capability receives `PermissionDenied` and cannot discover the type.

`Sustainability.Category.Set` requires `BIFROST SustFull ori` and uses standard Microsoft field validation.
It creates or updates the category and only the subcategories supplied in `data.subcategories`; unlisted
subcategories and omitted fields remain unchanged. Repeating a request updates the same records. A refusal
rolls back the complete write. Standard validation may recalculate existing journal lines; this type never posts.

```json
{"type":"Sustainability.Category.Set","data":{"code":"FUEL","emissionScope":"Scope 1","calculationFoundation":"Fuel/Electricity","co2":true,"subcategories":[{"code":"DIESEL","emissionFactorCO2":2.68}]}}
```

The response contains `status`, the stored `category`, and all its stored `subcategories`. Use invariant enum
names in either language. `Help.Implementation.Get` provides the complete bilingual contract, field names,
length limits, errors and transaction behavior. Read roles cannot run this write type.

Sustainability types appear automatically when Sustainability Setup has an Emission Unit of Measure Code
or the company has a Sustainability Account, subject to each type's permissions. The shared configured
check controls discovery only: a permitted caller can still run a known type in an unconfigured company.

### When the Sustainability types are listed

The Sustainability message types are listed only in a company that uses Microsoft Sustainability: its Sustainability Setup has an Emission Unit of Measure Code, or at least one Sustainability Account exists. There is no switch of its own. The rule is read again on every call, so setting the company up (or clearing it) changes the list on the next call. Hidden means left out of the list only: a caller that knows a type can still run it. To block a type, use the Bifröst group settings. A user who cannot read Sustainability Setup or Sustainability Account does not see the types; the Bifrost Sustainability permission sets grant those reads, while users of the Foundation Full and Read roles need their own Sustainability permissions for them.

### Setup status in Help.Apps.Get

Bifrost Sustainability reports its own setup state to Foundation's `Help.Apps.Get`: four steps in order (emission unit of measure on Sustainability Setup, an account category, a sustainability account, a sustainability journal template), each with its page and, where one exists, the message type that does it; the app is ready when all four are done, and then it points to `Sustainability.EmissionSummary.Get`.

## Documentation

All public documentation lives in the [businesscentralal/bifrost](https://github.com/businesscentralal/bifrost)
site repository and is published at <https://docs.bifrost.origo.is>.

| What | Where |
| --- | --- |
| Product documentation | <https://docs.bifrost.origo.is/en-us/sustainability/> |
| Bifröst documentation home | <https://docs.bifrost.origo.is> |
| Release notes | [CHANGELOG.md](CHANGELOG.md) |

---

## Dependencies

| App | ID | Publisher | Version |
| --- | --- | --- | --- |
| Bifrost Foundation | `7505e808-6e52-4b96-a328-82573391297a` | Origo | 28.0.26.0 |
| Sustainability | `b3780cd9-f8f8-4a83-a4d5-0c2ad87b28af` | Microsoft | 29.0.0.0 |

---

## Repository layout

| Folder | Content |
| --- | --- |
| `app/` | The AppSource app (`Bifrost Sustainability`), registration and permissions |
| `test/` | Test app (`Bifrost Sustainability - Tests`) |
| `tools/` | Pipeline guard scripts |
| `.AL-Go/`, `.github/`, `.alpaca/` | AL-Go for GitHub / COSMO Alpaca pipeline configuration |
