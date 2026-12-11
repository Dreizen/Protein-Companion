import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodEntry.createdAt) private var entries: [FoodEntry]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var showingPaywall = false
    @State private var healthError: String?
    @State private var dataError: String?
    @State private var exportURL: URL?
    @State private var confirmingErase = false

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
                    LabeledContent("Daily protein target") {
                        Text("\(ProteinTarget.dailyGrams(for: profileStore.profile).gramsText) g")
                            .font(Theme.numeral(17))
                            .foregroundStyle(Theme.forest)
                    }
                } footer: {
                    Text(ProteinTarget.formula(for: profileStore.profile))
                }

                Section {
                    Toggle("Meal reminders", isOn: $profiles.profile.reminderEnabled)
                    if store.hasPro {
                        Toggle("Quiet hours", isOn: $profiles.profile.quietHoursEnabled)
                        if profileStore.profile.quietHoursEnabled {
                            Picker("From", selection: $profiles.profile.quietStartHour) {
                                ForEach(0..<24, id: \.self) { Text(Profile.hourLabel($0)).tag($0) }
                            }
                            Picker("Until", selection: $profiles.profile.quietEndHour) {
                                ForEach(0..<24, id: \.self) { Text(Profile.hourLabel($0)).tag($0) }
                            }
                        }
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            Label("Quiet hours (Pro)", systemImage: "moon.zzz")
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("One reminder for each meal you have not logged yet, at the time you usually log it.")
                }

                Section {
                    if HealthSync.isAvailable {
                        Toggle("Sync with Apple Health", isOn: Binding(
                            get: { profileStore.profile.healthEnabled },
                            set: { setHealth($0) }
                        ))
                    } else {
                        Text("Apple Health is not available on this device.")
                            .foregroundStyle(Theme.muted)
                    }
                    if let healthError {
                        Text(healthError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Apple Health")
                } footer: {
                    Text("Protein you log is written to Health, and weight syncs both ways. Turning this off keeps everything on this iPhone.")
                }

                Section {
                    NavigationLink {
                        FavoritesView()
                    } label: {
                        Label("Favorite meals", systemImage: "star")
                    }
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("Export data (CSV)", systemImage: "square.and.arrow.up")
                        }
                    }
                    Button(role: .destructive) {
                        confirmingErase = true
                    } label: {
                        Label("Delete all data", systemImage: "trash")
                    }
                    if let dataError {
                        Text(dataError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Your data")
                } footer: {
                    Text("Export saves every meal and weigh-in as a CSV. Deleting removes everything from this iPhone and starts again from onboarding. Data in Apple Health is not touched.")
                }

                Section("Pro") {
                    if store.hasPro {
                        Label("Pro is active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Theme.forest)
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            Label("Unlock Pro", systemImage: "sparkles")
                        }
                    }
                    Button("Restore purchases") {
                        Task { await store.restorePurchases() }
                    }
                }

                Section {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("Help & About", systemImage: "questionmark.circle")
                    }
                    Link("Privacy policy", destination: Legal.privacy)
                    Link("Terms of use", destination: Legal.terms)
                    Link("Barcode data: Open Food Facts (ODbL)", destination: Legal.openFoodFacts)
                } header: {
                    Text("About")
                } footer: {
                    Text("Protein Companion supports your nutrition. It is not medical advice. Keep following your care team's plan.")
                }

#if DEBUG
                Section("Debug") {
                    Toggle("Unlock Pro in this build", isOn: $purchases.debugUnlocked)
                }
#endif
            }
            .themedList()
            .navigationTitle("Settings")
            .onChange(of: profileStore.profile) { _, _ in
                Task { await ReminderScheduler.refresh(profileStore.profile, entries: entries, hasPro: store.hasPro) }
            }
            // Only the unit changes the export, so typing a weight does not rewrite the file.
            .onChange(of: profileStore.profile.usesPounds) { _, _ in refreshExport() }
            .onChange(of: entries.count) { _, _ in refreshExport() }
            .onChange(of: weights.count) { _, _ in refreshExport() }
            .task { refreshExport() }
            .confirmationDialog("Delete everything from this iPhone?", isPresented: $confirmingErase, titleVisibility: .visible) {
                Button("Delete all data", role: .destructive) { eraseAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Meals, weights and favorite meals are deleted, and the app starts again from onboarding. Apple Health data is not touched.")
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    /// Turning Health on asks for access first; turning it off only stops new writes.
    private func setHealth(_ on: Bool) {
        guard on else {
            profileStore.profile.healthEnabled = false
            return
        }
        Task {
            do {
                try await HealthSync.requestAccess()
                profileStore.profile.healthEnabled = true
                healthError = nil
            } catch {
                healthError = "Health access was not granted. You can allow it later in the Health app."
            }
        }
    }

    private func eraseAll() {
        do {
            try DataReset.eraseAll(in: context, profileStore: profileStore)
            dataError = nil
            refreshExport()
        } catch {
            dataError = "Could not delete everything. Try again."
        }
    }

    private func refreshExport() {
        exportURL = try? CSVExport.write(entries: entries, weights: weights, profile: profileStore.profile)
    }
}
