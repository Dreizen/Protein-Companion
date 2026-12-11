# Contributing

Thanks for helping. This is a small SwiftUI app, so contributions stay small too: one screen, one rule or one bug per pull request.

## Getting set up

1. Clone the repository and open `Protein Companion.xcodeproj`.
2. Run the app in an iPhone simulator. Debug builds have a Pro toggle in Settings → Debug.
3. Run `bash scripts/logic-checks.sh` before and after your change.

You do not need a paid developer account, an App Group or subscriptions to work on the app in the simulator.

## What belongs where

| Change | Where |
| --- | --- |
| A nutrition or streak rule | `Protein Companion/Core/` |
| A screen | `Protein Companion/Views/` |
| A new model | `Protein Companion/Models/` |
| Colours, type, shared styles | `Protein Companion/Design/` |
| The widget | `Protein CompanionWidgetExtension/` |

Keep `Core` free of SwiftUI imports. That is what lets the logic checks compile it on macOS.

## Rules of the codebase

- **Log food through `MealLogger.save`.** It is the only place that inserts a `FoodEntry`, so Apple Health never misses an entry.
- **Never promise medical outcomes.** Any screen showing an estimate or a target keeps the "not medical advice" line.
- **No new dependency** without discussing it in an issue first. The app deliberately has no package dependencies.
- **Do not edit `project.pbxproj` by hand** to add files. A new file inside `Protein Companion/` is picked up by the synchronized group.
- **Match the existing style**: four spaces, `// MARK:` sections, doc comments that say *why*, and user-facing strings in plain words.
- **Keep the theme.** Use `Theme` colours and the shared card and button styles rather than new hardcoded colours.

## Changing a rule

1. Change the logic in `Core`.
2. Add or update an assertion in `Tools/LogicChecks/main.swift` with the value you expect and why.
3. Update the Swift Testing case in `Protein CompanionTests` if the rule has one.
4. Run `bash scripts/logic-checks.sh`.

A rule change without an assertion will be asked for one in review.

## Commits and pull requests

- Commits use the imperative mood: `Fix the onboarding Continue button centring`, not `fixed stuff`.
- A pull request says what changed, why, and how you checked it. Say plainly if something was not run.
- Do not mention providers in commit messages, pull request bodies or comments.

## Adding a food

Add the entry to `FoodDatabase.foods` with the protein figure per 100 g, a typical serving weight and a readable serving name. Check the figure against [USDA FoodData Central](https://fdc.nal.usda.gov) and say in the pull request where it came from. See [docs/DATA_SOURCES.md](docs/DATA_SOURCES.md).

## Reporting a bug

Use the bug report template. Include the iPhone model, the iOS version, what you expected and what happened. Do not paste Health data or anything personal.
