//
//  IntrocourseApp.swift
//  IntrocourseApp
//

import SwiftUI
import SwiftData

@main
struct IntrocourseApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Service.self, Quote.self])
    }
}
