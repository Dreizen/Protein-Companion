//
//  Protein_CompanionApp.swift
//  Protein Companion
//

import SwiftUI

@main
struct Protein_CompanionApp: App {
    @State private var profileStore = ProfileStore()
    @State private var store = StoreManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(profileStore)
                .environment(store)
        }
        .modelContainer(for: [FoodEntry.self, WeightEntry.self, SavedMeal.self])
    }
}
