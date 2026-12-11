import SwiftUI

/// Help and About in one place: how the target is worked out, the questions people actually ask,
/// where the data comes from, and the legal pages the App Store requires.
struct AboutView: View {
    @Environment(ProfileStore.self) private var profileStore

    private var profile: Profile { profileStore.profile }

    private var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        List {
            header
            targetSection
            whySection
            questionsSection
            sourcesSection
            legalSection
            disclaimerSection
        }
        .themedList()
        .navigationTitle("Help & About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(Theme.card)
                .frame(width: 74, height: 74)
                .background(Theme.forest, in: Circle())
            Text("Protein Companion")
                .font(Theme.display(.title2))
                .foregroundStyle(Theme.ink)
            Text("Protein and muscle, one meal at a time")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
            Text(version)
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .listRowBackground(Color.clear)
    }

    private var targetSection: some View {
        Section {
            LabeledContent("Your target today") {
                Text("\(ProteinTarget.dailyGrams(for: profile).gramsText) g")
                    .font(Theme.numeral(17))
                    .foregroundStyle(Theme.forest)
            }
            LabeledContent("How it is worked out", value: ProteinTarget.formula(for: profile))
            ForEach(profile.mealSlots) { slot in
                LabeledContent(slot.title) {
                    Text("\(ProteinTarget.perSlotGrams(daily: ProteinTarget.dailyGrams(for: profile), slots: profile.mealSlots.count).gramsText) g")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                }
            }
        } header: {
            Text("Your target")
        } footer: {
            Text("Your weight sets the number and your goal sets the multiplier. Change either in Settings and the target follows.")
        }
    }

    private var whySection: some View {
        Section {
            reason("figure.walk.motion", "Muscle", "Enough protein is what lets weight loss come mostly from fat.")
            reason("fork.knife", "Appetite", "Small appetite makes protein easy to miss, so it is tracked instead of guessed.")
            reason("list.bullet", "One number", "A single daily target is easier to hit than five separate rules.")
        } header: {
            Text("Why protein")
        }
    }

    private func reason(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(Theme.forest)
                .frame(width: 32, height: 32)
                .background(Theme.forest.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
        }
    }

    private var questionsSection: some View {
        Section("Questions") {
            question("Why did my target change?",
                     "The target is your weight times the goal factor. A new weight, units switch or goal change moves it.")
            question("Is my data sent anywhere?",
                     "No. Meals, weights and settings stay on this iPhone. The only network request is a barcode lookup, which sends the barcode and nothing else.")
            question("How does Apple Health sync work?",
                     "It is off unless you turn it on in Settings. Protein you log is written as dietary protein, and weight syncs both ways. Turning it off stops new writes.")
            question("What does Pro include?",
                     "Meal descriptions with protein estimates, 30 days of history, the weekly report, and quiet hours for reminders.")
            question("How do I cancel Pro?",
                     "In your Apple Account settings, under Subscriptions. Deleting the app does not cancel a subscription.")
            question("Why does the widget say no data yet?",
                     "It reads a single number the app writes when you open it. Open the app once and it fills in.")
            question("Can I take my data with me?",
                     "Yes. Export a CSV from Settings, under Your data. It includes every meal and weigh-in.")
        }
    }

    private func question(_ title: String, _ answer: String) -> some View {
        DisclosureGroup {
            Text(answer)
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .padding(.vertical, 4)
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.ink)
        }
    }

    private var sourcesSection: some View {
        Section {
            Link(destination: Legal.openFoodFacts) {
                LabeledContent("Open Food Facts (ODbL)") {
                    Text("Barcodes")
                        .foregroundStyle(Theme.muted)
                }
            }
            Link(destination: Legal.usdaFoodData) {
                LabeledContent("USDA FoodData Central") {
                    Text("Food values")
                        .foregroundStyle(Theme.muted)
                }
            }
        } header: {
            Text("Data sources")
        } footer: {
            Text("The built-in foods carry approximate protein values for tracking, not a licensed nutrition database.")
        }
    }

    private var legalSection: some View {
        Section("Legal") {
            Link("Privacy policy", destination: Legal.privacy)
            Link("Terms of use", destination: Legal.terms)
            Link("Report a problem", destination: Legal.issues)
        }
    }

    private var disclaimerSection: some View {
        Section {
            Text("Protein Companion supports your nutrition. It is not medical advice, it does not diagnose or treat any condition, and it does not replace your care team's plan. Protein targets are a tracking starting point based on your own weight and goal.")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
    }
}
