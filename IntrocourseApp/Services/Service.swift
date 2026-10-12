//
//  Services.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import Foundation
import SwiftData

@Model
class Service {
    var id: UUID
    var name: String
    var detail: String = ""
    var price: Decimal
    var includedRevisions: Int

    init(name: String, detail: String = "", price: Decimal, includedRevisions: Int) {
        self.id = UUID()
        self.name = name
        self.detail = detail
        self.price = price
        self.includedRevisions = includedRevisions
    }
}
