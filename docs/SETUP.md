# Setup and release checklist

Everything here is done once per App Store account and bundle identifier. Nothing in this list is needed to run the app in the simulator.

## 1. Choose the bundle identifier

The project ships with a placeholder identifier, `com.organizationName.Protein-Companion`. Three things derive from it and must change together:

1. The app target's bundle identifier, and the widget's, in Xcode.
2. The Pro product identifiers in `Protein Companion/Core/StoreManager.swift`:

```swift
static let monthlyID = "com.organizationName.Protein-Companion.pro.monthly"
static let yearlyID = "com.organizationName.Protein-Companion.pro.yearly"
```

3. The App Group, which must stay identical in four places:

| Place | Value |
| --- | --- |
| `Protein Companion/Protein Companion.entitlements` | `group.<bundle id>.shared` |
| `Protein CompanionWidgetExtension/Protein CompanionWidgetExtension.entitlements` | `group.<bundle id>.shared` |
| `Protein Companion/Core/WidgetSync.swift` → `suiteName` | `group.<bundle id>.shared` |
| `Protein CompanionWidgetExtension/Protein CompanionWidgetExtension.swift` → `WidgetStore.suiteName` | `group.<bundle id>.shared` |

A mismatch here is silent: the widget shows "No data yet" because it cannot read the app's snapshot.

## 2. Register capabilities

- **HealthKit** — already in the app's entitlements (`com.apple.developer.healthkit`), with `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` in `Info.plist`. Enable HealthKit for the identifier in the Apple Developer portal.
- **App Groups** — create the group from step 1 in the portal and enable it for both the app and the widget.
- **Widget** — nothing to register, but the widget target must be signed with the same team.

## 3. Create the two subscriptions

In App Store Connect → your app → Subscriptions, create one subscription group and two products whose identifiers match step 1 exactly:

| Product | Suggested price | Offer |
| --- | --- | --- |
| Yearly | The main price, annual upfront | 7-day free trial |
| Monthly | Higher per month | Optional trial |

Then fill in the required localised metadata: display name, description, and a review screenshot. Apple rejects a subscription group without complete metadata.

The paywall reads the trial from StoreKit and shows the trial line only if the product really has an introductory offer, so nothing in the code has to change when you add or remove it.

### Local testing without App Store Connect

Add a StoreKit configuration file with both product identifiers to the scheme (Run → Options → StoreKit Configuration), or use the Debug-only "Unlock Pro in this build" toggle in Settings.

## 4. Release blockers

These are not code problems, but the app cannot ship without them:

- **Publish the repository before submitting.** The paywall and Help & About link to `PRIVACY.md` and `TERMS.md` in this repository, which is exactly what guideline 3.1.2 asks for. The links only resolve once the repository is public at `github.com/VoxDroid/Protein-Companion`. If you rename the repository or your account, update `Protein Companion/Core/Legal.swift`.
- **Verify the food values.** The 32 entries in `FoodDatabase.swift` are approximations written by hand. Check each one against USDA FoodData Central and correct it.
- **Replace the placeholder bundle identifier** (step 1) and the placeholder product identifiers.
- **App icon and screenshots.** The icon exists in `Assets.xcassets`; the App Store still needs 6.9" and 6.5" screenshots.
- **Health disclaimer.** Keep the medical disclaimer visible on the last onboarding step, in Settings and in Help & About; it is the reason the app does not read as medical advice.

## 5. App Review notes

Worth pasting into the review notes field:

> Protein Companion is a nutrition tracker for people taking appetite-suppressing medication. It requires no account. All data is stored on the device; Apple Health is optional and off by default. The subscription unlocks an on-device meal description parser, 30-day history, the weekly report and quiet hours. Subscriptions can be restored from Settings.

## 6. Build settings worth knowing

- Deployment target is iOS 26. `FoundationModels` and several SwiftUI APIs used by the app need it, so lowering it is not a one-line change.
- The app displays protein estimates, so every screen that shows one also carries the "not medical advice" line.
- Debug builds expose a Pro toggle; Release builds compile it out.
