# Data sources

## Built-in foods

`Protein Companion/Core/FoodDatabase.swift` holds 32 foods with a protein figure per 100 g, a typical serving weight and a serving name. Those figures were written by hand as close approximations of common nutrition references.

They are **not** verified against an authority. Before release, check every entry against [USDA FoodData Central](https://fdc.nal.usda.gov) and correct any that differ. A wrong figure is the kind of defect that makes a nutrition app lose trust, and it is also the kind a reviewer notices.

Each entry is used in two ways:

- A weight in grams, where protein scales as `proteinPer100g × grams / 100`.
- A count of servings, where the serving weight is multiplied by the count, e.g. "2 eggs" is two 50 g eggs.

## Barcodes: Open Food Facts

`OpenFoodFactsClient` reads `product_name` and `proteins_100g` from the Open Food Facts v2 API:

```text
https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name,nutriments
```

- **Licence:** Open Database License (ODbL). Attribution is required and is shown in Settings, with a link to openfoodfacts.org.
- **Limits:** the API is free and rate limited. The app makes one request per scan and sends a `User-Agent` identifying the app, which Open Food Facts asks for.
- **Failures:** a product without a protein figure, an unknown barcode and a network failure each show a message that points the user to quick add instead.

If the app ever stores Open Food Facts data, or derives a database from it, the ODbL share-alike terms apply to that database. Today the fetched values are used for the single entry the user confirms and are not redistributed.

## On-device meal descriptions

`AIMealParser` uses Apple's on-device language model through `FoundationModels`. The meal description never leaves the iPhone, no request is made, and no third-party AI service is involved. Devices without the model use the rule-based parser, which knows only the built-in food list.

## Apple Health

Optional, off by default, and reversible:

- Read: body mass, used to fill in a weight history.
- Write: dietary protein for each logged meal, and body mass when the user logs a weight.

Turning sync off stops new writes. Existing Health samples are the user's own health data and stay in the Health app.
