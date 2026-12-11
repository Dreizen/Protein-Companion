import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(StoreManager.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Protect your muscle, one meal at a time")
                            .font(.largeTitle.bold())
                        Text("Pro adds the tools for eating enough protein when your appetite is low.")
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        feature("text.bubble", "Describe a meal in plain words and get the protein estimate")
                        feature("chart.bar.xaxis", "See 30 days of protein history")
                    }

                    plans

                    Button("Restore purchases") {
                        Task { await store.restorePurchases() }
                    }
                    .frame(maxWidth: .infinity)

                    Text("Payment is charged to your Apple Account at confirmation. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage them in your Apple Account settings. Protein Companion is for tracking and education only and is not medical advice.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not now") { dismiss() }
                }
            }
        }
        .task { await store.loadProducts() }
        .onChange(of: store.hasPro) { _, unlocked in
            if unlocked { dismiss() }
        }
    }

    private func feature(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(.green)
        }
    }

    @ViewBuilder
    private var plans: some View {
        if store.products.isEmpty {
            Text(store.loadError ?? "Subscriptions are not available right now.")
                .foregroundStyle(.secondary)
        } else {
            VStack(spacing: 12) {
                ForEach(store.products, id: \.id) { product in
                    Button {
                        Task { await store.purchase(product) }
                    } label: {
                        planRow(product)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func planRow(_ product: Product) -> some View {
        let isYearly = product.id == StoreManager.yearlyID
        return VStack(spacing: 4) {
            Text(isYearly ? "Yearly" : "Monthly")
                .font(.headline)
            if let trial = trialText(product) {
                Text(trial)
                    .font(.subheadline)
                    .foregroundStyle(.green)
            }
            Text("\(product.displayPrice) \(isYearly ? "per year" : "per month")")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.green.opacity(0.5)))
    }

    /// Shown only when the product really has a free-trial introductory offer.
    private func trialText(_ product: Product) -> String? {
        guard let offer = product.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        let unit: String
        switch offer.period.unit {
        case .day: unit = "day"
        case .week: unit = "week"
        case .month: unit = "month"
        default: return nil
        }
        return "\(offer.period.value)-\(unit) free trial"
    }
}
