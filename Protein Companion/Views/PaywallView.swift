import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(StoreManager.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack {
                    Spacer()
                    Button("Not now") { dismiss() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                }
                hero
                features
                plans
                footer
            }
            .padding(24)
        }
        .paperBackground()
        .task { await store.loadProducts() }
        .onChange(of: store.hasPro) { _, unlocked in
            if unlocked { dismiss() }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(Theme.apricot)
                .frame(width: 66, height: 66)
                .background(Theme.apricot.opacity(0.18), in: Circle())
                .symbolEffect(.bounce, value: store.products.count)
            Text("Protect your muscle, one meal at a time")
                .font(Theme.display(.largeTitle))
                .foregroundStyle(Theme.ink)
            Text("Pro adds the tools for eating enough protein when your appetite is low.")
                .font(.body)
                .foregroundStyle(Theme.muted)
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 16) {
            feature("text.bubble", "Describe a meal in plain words for an instant protein estimate")
            feature("chart.bar.xaxis", "30 days of history, plus your weekly report")
            feature("moon.zzz", "Quiet hours, so reminders never ring at night")
        }
    }

    private func feature(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(Theme.forest)
                .frame(width: 36, height: 36)
                .background(Theme.forest.opacity(0.12), in: Circle())
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .padding(.top, 8)
        }
    }

    @ViewBuilder
    private var plans: some View {
        if store.products.isEmpty {
            Text(store.loadError ?? "Plans are not available right now.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
                .card()
        } else {
            VStack(spacing: 12) {
                ForEach(store.products, id: \.id) { product in
                    Button {
                        Task { await store.purchase(product) }
                    } label: {
                        planCard(product)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func planCard(_ product: Product) -> some View {
        let yearly = product.id == StoreManager.yearlyID
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(yearly ? "Yearly" : "Monthly")
                        .font(Theme.display(.title3))
                        .foregroundStyle(Theme.ink)
                    if yearly {
                        Text("BEST VALUE")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(Theme.card)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.apricot, in: Capsule())
                    }
                }
                if let trial = trialText(product) {
                    Text(trial)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.forest)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(product.displayPrice)
                    .font(Theme.numeral(20))
                    .foregroundStyle(Theme.ink)
                Text(yearly ? "per year" : "per month")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .card()
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(yearly ? Theme.apricot : Color.clear, lineWidth: 1.5)
        )
    }

    private var footer: some View {
        VStack(spacing: 16) {
            Button("Restore purchases") {
                Task { await store.restorePurchases() }
            }
            .buttonStyle(SecondaryButtonStyle())
            legalLinks
            Text("Payment is charged to your Apple Account at confirmation. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage them in your Apple Account settings. Protein Companion is for tracking and education only and is not medical advice.")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
    }

    /// Required inside any auto-renewing subscription screen by App Store guideline 3.1.2.
    private var legalLinks: some View {
        HStack(spacing: 10) {
            legalLink("Privacy policy", Legal.privacy)
            Text("·")
                .foregroundStyle(Theme.muted)
            legalLink("Terms of use", Legal.terms)
        }
    }

    private func legalLink(_ title: String, _ url: URL) -> some View {
        Link(title, destination: url)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.forest)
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
