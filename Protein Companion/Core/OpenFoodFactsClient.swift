import Foundation

/// Looks up a packaged food by barcode in Open Food Facts (ODbL; attribution is shown in Settings).
enum OpenFoodFactsClient {
    enum LookupError: LocalizedError {
        case invalidBarcode
        case notFound

        var errorDescription: String? {
            switch self {
            case .invalidBarcode:
                return "That barcode could not be read. Try scanning again."
            case .notFound:
                return "That product has no protein figure in Open Food Facts. Use Quick add instead."
            }
        }
    }

    private struct Response: Decodable {
        let status: Int
        let product: Product?
    }

    private struct Product: Decodable {
        let productName: String?
        let nutriments: Nutriments?

        enum CodingKeys: String, CodingKey {
            case productName = "product_name"
            case nutriments
        }
    }

    private struct Nutriments: Decodable {
        let proteinPer100g: Double?

        enum CodingKeys: String, CodingKey {
            case proteinPer100g = "proteins_100g"
        }
    }

    static func lookup(barcode: String) async throws -> Food {
        guard !barcode.isEmpty, barcode.allSatisfy(\.isNumber) else {
            throw LookupError.invalidBarcode
        }
        guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(barcode).json?fields=product_name,nutriments") else {
            throw LookupError.invalidBarcode
        }
        var request = URLRequest(url: url)
        request.setValue("ProteinCompanion/1.0 (iOS)", forHTTPHeaderField: "User-Agent")

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(Response.self, from: data)
        guard response.status == 1,
              let protein = response.product?.nutriments?.proteinPer100g else {
            throw LookupError.notFound
        }
        return Food(
            name: response.product?.productName ?? "Scanned product",
            aliases: [],
            proteinPer100g: protein,
            servingGrams: 100,
            servingName: "100 g"
        )
    }
}
