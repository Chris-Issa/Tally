//
//  QuoteDetailView.swift
//  IntrocourseApp
//
//  Created by CBI on 10.10.26.
//

import SwiftUI
import SwiftData

/// A saved quote, shown only from what was saved with it, because it is what the client received.
struct QuoteDetailView: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    let quote: Quote

    // Quotes saved before currencies were stored fall back to the current setting.
    private var currency: String {
        quote.currency ?? preferredCurrency
    }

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
                        Text(item.price, format: .currency(code: currency))
                    }
                }
            }
            QuoteTotalsSection(
                calculator: QuoteCalculator(
                    items: quote.items,
                    discountAmount: quote.discountAmount,
                    vatPercent: quote.chargesVAT ? quote.vatPercent : nil,
                    depositPercent: quote.depositPercent
                ),
                currency: currency
            )
            if let conversion = quote.clientConversion {
                Section("Client currency") {
                    ConvertedTotalRow(total: quote.total, currency: currency, conversion: conversion)
                }
            }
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
    let calculator: QuoteCalculator
    let currency: String

    var body: some View {
        Section("Total") {
            LabeledContent("Subtotal", value: calculator.subtotal, format: .currency(code: currency))
            if calculator.discountAmount > 0 {
                LabeledContent("Discount \(calculator.discountPercent.formatted(.number.precision(.fractionLength(0...1))))%") {
                    Text(-calculator.discountAmount, format: .currency(code: currency))
                }
            }
            if let vatPercent = calculator.vatPercent {
                LabeledContent("VAT \(vatPercent.formatted())%", value: calculator.vat, format: .currency(code: currency))
            }
            LabeledContent("Total") {
                Text(calculator.total, format: .currency(code: currency))
                    .bold()
            }
            if calculator.depositPercent > 0 {
                LabeledContent(
                    "Deposit \(calculator.depositPercent.formatted())%",
                    value: calculator.deposit,
                    format: .currency(code: currency)
                )
            }
        }
    }
}

/// The total in the client's currency and the rate behind it, shared by the quote sheet and the saved quote.
struct ConvertedTotalRow: View {
    /// The total in the producer's currency.
    let total: Decimal
    let currency: String
    let conversion: ClientConversion

    var body: some View {
        LabeledContent {
            Text(conversion.convert(total), format: .currency(code: conversion.currency))
                .bold()
        } label: {
            Text("Total in \(conversion.currency)")
            Text("1 \(currency) = \(conversion.rate.formatted()) \(conversion.currency), rate of \(conversion.rateDate.formatted(date: .abbreviated, time: .omitted))")
        }
    }
}

#Preview("Own currency") {
    let quote = Quote(clientName: "Nora Lane", projectTitle: "Midnight Drive")
    quote.items = [
        QuoteItem(serviceID: UUID(), name: "Mixing", price: 300, includedRevisions: 2),
        QuoteItem(serviceID: UUID(), name: "Mastering", price: 120, includedRevisions: 1)
    ]
    quote.chargesVAT = false
    quote.total = 420
    quote.currency = "EUR"
    quote.terms = "50% deposit before the session. Two revisions included."
    return NavigationStack {
        QuoteDetailView(quote: quote)
    }
    .modelContainer(for: Quote.self, inMemory: true)
}

#Preview("Client currency") {
    let quote = Quote(clientName: "Jay Brooks", projectTitle: "Northern Lights")
    quote.items = [
        QuoteItem(serviceID: UUID(), name: "Recording", price: 250, includedRevisions: 0),
        QuoteItem(serviceID: UUID(), name: "Mixing", price: 300, includedRevisions: 2)
    ]
    quote.vatPercent = 19
    quote.discountAmount = 50
    quote.total = 595
    quote.depositPercent = 50
    quote.currency = "EUR"
    quote.clientConversion = ClientConversion(currency: "USD", rate: 1.1206, rateDate: .now)
    return NavigationStack {
        QuoteDetailView(quote: quote)
    }
    .modelContainer(for: Quote.self, inMemory: true)
}
