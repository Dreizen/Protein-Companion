# Privacy policy

Last updated: 2026

Protein Companion is an iPhone app. It has no account, no server and no analytics, and the developer cannot see your data.

## What the app stores, and where

| Data | Where it is stored |
| --- | --- |
| Meals you log — name, grams, protein, meal, date | Your iPhone, in the app's local database |
| Weights you log | Your iPhone, in the app's local database |
| Favorite meals | Your iPhone, in the app's local database |
| Settings — units, goal, appetite, target, reminder times | Your iPhone, in app preferences |
| A single number for the Home Screen widget | A container shared only by the app and its widget |

Nothing above is uploaded. Deleting the app deletes all of it. There is no way for the developer to recover it, because the developer never has it.

## Export and deletion

**Export** in Settings writes a CSV of every meal and weigh-in into the app's own temporary folder and hands it to the iOS share sheet, where you choose where it goes. The file is not uploaded anywhere by the app.

**Delete all data** in Settings removes every meal, weigh-in and favorite meal from this iPhone, clears the widget's stored number, cancels the app's scheduled reminders and returns the app to onboarding. Data in Apple Health is not touched and stays in the Health app.

## Network requests

The app makes one kind of request: a barcode lookup to [Open Food Facts](https://world.openfoodfacts.org) when you scan a packaged food or ask it to look one up. That request contains the barcode and a generic app identifier. It contains no name, no weight, no health data and no identifier for you or your device. Open Food Facts has [its own privacy policy](https://world.openfoodfacts.org/privacy).

If you never scan a barcode, the app makes no network request at all.

## Apple Health

Apple Health is off unless you turn it on in Settings.

- **Reading** — the app reads body mass, so your weight history stays complete.
- **Writing** — the app writes the protein of each meal you log as dietary protein, and body mass when you log a weight.
- **Turning it off** — stops new reads and writes. Data already in Health belongs to you and stays in the Health app. Data in Protein Companion is unaffected.

Health samples are never sent anywhere by this app.

## Describing a meal in words

Pro uses Apple's on-device language model through `FoundationModels`. The description you type is processed on your iPhone and is not sent to Apple or anywhere else by this app. On iPhones without the model, a rule-based parser on the device reads the text instead.

## Notifications

Meal reminders are local notifications scheduled by the app on your iPhone. No push server exists, and the content of a reminder never leaves the device.

## Purchases

Subscriptions are handled by Apple through StoreKit. The app receives only whether a subscription is active. Payment details are handled by Apple and are never available to the app. Apple's handling of purchase data is covered by [Apple's privacy policy](https://www.apple.com/legal/privacy).

## Children

The app is not directed at children, and it does not knowingly collect anything from anyone, because it collects nothing at all.

## Your rights

Because the app holds your data only on your device and sends nothing to the developer, there is nothing for the developer to export, correct or delete on your behalf. To remove everything, delete the app. To remove the app's Health samples, delete them in the Health app.

## Medical disclaimer

Protein Companion supports your nutrition. It is not medical advice, it does not diagnose or treat any condition, and it does not replace your care team's plan. Protein targets are a tracking starting point based on your own weight and goal.

## Changes

A change to this policy appears in this file, with the updated date above. The same policy and the terms of use are also inside the app, under Settings → Help & About.

## Contact

Open an issue at [github.com/VoxDroid](https://github.com/VoxDroid) or reach the maintainer there.
