import Foundation

struct ParsedFood: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var grams: Double
    var protein: Double
}

/// Reads phrases such as "2 eggs, 200 g chicken breast" against the built-in food list.
enum RuleMealParser {
    private static let numberWords: [String: Double] = [
        "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "half": 0.5
    ]

    static func parse(_ text: String) -> [ParsedFood] {
        let normalized = text.lowercased()
            .replacingOccurrences(of: " and ", with: ",")
            .replacingOccurrences(of: " with ", with: ",")
        let separators = CharacterSet(charactersIn: ",;\n+")

        var items: [ParsedFood] = []
        for part in normalized.components(separatedBy: separators) {
            let phrase = part.trimmingCharacters(in: .whitespaces)
            guard !phrase.isEmpty, let food = FoodDatabase.bestMatch(in: phrase) else { continue }
            let grams = quantity(in: phrase, for: food)
            items.append(ParsedFood(name: food.name, grams: grams, protein: food.protein(for: grams)))
        }
        return items
    }

    /// Grams the phrase asks for: an explicit weight, or a count of typical servings.
    private static func quantity(in phrase: String, for food: Food) -> Double {
        let tokens = phrase.split(separator: " ").map(String.init)
        for (index, token) in tokens.enumerated() {
            if token.hasSuffix("g"), let grams = Double(token.dropLast()) {
                return grams
            }
            guard let count = Double(token) ?? numberWords[token] else { continue }
            let unit = index + 1 < tokens.count ? tokens[index + 1] : ""
            if ["g", "gram", "grams"].contains(unit) { return count }
            if ["oz", "ounce", "ounces"].contains(unit) { return count * 28.35 }
            return count * food.servingGrams
        }
        return food.servingGrams
    }
}

enum MealEstimator {
    /// Uses the on-device model when this iPhone has it, and the rule-based parser otherwise.
    static func estimate(_ text: String) async -> [ParsedFood] {
        if AIMealParser.isAvailable, let items = try? await AIMealParser.parse(text), !items.isEmpty {
            return items
        }
        return RuleMealParser.parse(text)
    }
}
