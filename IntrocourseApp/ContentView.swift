//
//  ContentView.swift
//  IntrocourseApp
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Quotes", systemImage: "square.and.pencil") {
                QuotesView()
            }

            Tab("Services", systemImage: "slider.horizontal.3") {
                ServicesView()
            }

            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(CurrencyList())
}
