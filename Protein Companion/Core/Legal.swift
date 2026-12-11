import Foundation

/// The public pages that ship with the repository. The paywall must show the first two:
/// App Store guideline 3.1.2 requires links to both inside any auto-renewing subscription UI.
enum Legal {
    static let privacy = URL(string: "https://github.com/VoxDroid/Protein-Companion/blob/main/PRIVACY.md")!
    static let terms = URL(string: "https://github.com/VoxDroid/Protein-Companion/blob/main/TERMS.md")!
    static let issues = URL(string: "https://github.com/VoxDroid/Protein-Companion/issues")!
    static let openFoodFacts = URL(string: "https://world.openfoodfacts.org")!
    static let usdaFoodData = URL(string: "https://fdc.nal.usda.gov")!
}
