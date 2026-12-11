import SwiftUI

struct OnboardingView: View {
    @Environment(ProfileStore.self) private var profileStore
    @State private var step = 0
    private let lastStep = 3

    private var canContinue: Bool {
        step != 0 || (30...400).contains(profileStore.profile.weightKg)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                Group {
                    switch step {
                    case 0: weightStep
                    case 1: goalStep
                    case 2: appetiteStep
                    default: targetStep
                    }
                }
                .id(step)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(.vertical, 8)
            }
            // On a small iPhone with large text the steps still fit, and can be scrolled when they do not.
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            footer
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .paperBackground()
        .animation(.smooth(duration: 0.45), value: step)
    }

    // MARK: Chrome

    private var topBar: some View {
        HStack(spacing: 14) {
            Button {
                step -= 1
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: 40, height: 40)
                    .background(Theme.card, in: Circle())
            }
            .opacity(step > 0 ? 1 : 0)
            .disabled(step == 0)

            HStack(spacing: 6) {
                ForEach(0...lastStep, id: \.self) { index in
                    Capsule()
                        .fill(index <= step ? Theme.forest : Theme.forest.opacity(0.15))
                        .frame(height: 6)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 8)
    }

    private var footer: some View {
        Button(step == lastStep ? "Start tracking" : "Continue") {
            if step == lastStep {
                profileStore.profile.hasOnboarded = true
            } else {
                step += 1
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(!canContinue)
        .padding(.top, 12)
        .sensoryFeedback(.selection, trigger: step)
    }

    private func stepHeader(_ symbol: String, _ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(Theme.forest)
                .frame(width: 68, height: 68)
                .background(Theme.forest.opacity(0.12), in: Circle())
                .symbolEffect(.bounce, value: step)
            Text(title)
                .font(Theme.display(.largeTitle))
                .foregroundStyle(Theme.ink)
            Text(subtitle)
                .font(.body)
                .foregroundStyle(Theme.muted)
        }
    }

    // MARK: Steps

    private var weightStep: some View {
        VStack(alignment: .leading, spacing: 26) {
            stepHeader("scalemass", "What do you weigh?", "Your weight sets your daily protein target. You can change it any time.")
            Picker("Units", selection: Bindable(profileStore).profile.usesPounds) {
                Text("Pounds").tag(true)
                Text("Kilograms").tag(false)
            }
            .pickerStyle(.segmented)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                TextField("Weight", value: profileStore.weightBinding, format: .number.precision(.fractionLength(1)))
                    .font(Theme.numeral(72))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .keyboardType(.decimalPad)
                    .fixedSize()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                Text(profileStore.profile.weightUnit)
                    .font(Theme.display(.title))
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            stepHeader("target", "What's the goal?", "This sets how much protein your body needs each day.")
            ForEach(ProteinGoal.allCases) { goal in
                choiceCard(
                    symbol: goalSymbol(goal),
                    title: goal.title,
                    detail: goal.detail,
                    selected: profileStore.profile.goal == goal
                ) {
                    profileStore.profile.goal = goal
                }
            }
        }
    }

    private var appetiteStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            stepHeader("fork.knife", "How is your appetite?", "This decides how your target is split across the day.")
            ForEach(Appetite.allCases) { appetite in
                choiceCard(
                    symbol: appetite == .normal ? "fork.knife" : "leaf",
                    title: appetite.title,
                    detail: appetite.detail,
                    selected: profileStore.profile.appetite == appetite
                ) {
                    profileStore.profile.appetite = appetite
                }
            }
        }
    }

    private var targetStep: some View {
        let profile = profileStore.profile
        let target = ProteinTarget.dailyGrams(for: profile)
        let slots = profile.mealSlots
        let perMeal = ProteinTarget.perSlotGrams(daily: target, slots: slots.count)
        return VStack(alignment: .leading, spacing: 20) {
            stepHeader("checkmark.seal", "Your target", ProteinTarget.formula(for: profile))
            VStack(spacing: 4) {
                Text(target.gramsText)
                    .font(Theme.numeral(84))
                    .foregroundStyle(Theme.forest)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("grams of protein a day")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .card()
            HStack(spacing: 10) {
                ForEach(slots) { slot in
                    VStack(spacing: 6) {
                        Image(systemName: slot.symbol)
                            .foregroundStyle(Theme.forest)
                        Text("\(perMeal.gramsText) g")
                            .font(Theme.numeral(17))
                            .foregroundStyle(Theme.ink)
                        Text(slot.title)
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            Text("A starting point for tracking, not medical advice. Check it with your care team.")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
            Label("Everything stays on this iPhone. No account, no sign-in.", systemImage: "lock.fill")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
    }

    // MARK: Helpers

    private func goalSymbol(_ goal: ProteinGoal) -> String {
        switch goal {
        case .loseWeight: return "arrow.down.right"
        case .maintain: return "equal.circle"
        case .buildMuscle: return "figure.strengthtraining.traditional"
        }
    }

    private func choiceCard(symbol: String, title: String, detail: String, selected: Bool,
                            action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(selected ? Theme.card : Theme.forest)
                    .frame(width: 44, height: 44)
                    .background(selected ? Theme.forest : Theme.forest.opacity(0.12), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(Theme.display(.title3))
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Theme.forest : Theme.muted.opacity(0.5))
            }
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(selected ? Theme.forest : Color.clear, lineWidth: 1.5)
            )
            .shadow(color: Theme.ink.opacity(0.05), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }
}
