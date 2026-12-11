import SwiftUI

struct OnboardingView: View {
    @Environment(ProfileStore.self) private var profileStore
    @State private var step = 0
    private let lastStep = 3

    private var canContinue: Bool {
        guard step == 0 else { return true }
        return (30...400).contains(profileStore.profile.weightKg)
    }

    var body: some View {
        VStack(spacing: 24) {
            ProgressView(value: Double(step + 1), total: Double(lastStep + 1))
                .tint(.green)
            Group {
                switch step {
                case 0: weightStep
                case 1: goalStep
                case 2: appetiteStep
                default: targetStep
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            footer
        }
        .padding(24)
    }

    private var weightStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What do you weigh now?")
                .font(.largeTitle.bold())
            Text("Your weight sets your daily protein target. You can change it later in Settings.")
                .foregroundStyle(.secondary)
            Picker("Units", selection: Bindable(profileStore).profile.usesPounds) {
                Text("Pounds").tag(true)
                Text("Kilograms").tag(false)
            }
            .pickerStyle(.segmented)
            TextField("Weight", value: profileStore.weightBinding, format: .number.precision(.fractionLength(1)))
                .font(.system(size: 52, weight: .semibold, design: .rounded))
                .keyboardType(.decimalPad)
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What is your goal?")
                .font(.largeTitle.bold())
            ForEach(ProteinGoal.allCases) { goal in
                choiceRow(title: goal.title, detail: goal.detail, isSelected: profileStore.profile.goal == goal) {
                    profileStore.profile.goal = goal
                }
            }
        }
    }

    private var appetiteStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How is your appetite?")
                .font(.largeTitle.bold())
            Text("This decides how your target is split across the day.")
                .foregroundStyle(.secondary)
            ForEach(Appetite.allCases) { appetite in
                choiceRow(title: appetite.title, detail: appetite.detail, isSelected: profileStore.profile.appetite == appetite) {
                    profileStore.profile.appetite = appetite
                }
            }
        }
    }

    private var targetStep: some View {
        let profile = profileStore.profile
        let target = ProteinTarget.dailyGrams(for: profile)
        let perMeal = ProteinTarget.perSlotGrams(daily: target, slots: profile.mealSlots.count)
        return VStack(alignment: .leading, spacing: 16) {
            Text("Your daily protein target")
                .font(.largeTitle.bold())
            Text("\(target.gramsText) g")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(.green)
            Text(ProteinTarget.formula(for: profile))
                .foregroundStyle(.secondary)
            Text("About \(perMeal.gramsText) g at each of \(profile.mealSlots.count) meals.")
            Text("This is a starting point for tracking, not medical advice. Check it with your care team.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var footer: some View {
        HStack {
            if step > 0 {
                Button("Back") {
                    withAnimation(.smooth) { step -= 1 }
                }
                .buttonStyle(.bordered)
            }
            Button(step == lastStep ? "Start tracking" : "Continue") {
                if step == lastStep {
                    profileStore.profile.hasOnboarded = true
                } else {
                    withAnimation(.smooth) { step += 1 }
                }
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .disabled(!canContinue)
        }
        .controlSize(.large)
    }

    private func choiceRow(title: String, detail: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.green : Color.secondary)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        }
        .buttonStyle(.plain)
    }
}
