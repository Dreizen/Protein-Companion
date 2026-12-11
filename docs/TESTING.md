# Testing

## What runs anywhere: logic checks

```bash
bash scripts/logic-checks.sh
```

`chmod +x scripts/logic-checks.sh` once if you prefer `./scripts/logic-checks.sh`.

The script compiles the app's real model and logic files on macOS with the local SDK and runs 69 assertions. It needs no simulator, no signing and no Apple Developer account, so it works on any Mac with command line tools and in CI.

Covered:

| Area | Examples |
| --- | --- |
| Target maths | 70 kg lose weight → 110 g, maintain → 85 g, the 50 g floor, per-meal split, zero meals |
| Streak | Today plus two full days, an unfinished today, no entries |
| Food maths | 50 g egg → 6.3 g protein, zero grams |
| Meal parsing | Counts, explicit grams, cups, ounces, halves, three foods in one sentence, empty and unknown text, adversarial phrasing ("1 cup milk and 2 eggs", "2 slices of bread", "300g chicken breast", a 1000 g portion, 0 g) |
| Matching | "egg whites" beats "egg", a phrase inside a sentence, no match, empty search |
| Weekly report | Seven days, average, target, days on target, strongest meal, weight change, empty week |
| Quiet hours | Wrapping past midnight, same-day range, turned off |
| Number input | Comma decimals, whitespace, text |
| CSV export | Header, oldest first, comma and quote and line-break quoting, an accented name, a weigh-in in the weight column, an empty export |
| Adaptive reminders | The median hour, a 3-entry minimum, entries older than 14 days, each meal learning its own hour, an even count |
| Profile | Old saved profiles, defaults for missing fields, encode and decode round trip |

Add an assertion whenever you change a rule. The harness is `Tools/LogicChecks/main.swift`; it stubs the iOS-only on-device model so the rule-based parser can be compiled on macOS.

## What needs a simulator: the XCTest targets

```bash
xcodebuild test -scheme "Protein Companion" \
  -destination "platform=iOS Simulator,name=iPhone 17"
```

`Protein CompanionTests` holds Swift Testing suites for the same rules, plus quiet hours and the weekly report. `Protein CompanionUITests` launches the app. Both need a Mac with an installed simulator; the remote build Mac used to make this project has none, so these have never been run — treat the first local run as a review pass.

## CI

`.github/workflows/ci.yml` runs the logic checks on every push and pull request. It also builds for the simulator, skipping that step with a warning when the runner does not yet have the iOS 26 SDK.

## Known gaps

- No test covers StoreKit purchases. That needs a StoreKit configuration file and a simulator.
- No test covers the widget or HealthKit. Both need a device or simulator with the relevant service.
- The UI test target only asserts that the app launches.
- The built-in food values are not tested against an authority; they are approximations.
