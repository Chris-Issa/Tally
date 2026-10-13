//
//  AddQuoteView.swift
//  IntrocourseApp
//
//  Created by CBI on 10.10.26.
//

import SwiftUI
import SwiftData
import OSLog

struct AddQuoteView: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Tally", category: "quotes")
    @State private var clientName = ""
    @State private var projectTitle = ""
    @State private var extraFields: [ExtraField] = []
    @State private var items: [QuoteItem] = []
    @State private var discountMode = DiscountMode.percent
    @State private var discountValue: Decimal?
    @State private var terms: String
    @State private var chargesVAT: Bool
    @State private var vatPercent: Double
    @State private var depositPercent: Double
    @State private var clientCurrency: String
    @State private var clientRate = ClientRate()
    private let onSave: () -> Void

    init(onSave: @escaping () -> Void = {}) {
        self.onSave = onSave
        // Starts from the terms set in Settings and can be changed for this quote only.
        _terms = State(initialValue: UserDefaults.standard.string(forKey: PreferenceKey.terms) ?? "")
        // VAT and deposit also start from Settings, with the same defaults, and a change here applies to this quote only.
        _chargesVAT = State(initialValue: UserDefaults.standard.object(forKey: PreferenceKey.chargesVAT) as? Bool ?? true)
        _vatPercent = State(initialValue: UserDefaults.standard.object(forKey: PreferenceKey.vatPercent) as? Double ?? 19)
        _depositPercent = State(initialValue: UserDefaults.standard.object(forKey: PreferenceKey.depositPercent) as? Double ?? 50)
        // Starts as the producer's own currency, so nothing is converted until they pick another one.
        _clientCurrency = State(initialValue: UserDefaults.standard.string(forKey: PreferenceKey.preferredCurrency) ?? "EUR")
    }

    var body: some View {
        NavigationStack {
            Form {
                clientSection
                servicesSection
                vatSection
                discountSection
                Section("Deposit") {
                    // The same picker as in Settings.
                    WheelPickerRow(title: "Deposit", value: $depositPercent, range: 0...100)
                }
                QuoteTotalsSection(calculator: calculator, currency: preferredCurrency)
                clientCurrencySection
                Section("Terms") {
                    TextField("Terms", text: $terms, axis: .vertical)
                        .lineLimit(3...)
                }
            }
            .navigationTitle("New Quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(projectTitle.trimmingCharacters(in: .whitespaces).isEmpty || items.isEmpty
                              || items.contains { $0.price < 0 } || discountValue ?? 0 < 0)
                }
            }
            .onChange(of: discountMode) {
                discountValue = nil
            }
            // A final price typed in one currency must not be read as another.
            .onChange(of: finalPriceCurrency) {
                if discountMode == .finalPrice {
                    discountValue = nil
                }
            }
            // Runs again whenever the client's currency changes and cancels the request before it.
            .task(id: clientCurrency) {
                await loadRate()
            }
        }
    }

    private var clientSection: some View {
        Section("Details") {
            TextField("Project title", text: $projectTitle)
            TextField("Client name, optional", text: $clientName)
            ForEach($extraFields) { $field in
                HStack {
                    TextField("Label", text: $field.label)
                    TextField("Value", text: $field.value)
                        .multilineTextAlignment(.trailing)
                }
            }
            .onDelete { extraFields.remove(atOffsets: $0) }
            Button("Add Field", systemImage: "plus.circle.fill") {
                extraFields.append(ExtraField())
            }
        }
    }

    private var servicesSection: some View {
        Section("Services") {
            // A changed price applies to this quote only, so the service keeps its own price.
            ForEach($items) { $item in
                QuoteItemRow(item: item) {
                    TextField("Price", value: $item.price, format: .currency(code: preferredCurrency))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }
            .onDelete { items.remove(atOffsets: $0) }
            NavigationLink {
                ServicePickerView(items: $items)
            } label: {
                Label("Add Services", systemImage: "plus.circle.fill")
            }
        }
    }

    private var vatSection: some View {
        Section("VAT") {
            Toggle("Charge VAT", isOn: $chargesVAT)
            if chargesVAT {
                // The same picker as in Settings.
                WheelPickerRow(title: "VAT rate", value: $vatPercent, range: 1...30)
            }
        }
    }

    private var discountSection: some View {
        Section("Discount") {
            Picker("Discount type", selection: $discountMode) {
                ForEach(DiscountMode.allCases, id: \.self) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            LabeledContent(discountMode.fieldLabel) {
                TextField("0", value: $discountValue, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            if discountMode == .finalPrice {
                Text("Enter the total the client pays in \(finalPriceCurrency).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if calculator.totalReduction > 0 {
                Text("You give up \(calculator.totalReduction, format: .currency(code: preferredCurrency)).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var loadedConversion: ClientConversion? {
        if case let .loaded(conversion) = clientRate.state { conversion } else { nil }
    }

    // The final price is in the client's currency only while their rate is loaded, so it can be converted back.
    private var finalPriceCurrency: String {
        loadedConversion?.currency ?? preferredCurrency
    }

    // The converted total is worked out from the loaded rate on every change, so only a new currency needs a request.
    private var clientCurrencySection: some View {
        Section("Client currency") {
            NavigationLink {
                CurrencyPickerView(selection: $clientCurrency)
            } label: {
                LabeledContent("Currency", value: clientCurrency)
            }
            ClientRateRows(state: clientRate.state, total: calculator.total, currency: preferredCurrency) {
                Task { await loadRate() }
            }
        }
    }

    private func loadRate() async {
        await clientRate.load(from: preferredCurrency, to: clientCurrency)
    }

    private var calculator: QuoteCalculator {
        QuoteCalculator(
            items: items,
            discountMode: discountMode,
            discountValue: discountValue,
            vatPercent: chargesVAT ? vatRate : nil,
            depositPercent: Decimal(depositPercent),
            clientRate: loadedConversion?.rate
        )
    }

    // Read through the text form so a rate like 8.1 stays exact instead of 8.0999…
    private var vatRate: Decimal {
        guard let rate = Decimal(string: vatPercent.description) else {
            logger.error("Could not read the VAT rate \(vatPercent)")
            return 0
        }
        return rate
    }

    private func save() {
        let quote = Quote(clientName: clientName, projectTitle: projectTitle)
        quote.extraFields = extraFields.filter { !$0.label.isEmpty || !$0.value.isEmpty }
        quote.items = items
        quote.chargesVAT = chargesVAT
        quote.vatPercent = vatRate
        quote.discountAmount = calculator.discountAmount
        quote.total = calculator.total
        quote.terms = terms
        quote.depositPercent = Decimal(depositPercent)
        quote.currency = preferredCurrency
        // Without a loaded rate the quote stays in the producer's currency, so it is never half converted.
        quote.clientConversion = loadedConversion
        modelContext.insert(quote)
        onSave()
        dismiss()
    }
}

enum DiscountMode: CaseIterable {
    case percent
    case amount
    case finalPrice

    var title: String {
        switch self {
        case .percent: "Percent"
        case .amount: "Amount"
        case .finalPrice: "Final price"
        }
    }

    var fieldLabel: String {
        switch self {
        case .percent: "Discount in %"
        case .amount: "Discount amount"
        case .finalPrice: "Total after discount"
        }
    }
}

/// The rows under the client's currency for each state of the rate request: nothing, loading, the converted total, or an error with Retry.
struct ClientRateRows: View {
    let state: ClientRate.State
    /// The total in the producer's currency.
    let total: Decimal
    let currency: String
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case .idle:
            EmptyView()
        case .loading:
            LabeledContent("Loading today's rate") {
                ProgressView()
            }
        case let .loaded(conversion):
            ConvertedTotalRow(total: total, currency: currency, conversion: conversion)
        case .failed:
            Label("Couldn't load today's rate. Check your internet connection.", systemImage: "wifi.exclamationmark")
                .foregroundStyle(.secondary)
            Text("Without a rate, the quote is saved in \(currency) only.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Retry", action: onRetry)
        }
    }
}

#Preview("New quote") {
    AddQuoteView()
        .modelContainer(for: [Service.self, Quote.self], inMemory: true)
        .environment(CurrencyList())
}

#Preview("Client rate states") {
    // Mixing 300 and mastering 120, plus 19% VAT.
    let total: Decimal = 499.8
    Form {
        Section("Loading") {
            ClientRateRows(state: .loading, total: total, currency: "EUR") {}
        }
        Section("Loaded") {
            ClientRateRows(
                state: .loaded(ClientConversion(currency: "USD", rate: 1.1206, rateDate: .now)),
                total: total,
                currency: "EUR"
            ) {}
        }
        Section("Failed") {
            ClientRateRows(state: .failed, total: total, currency: "EUR") {}
        }
    }
}
