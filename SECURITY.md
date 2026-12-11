# Security policy

## Reporting a vulnerability

Report it privately to [@VoxDroid](https://github.com/VoxDroid) rather than in a public issue. Include what you found, how to reproduce it, and the iOS version. Expect an answer within a few days. If the report is valid, it is fixed before the problem is discussed publicly, and you are credited unless you ask not to be.

Do not open a public issue or pull request that demonstrates a privacy or security problem with real data such as Health samples.

## What the app stores and where

| Data | Location |
| --- | --- |
| Meals, weights, favorite meals | The app's local SwiftData store on the device |
| Profile and settings | `UserDefaults`, on the device |
| Widget snapshot (grams today) | A shared App Group container, readable by the app and its widget |

There is no server, no account, no analytics and no third-party SDK. The app makes one kind of network request: a barcode lookup to Open Food Facts, which sends the barcode and nothing else.

Apple Health is opt-in. When it is on, the app writes dietary protein and body mass, and reads body mass. Turning it off stops new writes and leaves the user's Health data untouched.

## Supported versions

Fixes land on the `main` branch. Only the current App Store version is supported.

## Out of scope

- Problems that require an unlocked or jailbroken device.
- Anything that needs the user's own Health data to demonstrate.
- Rate limits or outages of Open Food Facts, or wrong figures in its database (report those to Open Food Facts).
- Wrong protein values in the built-in food list: those are data-quality bugs, reported as normal issues.

## Secrets

The app reads no API key and holds no secret. The template's unused `ApiKeyManager` and its empty `ENCRYPTED_KEYS.plist` were removed, so nothing in this repository can decrypt or use a key. Open Food Facts needs no key.

If a service that needs a key is ever added, the key belongs in the keychain, never in source, never in a plist in the bundle (which anyone can read) and never in this repository or its history.
