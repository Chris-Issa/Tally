//
//  QuoteDetailView.swift
//  IntrocourseApp
//
//  Created by CBI on 10.10.26.
//

import SwiftUI
import SwiftData

struct QuoteDetailView: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    let quote: Quote

    var body: some View {
        Form {
            Section("Details") {
                LabeledContent("Project", value: quote.projectTitle)
                if !quote.clientName.isEmpty {
                    LabeledContent("Client", value: quote.clientName)
                }
                ForEach(quote.extraFields) { field in
                    LabeledContent(field.label, value: field.value)
                }
                LabeledContent("Date", value: quote.date, format: .dateTime.day().month().year())
            }
            Section("Services") {
                ForEach(quote.items) { item in
                    QuoteItemRow(item: item) {
                        Text(item.price, format: .currency(code: preferredCurrency))
                    }
                }
            }
            QuoteTotalsSection(calculator: QuoteCalculator(
                items: quote.items,
                discountAmount: quote.discountAmount,
                vatPercent: quote.chargesVAT ? quote.vatPercent : nil,
                depositPercent: quote.depositPercent
            ))
            if !quote.terms.isEmpty {
                Section("Terms") {
                    Text(quote.terms)
                }
            }
        }
        .navigationTitle(quote.projectTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// An item's name and included revisions, shared by the quote sheet and the saved quote.
struct QuoteItemRow<Price: View>: View {
    let item: QuoteItem
    @ViewBuilder let price: Price

    var body: some View {
        LabeledContent {
            price
        } label: {
            Text(item.name)
            Text("\(item.includedRevisions) included revisions")
        }
    }
}

/// The subtotal, discount, VAT, and total lines, shared by the quote sheet and the saved quote.
struct QuoteTotalsSection: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    let calculator: QuoteCalculator

    var body: some View {
        Section("Total") {
            LabeledContent("Subtotal", value: calculator.subtotal, format: .currency(code: preferredCurrency))
            if calculator.discountAmount > 0 {
                LabeledContent("Discount \(calculator.discountPercent.formatted(.number.precision(.fractionLength(0...1))))%") {
                    Text(-calculator.discountAmount, format: .currency(code: preferredCurrency))
                }
            }
            if let vatPercent = calculator.vatPercent {
                LabeledContent("VAT \(vatPercent.formatted())%", value: calculator.vat, format: .currency(code: preferredCurrency))
            }
            LabeledContent("Total") {
                Text(calculator.total, format: .currency(code: preferredCurrency))
                    .bold()
            }
            if calculator.depositPercent > 0 {
                LabeledContent(
                    "Deposit \(calculator.depositPercent.formatted())%",
                    value: calculator.deposit,
                    format: .currency(code: preferredCurrency)
                )
            }
        }
    }
}

#Preview {
    let quote = Quote(clientName: "Nora Lane", projectTitle: "Midnight Drive")
    quote.items = [
        QuoteItem(serviceID: UUID(), name: "Mixing", price: 300, includedRevisions: 2),
        QuoteItem(serviceID: UUID(), name: "Mastering", price: 120, includedRevisions: 1)
    ]
    quote.chargesVAT = false
    quote.total = 420
    quote.terms = "50% deposit before the session. Two revisions included."
    return NavigationStack {
        QuoteDetailView(quote: quote)
    }
    .modelContainer(for: Quote.self, inMemory: true)
}
