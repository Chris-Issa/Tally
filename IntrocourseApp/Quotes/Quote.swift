//
//  Quote.swift
//  IntrocourseApp
//
//  Created by CBI on 10.10.26.
//

import Foundation
import SwiftData

@Model
class Quote {
    var id: UUID
    var clientName: String
    var projectTitle: String = ""
    var extraFields: [ExtraField] = []
    var items: [QuoteItem] = []
    var chargesVAT = true
    var vatPercent: Decimal = 0
    var discountAmount: Decimal = 0
    // Saved as it was when the quote was created, so it matches what the client received.
    var total: Decimal = 0
    var terms: String = ""
    var depositPercent: Decimal = 0
    // The producer's currency when the quote was saved, so a later change in Settings never changes it.
    // Empty only for quotes saved before currencies were stored.
    var currency: String?
    // Set only when the client pays in another currency and the rate had loaded.
    var clientConversion: ClientConversion?
    var date: Date

    init(clientName: String, projectTitle: String = "", date: Date = .now) {
        self.id = UUID()
        self.clientName = clientName
        self.projectTitle = projectTitle
        self.date = date
    }
}

struct QuoteItem: Codable, Identifiable {
    var id = UUID()
    var serviceID: UUID
    var name: String
    var price: Decimal
    var includedRevisions: Int
}

/// The client's currency and the rate from the producer's currency to it, on the day of that rate.
/// Kept together, so a quote has all three or none.
struct ClientConversion: Codable {
    var currency: String
    var rate: Decimal
    var rateDate: Date

    /// An amount in the client's currency. Worked out from the rate instead of saved, so it always matches it.
    func convert(_ amount: Decimal) -> Decimal {
        amount * rate
    }
}

struct ExtraField: Codable, Identifiable {
    var id = UUID()
    var label = ""
    var value = ""
}
