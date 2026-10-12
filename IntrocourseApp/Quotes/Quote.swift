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

struct ExtraField: Codable, Identifiable {
    var id = UUID()
    var label = ""
    var value = ""
}
