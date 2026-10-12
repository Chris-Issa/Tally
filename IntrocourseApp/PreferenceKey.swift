//
//  PreferenceKey.swift
//  IntrocourseApp
//
//  Created by CBI on 11.10.26.
//

// Keys for the producer's preferences, shared by every view that reads them.
enum PreferenceKey {
    static let preferredCurrency = "preferredCurrency"
    static let chargesVAT = "chargesVAT"
    static let vatPercent = "vatPercent"
    static let terms = "terms"
    static let depositPercent = "depositPercent"
}
