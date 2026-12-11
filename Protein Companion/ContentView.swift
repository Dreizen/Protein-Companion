//
//  ContentView.swift
//  Protein Companion
//

import SwiftUI

enum AppTab: Hashable {
    case today, progress, settings
}

struct ContentView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @State private var showingPaywall = false
    @State private var tab = AppTab.today

    var body: some View {
        Group {
            if profileStore.profile.hasOnboarded {
                TabView(selection: $tab) {
                    HomeView()
                        .tabItem { Label("Today", systemImage: "leaf.fill") }
                        .tag(AppTab.today)
                    HistoryView()
                        .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                        .tag(AppTab.progress)
                    SettingsView()
                        .tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
                        .tag(AppTab.settings)
                }
                .toolbarBackground(Theme.card, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .onOpenURL { url in
                    // The home screen widget opens proteincompanion://today.
                    if url.host == "today" {
                        tab = .today
                    }
                }
            } else {
                OnboardingView()
            }
        }
        .tint(Theme.forest)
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
