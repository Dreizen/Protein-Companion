import Foundation
import Observation
import StoreKit

/// StoreKit 2 subscriptions for Pro. Trial length is set on the products in App Store Connect.
@MainActor
@Observable
final class StoreManager {
    static let monthlyID = "com.organizationName.Protein-Companion.pro.monthly"
    static let yearlyID = "com.organizationName.Protein-Companion.pro.yearly"
    private static let productIDs = [yearlyID, monthlyID]

    private(set) var products: [Product] = []
    private(set) var isSubscribed = false
    private(set) var loadError: String?

#if DEBUG
    /// Lets the Pro features be tried in the simulator without a StoreKit configuration.
    var debugUnlocked = false
#endif

    var hasPro: Bool {
#if DEBUG
        isSubscribed || debugUnlocked
#else
        isSubscribed
#endif
    }

    private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                await self?.handle(result)
            }
        }
        Task { await refreshEntitlements() }
    }

    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: Self.productIDs)
            products = Self.productIDs.compactMap { id in loaded.first { $0.id == id } }
            loadError = nil
        } catch {
            loadError = error.localizedDescription
        }
    }

    func purchase(_ product: Product) async {
        do {
            switch try await product.purchase() {
            case .success(let verification):
                await handle(verification)
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            loadError = error.localizedDescription
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            loadError = error.localizedDescription
        }
        await refreshEntitlements()
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        if case .verified(let transaction) = result {
            await transaction.finish()
        }
        await refreshEntitlements()
    }

    private func refreshEntitlements() async {
        var subscribed = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                subscribed = true
            }
        }
        isSubscribed = subscribed
    }
}
