//
//  AddServiceView.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import SwiftUI
import SwiftData

struct AddServiceView: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name: String
    @State private var price: Decimal?
    @State private var includedRevisions: Int
    @State private var detail: String

    private let service: Service?
    private let onSave: () -> Void

    init(service: Service? = nil, onSave: @escaping () -> Void = {}) {
        self.service = service
        self.onSave = onSave
        _name = State(initialValue: service?.name ?? "")
        _detail = State(initialValue: service?.detail ?? "")
        _price = State(initialValue: service?.price)
        _includedRevisions = State(initialValue: service?.includedRevisions ?? 2)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Details, optional", text: $detail)
                LabeledContent("Price in \(preferredCurrency)") {
                    TextField("0", value: $price, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                Stepper("Included revisions \(includedRevisions)", value: $includedRevisions, in: 0...12)
            }
            .navigationTitle(service == nil ? "New Service" : "Edit Service")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || price == nil)
                }
            }
        }
    }
    
    private func save() {
        guard let price else { return }
        if let service {
            service.name = name
            service.detail = detail
            service.price = price
            service.includedRevisions = includedRevisions
        } else {
            modelContext.insert(Service(name: name, detail: detail, price: price, includedRevisions: includedRevisions))
        }
        onSave()
        dismiss()
    }
}

#Preview {
    AddServiceView()
        .modelContainer(for: Service.self, inMemory: true)
}
