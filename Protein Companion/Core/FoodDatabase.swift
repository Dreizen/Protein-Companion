import Foundation

struct Food: Identifiable, Hashable {
    let name: String
    let aliases: [String]
    let proteinPer100g: Double
    let servingGrams: Double
    let servingName: String

    var id: String { name }

    func protein(for grams: Double) -> Double {
        ((proteinPer100g * grams / 100) * 10).rounded() / 10
    }
}

/// Built-in foods. Protein values are approximate, per 100 g of the food as listed.
/// Check them against USDA FoodData Central before release.
enum FoodDatabase {
    static let foods: [Food] = [
        Food(name: "Chicken breast, cooked", aliases: ["chicken breast", "chicken"], proteinPer100g: 31, servingGrams: 120, servingName: "1 portion"),
        Food(name: "Chicken thigh, cooked", aliases: ["chicken thigh"], proteinPer100g: 26, servingGrams: 120, servingName: "1 thigh"),
        Food(name: "Turkey breast, roasted", aliases: ["turkey"], proteinPer100g: 29, servingGrams: 100, servingName: "100 g"),
        Food(name: "Lean beef, cooked", aliases: ["ground beef", "beef", "steak", "sirloin"], proteinPer100g: 26, servingGrams: 100, servingName: "100 g"),
        Food(name: "Pork tenderloin, cooked", aliases: ["pork"], proteinPer100g: 26, servingGrams: 100, servingName: "100 g"),
        Food(name: "Salmon, cooked", aliases: ["salmon"], proteinPer100g: 25, servingGrams: 120, servingName: "1 fillet"),
        Food(name: "Tuna, canned in water", aliases: ["tuna"], proteinPer100g: 25.5, servingGrams: 110, servingName: "1 can, drained"),
        Food(name: "Shrimp, cooked", aliases: ["shrimp", "prawns"], proteinPer100g: 24, servingGrams: 100, servingName: "100 g"),
        Food(name: "Egg, whole", aliases: ["egg", "eggs"], proteinPer100g: 12.6, servingGrams: 50, servingName: "1 large egg"),
        Food(name: "Egg white", aliases: ["egg white", "egg whites"], proteinPer100g: 10.9, servingGrams: 33, servingName: "1 egg white"),
        Food(name: "Greek yogurt, plain nonfat", aliases: ["greek yogurt", "yogurt"], proteinPer100g: 10, servingGrams: 170, servingName: "1 container"),
        Food(name: "Cottage cheese, low-fat", aliases: ["cottage cheese"], proteinPer100g: 11, servingGrams: 113, servingName: "1/2 cup"),
        Food(name: "Cheddar cheese", aliases: ["cheddar", "cheese"], proteinPer100g: 25, servingGrams: 28, servingName: "1 oz"),
        Food(name: "Milk, 2%", aliases: ["milk"], proteinPer100g: 3.4, servingGrams: 244, servingName: "1 cup"),
        Food(name: "Whey protein powder", aliases: ["whey", "protein shake", "protein powder"], proteinPer100g: 80, servingGrams: 30, servingName: "1 scoop"),
        Food(name: "Firm tofu", aliases: ["tofu"], proteinPer100g: 17, servingGrams: 100, servingName: "100 g"),
        Food(name: "Lentils, cooked", aliases: ["lentils", "lentil"], proteinPer100g: 9, servingGrams: 198, servingName: "1 cup"),
        Food(name: "Black beans, cooked", aliases: ["black beans", "beans"], proteinPer100g: 8.9, servingGrams: 86, servingName: "1/2 cup"),
        Food(name: "Chickpeas, cooked", aliases: ["chickpeas", "chickpea"], proteinPer100g: 8.9, servingGrams: 164, servingName: "1 cup"),
        Food(name: "Edamame, cooked", aliases: ["edamame"], proteinPer100g: 11.9, servingGrams: 155, servingName: "1 cup"),
        Food(name: "Oats, dry", aliases: ["oats", "oatmeal"], proteinPer100g: 13.2, servingGrams: 40, servingName: "1/2 cup dry"),
        Food(name: "Quinoa, cooked", aliases: ["quinoa"], proteinPer100g: 4.4, servingGrams: 185, servingName: "1 cup"),
        Food(name: "Brown rice, cooked", aliases: ["brown rice"], proteinPer100g: 2.6, servingGrams: 195, servingName: "1 cup"),
        Food(name: "White rice, cooked", aliases: ["white rice", "rice"], proteinPer100g: 2.7, servingGrams: 158, servingName: "1 cup"),
        Food(name: "Pasta, cooked", aliases: ["pasta", "spaghetti"], proteinPer100g: 5.8, servingGrams: 140, servingName: "1 cup"),
        Food(name: "Whole wheat bread", aliases: ["bread", "toast"], proteinPer100g: 13, servingGrams: 28, servingName: "1 slice"),
        Food(name: "Potato, boiled", aliases: ["potato"], proteinPer100g: 1.9, servingGrams: 150, servingName: "1 medium"),
        Food(name: "Broccoli, cooked", aliases: ["broccoli"], proteinPer100g: 2.8, servingGrams: 91, servingName: "1 cup"),
        Food(name: "Banana", aliases: ["banana"], proteinPer100g: 1.1, servingGrams: 118, servingName: "1 medium"),
        Food(name: "Almonds", aliases: ["almonds", "almond"], proteinPer100g: 21.2, servingGrams: 28, servingName: "1 oz"),
        Food(name: "Peanut butter", aliases: ["peanut butter"], proteinPer100g: 25, servingGrams: 32, servingName: "2 tbsp"),
        Food(name: "Avocado", aliases: ["avocado"], proteinPer100g: 2, servingGrams: 150, servingName: "1 medium")
    ]

    /// Foods whose name or alias contains the query. An empty query returns everything.
    static func search(_ query: String) -> [Food] {
        let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !needle.isEmpty else { return foods }
        return foods.filter { food in
            ([food.name.lowercased()] + food.aliases).contains { $0.contains(needle) }
        }
    }

    /// The food whose longest name or alias appears in the phrase, so "egg whites" wins over "egg".
    static func bestMatch(in phrase: String) -> Food? {
        var best: (food: Food, length: Int)?
        for food in foods {
            for term in [food.name.lowercased()] + food.aliases where phrase.contains(term) {
                if term.count > (best?.length ?? 0) {
                    best = (food, term.count)
                }
            }
        }
        return best?.food
    }
}
