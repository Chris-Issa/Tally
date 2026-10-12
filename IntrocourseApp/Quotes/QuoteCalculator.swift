//
//  QuoteCalculator.swift
//  IntrocourseApp
//
//  Created by CBI on 11.10.26.
//

import Foundation

/// Works out a quote's subtotal, discount, VAT, and total, for both the quote sheet and the saved quote.
struct QuoteCalculator {
    let subtotal: Decimal
    let discountAmount: Decimal
    /// nil when no VAT is charged.
    let vatPercent: Decimal?

    init(items: [QuoteItem], discountAmount: Decimal, vatPercent: Decimal?) {
        subtotal = items.reduce(0) { $0 + $1.price }
        self.discountAmount = min(max(discountAmount, 0), subtotal)
        self.vatPercent = vatPercent
    }

    init(items: [QuoteItem], discountMode: DiscountMode, discountValue: Decimal?, vatPercent: Decimal?) {
        guard let discountValue else {
            self.init(items: items, discountAmount: 0, vatPercent: vatPercent)
            return
        }
        let subtotal = items.reduce(0) { $0 + $1.price }
        let amount = switch discountMode {
        case .percent: subtotal * discountValue / 100
        case .amount: discountValue
        // The final price is the total the client pays, so VAT is taken out before finding the discount.
        // A negative rate is treated as 0%, so the divisor is never zero.
        case .finalPrice: subtotal - discountValue / (1 + max(vatPercent ?? 0, 0) / 100)
        }
        self.init(items: items, discountAmount: amount, vatPercent: vatPercent)
    }

    var discountPercent: Decimal {
        subtotal > 0 ? discountAmount / subtotal * 100 : 0
    }

    var vat: Decimal {
        (subtotal - discountAmount) * (vatPercent ?? 0) / 100
    }

    var total: Decimal {
        subtotal - discountAmount + vat
    }
}
