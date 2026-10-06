//
//  ContentView.swift
//  IntrocourseApp
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("New Quote", systemImage: "square.and.pencil") {
                NewQuoteView()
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
}
