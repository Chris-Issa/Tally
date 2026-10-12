//
//  IntrocourseApp.swift
//  IntrocourseApp
//

import SwiftUI
import SwiftData

@main
struct IntrocourseApp: App {
    // Loaded once at launch and kept in memory until the app quits.
    @State private var currencies = CurrencyList()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(currencies)
                .task { await currencies.load() }
        }
        .modelContainer(for: [Service.self, Quote.self])
    }
}
