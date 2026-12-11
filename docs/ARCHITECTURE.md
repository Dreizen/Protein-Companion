# Architecture

The app is a small, single-target SwiftUI app plus a widget extension. There is no server and no account: the iPhone holds everything.

## Layers

```text
Views/            SwiftUI screens, one file per screen
Design/           Theme (colours, type) and shared components and button styles
Models/           SwiftData models, Profile, ProfileStore
Core/             Pure logic with no SwiftUI imports
Widget extension/ Its own view, reading a snapshot from the App Group
```

`Core` stays free of SwiftUI so the logic can be compiled and asserted on macOS by `scripts/logic-checks.sh`. That is why the target maths, the meal parsers and the weekly report are testable without a simulator.

## Data

| Data | Where | Why |
| --- | --- | --- |
| Meals (`FoodEntry`) | SwiftData | Queried by date and meal, grows over time |
| Weights (`WeightEntry`) | SwiftData | Same |
| Favorite meals (`SavedMeal`, `SavedFood`) | SwiftData | Foods are encoded into a `Data` column, so a favorite is one row |
| Profile (weight, goal, appetite, units, reminders) | `UserDefaults` via `ProfileStore` | Small, no relations, and needed before the model container loads |

`Profile` decodes field by field with `decodeIfPresent`, so a profile saved by an older build opens with defaults for the fields it lacks. That is what lets new settings ship without a migration.

## One writer for meals

Every path that logs food goes through `MealLogger.save`, which inserts the entry and, when the user turned Apple Health on, writes the same protein as a Health sample. It returns the entry it created, which is how the Today screen's one-tap picks can offer an Undo. Before this existed, three call sites inserted entries directly and Health sync would have missed two of them.

## Export, reset and legal pages

- `CSVExport` turns the whole store into one CSV: a `Kind` column distinguishes meals from weigh-ins, every field is quoted when it needs to be, and dates are locale-free. `write` adds a byte-order mark so Excel reads accented names correctly.
- `DataReset.eraseAll` deletes the three model types, clears the widget snapshot, drops the scheduled reminders and resets the profile. It never touches Apple Health.
- `Legal` holds the one place the privacy, terms and issue URLs live, so the paywall and Help & About cannot drift apart.

## Quick picks

The Today screen offers the three largest servings that are not logged yet, ranked by protein per serving, because that is the number that fills the ring. A tap logs one serving into the suggested meal slot and offers an Undo for the last one, since a one-tap log deserves one tap back.

## Reminders

`ReminderScheduler.refresh` runs whenever the log, the settings or the app's active state change. It:

1. Removes the app's own pending requests (`meal-reminder-*`).
2. Finds the meals that have not been logged today.
3. For each, uses the hour the user usually logged that meal over the last 14 days (the median of at least three entries), or the meal's default hour.
4. Skips a time that is quiet hours, for Pro, or already past.
5. Schedules one local notification.

So the reminders adapt to the user's real routine instead of firing at a fixed hour, and a meal that is already logged never gets a reminder.

## Widget

The widget cannot open SwiftData safely, so the app publishes a tiny snapshot into the shared App Group (`WidgetSync`): grams eaten, the target, and when it was written. The widget ignores a snapshot that is not from today and shows "No data yet" rather than claiming the target was reached. Publishing happens when the log changes, when the profile changes, and when the app goes to the background.

## Weekly report

`WeeklyReport.build` is a pure function of entries, weights and profile. It returns seven days including empty ones, the per-meal averages, the strongest and weakest meal, and the weight change from the first to the last weigh-in of the week. Nothing is stored, so the report is always consistent with the log and can be shared as text.

## Meal description parsing

`MealEstimator.estimate` tries the on-device language model (`AIMealParser`, iOS 26 `FoundationModels`) and falls back to `RuleMealParser`, which matches phrases against the built-in food list. The fallback is what runs on devices without the model, and it is the path covered by the logic checks.

## Design system

`Design/Theme.swift` holds three adaptive colours (paper, ink, forest) plus an apricot accent, resolved per light or dark appearance, and two type helpers: a serif display face for headings and a rounded face for numerals. `Design/Components.swift` holds the paper background, the card and list treatments, and the two button styles.

The onboarding bug worth remembering: a full-width primary button inside an `HStack` with the Back button spreads its `maxWidth` across both and lands off-centre. `PrimaryButtonStyle` now sets the full width inside its own label, and the footer holds only the primary action.
