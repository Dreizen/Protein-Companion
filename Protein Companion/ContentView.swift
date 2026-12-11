//
//  ContentView.swift
//  Protein Companion
//

import SwiftUI

struct ContentView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @State private var showingPaywall = false

    var body: some View {
        Group {
            if profileStore.profile.hasOnboarded {
                TabView {
                    HomeView()
                        .tabItem { Label("Today", systemImage: "fork.knife") }
                    HistoryView()
                        .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                    SettingsView()
                        .tabItem { Label("Settings", systemImage: "gearshape") }
                }
            } else {
                OnboardingView()
            }
        }
        .tint(.green)
        .task { await ReminderScheduler.apply(profileStore.profile) }
        .onChange(of: profileStore.profile.hasOnboarded) { _, done in
            if done && !store.hasPro {
                showingPaywall = true
            }
        }
        .sheet(isPresented: $showingPaywall) {
            PaywallView()
        }
    }
}

#Preview {
    ContentView()
        .environment(ProfileStore())
        .environment(StoreManager())
}
