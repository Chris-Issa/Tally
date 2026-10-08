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
        // Testing the API - Will remove later.
        .task {
                    let service = ExchangeRateService()
                    do {
                        let currencies = try await service.fetchCurrencies()
                        print("Got \(currencies.count) currencies, first is \(currencies.first?.name ?? "none")")

                        let rates = try await service.fetchRates(base: "EUR", quotes: ["USD", "GBP"])
                        print("Rates", rates)
                    } catch {
                        print("Test failed", error)
                    }
        }
    }
}

#Preview {
    ContentView()
}
