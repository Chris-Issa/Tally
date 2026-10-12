import SwiftUI
import SwiftData

struct ServicesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Service.name), SortDescriptor(\Service.detail)]) private var services: [Service]
    @State private var showingAddService = false
    @State private var serviceToEdit: Service?
    @State private var toastMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if services.isEmpty {
                    ContentUnavailableView {
                        Label("Add your services", systemImage: "slider.horizontal.3")
                    } description: {
                        Text("Set your services and prices once,\n then reuse them in every quote.")
                    }
                } else {
                    List(services) { service in
                        ServiceRow(service: service)
                            .swipeActions(edge: .trailing) {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    modelContext.delete(service)
                                    toastMessage = "Service deleted"
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button("Edit", systemImage: "pencil") {
                                    serviceToEdit = service
                                }
                                .tint(.blue)
                            }
                    }
                }
            }
            .navigationTitle("Services")
            .toolbar {
                Button("Add service", systemImage: "plus") {
                    showingAddService = true
                }
            }
            .sheet(isPresented: $showingAddService) {
                AddServiceView { toastMessage = "Service added" }
            }
            .sheet(item: $serviceToEdit) { service in
                AddServiceView(service: service) { toastMessage = "Service updated" }
            }
        }
        .toast($toastMessage)
    }
}

struct ServiceRow: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
        let service: Service

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(service.name)
                    .font(.headline)
                if !service.detail.isEmpty {
                    Text(service.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text("\(service.includedRevisions) included revisions")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(service.price, format: .currency(code: preferredCurrency))
        }
    }
}

#Preview {
    ServicesView()
        .modelContainer(for: Service.self, inMemory: true)
}
