# Protein Companion

A protein-floor and muscle-preservation tracker for people on GLP-1 appetite medication. Built for iPhone with SwiftUI, SwiftData and on-device intelligence. No account, no server, no analytics.

[![Platform](https://img.shields.io/badge/platform-iOS%2026%2B-black.svg)](#requirements)
[![Swift](https://img.shields.io/badge/swift-6-orange.svg)](#requirements)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/logic%20checks-52%20passing-brightgreen.svg)](docs/TESTING.md)

> Protein Companion supports your nutrition. It is not medical advice, and it does not replace your care team's plan.

## Why this app exists

Appetite-suppressing medication makes it easy to eat far less protein than the body needs to hold on to muscle. The most common result is losing weight but also losing lean mass. This app turns "eat enough protein" into one number for the day, and makes logging a meal take seconds when appetite is low.

The daily target is `body weight × goal factor`, rounded to the nearest 5 g, with a 50 g floor:

| Goal | Protein per kg | 70 kg | 80 kg |
| --- | --- | --- | --- |
| Lose weight | 1.6 g | 110 g | 130 g |
| Maintain | 1.2 g | 85 g | 95 g |
| Build muscle | 1.6 g | 110 g | 130 g |

## Features

| Feature | Free | Pro |
| --- | --- | --- |
| Daily protein target from your weight and goal | Yes | Yes |
| Today ring, grams left, meal-by-meal log | Yes | Yes |
| Log by food search, barcode, or quick add | Yes | Yes |
| Favorite meals, re-logged in one tap | Yes | Yes |
| 7-day chart and weight log | Yes | Yes |
| Describe a meal in words, get protein estimates | — | Yes |
| 30-day history and weekly report | — | Yes |
| Quiet hours for meal reminders | — | Yes |
| Home Screen widget | Yes | Yes |
| Apple Health sync (optional) | Yes | Yes |

Pro is a subscription with a free trial where the product offers one. Prices and the trial come from App Store Connect, never hardcoded here.

## What is in the app

- **Onboarding** — weight, goal and appetite, then the daily target with the formula shown. The target is never presented as medical advice.
- **Today** — a progress ring, grams left, streak, a week strip of days on target, and a card per meal with its own add button.
- **Add food** — search of 32 built-in foods, live barcode scanning through Open Food Facts, manual quick add, and a "Describe" tab for Pro.
- **Progress** — last 7 days free and 30 with Pro, days on target, weight logging, and the Pro weekly report with a share sheet.
- **Settings** — units, goal, appetite, meal reminders with quiet hours, Apple Health, favorite meals, restore purchases.
- **Widget** — small and medium sizes showing eaten, left and the target, opening the app on Today when tapped.

## Requirements

- Xcode that ships the iOS 26 SDK (the app uses SwiftUI's iOS 26 APIs, `@Observable` and the on-device `FoundationModels` framework)
- iOS 26 or later on the device or simulator
- An Apple Developer account only when you want to sell the subscription or install on a real device

## Getting started

```bash
git clone https://github.com/VoxDroid/Protein-Companion.git
cd Protein-Companion
open "Protein Companion.xcodeproj"
```

Then pick the `Protein Companion` scheme and an iPhone simulator and press Run. Debug builds include a "Unlock Pro in this build" toggle in Settings → Debug, so every Pro screen works without App Store Connect.

Before you ship, work through [docs/SETUP.md](docs/SETUP.md): bundle identifier, App Group, HealthKit capability, subscription products, and the release blockers.

## Verifying the logic

```bash
./scripts/logic-checks.sh
```

This compiles the real model and logic files on macOS and asserts 52 known values: target maths, streak rules, the meal parser, matching, the weekly report, quiet hours, number parsing, and profile migration. It needs no simulator and no signing.

The XCTest and UI test targets in the project need a Mac with a simulator:

```bash
xcodebuild test -scheme "Protein Companion" \
  -destination "platform=iOS Simulator,name=iPhone 17"
```

## Project layout

```text
Protein Companion/
  Core/      Pure logic: targets, parsing, Food Facts, StoreKit, Health, weekly report
  Design/    Theme and shared components
  Models/    SwiftData models and the profile store
  Views/     Screens
  Utils/     ApiKeyManager (template leftover, unused)
Protein CompanionWidgetExtension/   WidgetKit widget
Protein CompanionTests/            Unit tests
Tools/LogicChecks/                 macOS harness behind scripts/logic-checks.sh
docs/                              Setup, architecture, testing, data sources
```

More detail in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Privacy

Everything stays on the iPhone: meals, weights and settings in a local SwiftData store, notifications scheduled locally, Apple Health written only when you turn it on. There is no account, no server and no analytics. See [PRIVACY.md](PRIVACY.md).

## Data sources and attribution

Food and barcode data come from [Open Food Facts](https://world.openfoodfacts.org), licensed under the Open Database License (ODbL). The 32 built-in foods carry approximate protein values that must be checked against [USDA FoodData Central](https://fdc.nal.usda.gov) before release. See [docs/DATA_SOURCES.md](docs/DATA_SOURCES.md).

## Roadmap

Shipped: favorites and saved meals, the Home Screen widget, Apple Health sync, the weekly report, and reminders that adapt to meal gaps.

Next candidates: protein-per-calorie view, recipe portion builder, short guided workout for muscle preservation, and a Live Activity for the day's remaining protein.

## Contributing

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) first. Security reports go through [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © 2026 VoxDroid
