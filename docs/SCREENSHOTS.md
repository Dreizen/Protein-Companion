# Screens

These are the app's screens, drawn as SVG from the real `Theme` values, `Design/Components.swift` and the copy in the views. They are design renders, not captures of the running app: this project was built without a simulator that returns a screenshot, so no PNG capture of the app exists yet.

| File | Screen |
| --- | --- |
| [today.svg](screenshots/today.svg) | Today: ring, streak, week strip, high-protein picks, meal cards |
| [onboarding.svg](screenshots/onboarding.svg) | Onboarding, last step: the daily target and the meal split |
| [add-food.svg](screenshots/add-food.svg) | Add food: favorites, grams and protein, barcode, food list, quick add |
| [progress.svg](screenshots/progress.svg) | Progress: 7-day chart, the weekly report row, the weight log |
| [about.svg](screenshots/about.svg) | Help & About: target formula, why protein, questions, legal links |

## Replacing these with real screenshots

The images above are accurate in colour, layout and copy, but a real capture is better for the App Store and for the README. To take them:

1. Run the app in the simulator, on an iPhone 16 Pro Max for App Store sizes.
2. Press **⌘S** in the Simulator; the PNG is saved to the Desktop.
3. Rename it to `today.png`, `onboarding.png` and so on, and put it in `docs/screenshots/`.
4. Point the README and this table at the PNGs, then delete the matching SVG.

Sizes the App Store asks for:

| Display | Pixels | Simulator device |
| --- | --- | --- |
| 6.9" | 1320 × 2868 | iPhone 16 Pro Max |
| 6.5" | 1284 × 2778 | iPhone 16 Plus |

## Why SVG

SVG is text, so it lives in the repository with no binary step, renders sharply at any size, and shows up in the README on GitHub. Each file carries a `title` and `aria-label` so it is readable to a screen reader.
