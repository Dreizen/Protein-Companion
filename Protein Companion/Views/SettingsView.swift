import SwiftUI

struct SettingsView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @State private var showingPaywall = false

    var body: some View {
        @Bindable var profiles = profileStore
        @Bindable var purchases = store

        return NavigationStack {
            Form {
                Section("You") {
                    TextField("Weight (\(profileStore.profile.weightUnit))", value: profileStore.weightBinding, format: .number.precision(.fractionLength(1)))
                        .keyboardType(.decimalPad)
                    Picker("Units", selection: $profiles.profile.usesPounds) {
                        Text("Pounds").tag(true)
                        Text("Kilograms").tag(false)
                    }
                    Picker("Goal", selection: $profiles.profile.goal) {
                        ForEach(ProteinGoal.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Appetite", selection: $profiles.profile.appetite) {
                        ForEach(Appetite.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section {
                    LabeledContent("Daily protein target", value: "\(ProteinTarget.dailyGrams(for: profileStore.profile).gramsText) g")
                } footer: {
                    Text(ProteinTarget.formula(for: profileStore.profile))
                }

                Section {
                    Toggle("Daily reminder", isOn: $profiles.profile.reminderEnabled)
                    if profileStore.profile.reminderEnabled {
                        Picker("Time", selection: $profiles.profile.reminderHour) {
                            ForEach(6..<23, id: \.self) { Text(Profile.hourLabel($0)).tag($0) }
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("One reminder a day that says how many grams are left.")
                }

                Section("Pro") {
                    if store.hasPro {
                        Label("Pro is active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        Button("Unlock Pro") { showingPaywall = true }
                    }
                    Button("Restore purchases") {
                        Task { await store.restorePurchases() }
                    }
                }

#if DEBUG
                Section("Debug") {
                    Toggle("Unlock Pro in this build", isOn: $purchases.debugUnlocked)
                }
#endif

                Section {
                    Link("Barcode data: Open Food Facts (ODbL)", destination: URL(string: "https://world.openfoodfacts.org")!)
                } header: {
                    Text("Data sources")
                }

                Section {
                    Text("Protein Companion supports your nutrition. It is not medical advice. Keep following your care team's plan.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .onChange(of: profileStore.profile) {
                Task { await ReminderScheduler.apply(profileStore.profile) }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }
}
