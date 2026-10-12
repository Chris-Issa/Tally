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
    // Shared with Settings. Changing VAT here is remembered for the next quote too.
    @AppStorage(PreferenceKey.chargesVAT) private var chargesVAT = true
    @AppStorage(PreferenceKey.vatPercent) private var vatPercent = 19.0
    @AppStorage(PreferenceKey.depositPercent) private var depositPercent = 50.0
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
    private let onSave: () -> Void

    init(onSave: @escaping () -> Void = {}) {
        self.onSave = onSave
        // Starts from the terms set in Settings and can be changed for this quote only.
        _terms = State(initialValue: UserDefaults.standard.string(forKey: PreferenceKey.terms) ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                clientSection
                servicesSection
                vatSection
                discountSection
                QuoteTotalsSection(calculator: calculator)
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
                              || items.contains { $0.price < 0 } || discountValue ?? 0 < 0
                              || chargesVAT && !(0...100).contains(vatPercent))
                }
            }
            .onChange(of: discountMode) {
                discountValue = nil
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
                LabeledContent("VAT rate in %") {
                    TextField("19", value: $vatPercent, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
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
        }
    }

    private var calculator: QuoteCalculator {
        QuoteCalculator(
            items: items,
            discountMode: discountMode,
            discountValue: discountValue,
            vatPercent: chargesVAT ? vatRate : nil,
            depositPercent: Decimal(depositPercent)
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

#Preview {
    AddQuoteView()
        .modelContainer(for: [Service.self, Quote.self], inMemory: true)
}
