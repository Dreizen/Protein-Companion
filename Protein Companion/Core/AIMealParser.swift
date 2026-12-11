import Foundation
import FoundationModels

@Generable
struct GeneratedFood {
    @Guide(description: "Short food name, such as 'Scrambled eggs' or 'Greek yogurt'")
    var name: String

    @Guide(description: "Estimated weight of this food in grams")
    var grams: Double

    @Guide(description: "Estimated grams of protein in this portion")
    var protein: Double
}

@Generable
struct GeneratedMeal {
    @Guide(description: "Every food the user mentioned, one entry per food")
    var items: [GeneratedFood]
}

/// Meal estimates from Apple's on-device language model. Nothing leaves the phone.
enum AIMealParser {
    static var isAvailable: Bool {
        if case .available = SystemLanguageModel.default.availability {
            return true
        }
        return false
    }

    static func parse(_ text: String) async throws -> [ParsedFood] {
        let session = LanguageModelSession(instructions: "You estimate the protein in a meal the user describes. List each food separately. Convert counts to grams using typical portion sizes. Give realistic, slightly conservative estimates. Do not give medical advice.")
        let response = try await session.respond(to: text, generating: GeneratedMeal.self)
        return response.content.items.map {
            ParsedFood(name: $0.name, grams: max(0, $0.grams), protein: max(0, $0.protein))
        }
    }
}
