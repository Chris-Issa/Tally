//
//  CurrencyPickerView.swift
//  IntrocourseApp
//

import SwiftUI

/// Picks a currency from the ones the exchange rate API supports. Used by Settings and, later, the quote.
struct CurrencyPickerView: View {
    @Binding var selection: String
    @Environment(CurrencyList.self) private var currencies
    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            switch currencies.state {
            case .loading:
                ProgressView("Loading currencies…")
            case .failed:
                ContentUnavailableView {
                    Label("Couldn't load currencies", systemImage: "wifi.exclamationmark")
                } description: {
                    Text("Check your internet connection and try again.")
                } actions: {
                    Button("Retry") {
                        Task { await currencies.load() }
                    }
                }
            case .loaded(let list):
                currencyList(list)
            }
        }
        .navigationTitle("Currency")
        .task {
            // The app loads the list at launch, so only try again if that failed.
            if case .failed = currencies.state {
                await currencies.load()
            }
        }
    }

    // Groups the currencies by first letter, so the index on the side can jump to them.
    private func currencyList(_ list: [CurrencyResponse]) -> some View {
        let matches = list.filter {
            searchText.isEmpty || $0.name.localizedStandardContains(searchText)
                || $0.isoCode.localizedStandardContains(searchText)
        }
        let groups = Dictionary(grouping: matches) { String($0.name.prefix(1)) }
        return List {
            ForEach(groups.keys.sorted(), id: \.self) { letter in
                Section(letter) {
                    ForEach(groups[letter] ?? []) { currency in
                        row(for: currency)
                    }
                }
                .sectionIndexLabel(letter)
            }
        }
        .listSectionIndexVisibility(.visible)
        .overlay {
            if matches.isEmpty {
                ContentUnavailableView.search(text: searchText)
            }
        }
        .searchable(text: $searchText, prompt: "Currency or code")
    }

    private func row(for currency: CurrencyResponse) -> some View {
        Button {
            selection = currency.isoCode
            dismiss()
        } label: {
            HStack {
                LabeledContent(currency.name, value: currency.isoCode)
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
                    .opacity(currency.isoCode == selection ? 1 : 0)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(.primary)
        .accessibilityAddTraits(currency.isoCode == selection ? .isSelected : [])
    }
}

#Preview {
    let currencies = CurrencyList()
    NavigationStack {
        CurrencyPickerView(selection: .constant("EUR"))
    }
    .environment(currencies)
    .task { await currencies.load() }
}
