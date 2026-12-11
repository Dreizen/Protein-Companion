# Changelog

All notable changes are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows [semantic versioning](https://semver.org).

## Unreleased

### Fixed

- **The onboarding Continue button sat almost in the centre.** It shared a row with Back, and its full-width frame spread the row's spare width across both buttons. Back moved to a top bar with the step tracker, and the primary button now sets its own full width.
- **The widget claimed "Target reached" with no data.** When the app had never published a snapshot, or the snapshot was from another day, the widget read a target of 0 and treated it as reached. It now shows "No data yet".
- **A logged weight did not move the protein target.** Weighing in from Progress now updates the profile weight, so the target follows, and a weigh-in is written to Apple Health when sync is on.
- A failed product load no longer leaves an old error on screen when a later load succeeds.
- **The paywall sparkles bounced forever.** The symbol effect repeated without end; it now bounces once when the plans arrive.
- **Quick add accepted zero.** A protein value of 0 left the Add button enabled and logged an empty entry.
- **A logged weight left the widget and reminders behind.** Changing weight moves the target, so the widget snapshot and the scheduled reminders are refreshed too.
- **A duplicate device-family declaration in `Info.plist`.** It repeated the build setting and made Xcode warn that it would be overwritten; the build setting is now the only one.

### Added

- **Help & About:** how the target is worked out, why protein matters on appetite medication, seven answered questions, data sources, privacy policy and terms of use, with the version and build.
- **CSV export** in Settings, under Your data: every meal and weigh-in, quoted properly and written with a byte-order mark so Excel opens accented names.
- **Delete all data** in Settings, with a confirmation: meals, weights and favorites are removed, the widget clears, and the app starts again from onboarding. Apple Health is never touched.
- **High-protein picks** on Today: the three largest unlogged servings, each logged in one tap, with an Undo for the last one.
- **Privacy and terms links** inside the paywall, as App Store guideline 3.1.2 requires for auto-renewing subscriptions.
- A note on the last onboarding step that nothing leaves the iPhone.
- **Favorites:** long-press a meal on Today and save it, then re-log it in one tap from the top of Add food. Rename or delete favorites in Settings → Favorite meals.
- **Home Screen widget** in small and medium sizes, reading the day's figure from a shared App Group and opening Today on tap.
- **Apple Health sync:** optional, off by default, reversible. Dietary protein for each meal and body mass on weigh-in are written; body mass is read to fill in weight history.
- **Weekly report** for Pro: daily average, days on target, per-meal averages with the strongest meal picked out, weight change, and a Share button.
- **Adaptive reminders:** one reminder per meal that is still unlogged, at the hour the user usually logs that meal, with quiet hours for Pro.
- **A new design system:** warm paper, forest ink, an apricot accent, serif headings, rounded numerals, cards, and the shared primary and secondary button styles.
- Step animations, a week strip of days on target, numeric transitions on the ring, haptic feedback on steps and on reaching the target, and VoiceOver labels for the ring.
- A daily protein target preview per meal on the last onboarding step.

### Changed

- The single daily reminder was replaced by per-meal reminders; `ReminderScheduler.apply` is now `refresh`.
- Every food entry is inserted through `MealLogger.save`, so Health sync cannot miss a path.
- The Progress screen became a scrolling card layout with the 30-day chart behind Pro and a link to the weekly report.
- Debug builds can unlock Pro from Settings to review Pro screens without App Store Connect.

### Documentation

- README, MIT license, contributing guide, code of conduct, security policy, privacy policy, and this changelog.
- `docs/ARCHITECTURE.md`, `docs/SETUP.md`, `docs/TESTING.md`, `docs/DATA_SOURCES.md`.
- `docs/SCREENSHOTS.md` with `docs/screenshots/`: SVG renders of the five screens, drawn from `Theme`, the shared components and the real copy, plus how to replace them with real captures.
- `scripts/rewrite-history.sh`: rewrites the early commit subjects and credits VoxDroid as a co-author on every commit. It is a dry run unless `--apply` is given.
- `scripts/logic-checks.sh` and `Tools/LogicChecks/main.swift`: 69 assertions over the app's real logic, runnable without a simulator, now covering the CSV export and the reminder learning rule.
- A GitHub Actions workflow that runs the logic checks and builds for the simulator.

### Removed

- The template's unused `ApiKeyManager` and its empty `ENCRYPTED_KEYS.plist`. The app reads no API key, and the manager was the only source of a build warning. A clean build is now warning-free.

## 0.1.0

### Added

- Daily protein target from weight and goal, with a 50 g floor and a 5 g rounding.
- Today screen with a progress ring, grams left, streak and meal-by-meal log.
- Logging by built-in food search, live barcode scan through Open Food Facts, and manual quick add.
- Pro meal description through the on-device model, with a rule-based fallback.
- 7-day and 30-day charts, weight log, Settings, and a StoreKit 2 paywall.
