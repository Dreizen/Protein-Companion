import SwiftUI

extension View {
    /// Warm paper behind a whole screen.
    func paperBackground() -> some View {
        background(Theme.paper.ignoresSafeArea())
    }

    /// A raised card with soft shadow, for scroll-view screens.
    func card(padding: CGFloat = 18) -> some View {
        self
            .padding(padding)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Theme.ink.opacity(0.06), radius: 14, y: 6)
    }

    /// A list on paper, with each row a card.
    func themedList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Theme.paper.ignoresSafeArea())
            .listRowBackground(Theme.card)
    }
}

/// Full-width capsule. The frame sits inside the label, so the visible shape fills the width.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.card)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(isEnabled ? Theme.forest : Theme.muted.opacity(0.35), in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.22), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 22)
            .padding(.vertical, 17)
            .overlay(Capsule().stroke(Theme.ink.opacity(0.18), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
