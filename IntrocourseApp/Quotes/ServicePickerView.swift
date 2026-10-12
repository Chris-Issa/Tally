//
//  ServicePickerView.swift
//  IntrocourseApp
//
//  Created by CBI on 10.10.26.
//

import SwiftUI
import SwiftData

struct ServicePickerView: View {
    @Query(sort: [SortDescriptor(\Service.name), SortDescriptor(\Service.detail)]) private var services: [Service]
    @Binding var items: [QuoteItem]

    var body: some View {
        List(services) { service in
            Button {
                toggle(service)
            } label: {
                HStack {
                    ServiceRow(service: service)
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .opacity(isPicked(service) ? 1 : 0)
                        .accessibilityLabel("Selected")
                        .accessibilityHidden(!isPicked(service))
                }
            }
            .foregroundStyle(.primary)
        }
        .overlay {
            if services.isEmpty {
                ContentUnavailableView {
                    Label("No services yet", systemImage: "slider.horizontal.3")
                } description: {
                    Text("Add your services in the Services tab.")
                }
            }
        }
        .navigationTitle("Add Services")
    }

    private func isPicked(_ service: Service) -> Bool {
        items.contains { $0.serviceID == service.id }
    }

    private func toggle(_ service: Service) {
        if let index = items.firstIndex(where: { $0.serviceID == service.id }) {
            items.remove(at: index)
        } else {
            items.append(QuoteItem(serviceID: service.id, name: service.name, price: service.price, includedRevisions: service.includedRevisions))
        }
    }
}
