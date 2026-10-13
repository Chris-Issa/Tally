import SwiftUI
import SwiftData

struct QuotesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Quote.date, order: .reverse) private var quotes: [Quote]
    @State private var showingAddQuote = false
    @State private var showingDeleteConfirmation = false
    @State private var quoteToDelete: Quote?
    @State private var toastMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if quotes.isEmpty {
                    ContentUnavailableView {
                        Label("Build a quote", systemImage: "square.and.pencil")
                    } description: {
                        Text("Pick the services for a song\nand see the total right away.")
                    }
                } else {
                    List(quotes) { quote in
                        NavigationLink {
                            QuoteDetailView(quote: quote)
                        } label: {
                            QuoteRow(quote: quote)
                        }
                        .swipeActions(edge: .trailing) {
                            Button("Delete", systemImage: "trash") {
                                quoteToDelete = quote
                                showingDeleteConfirmation = true
                            }
                            .tint(.red)
                        }
                    }
                    .alert(
                        "Delete this quote?",
                        isPresented: $showingDeleteConfirmation,
                        presenting: quoteToDelete
                    ) { quote in
                        Button("Cancel", role: .cancel) {}
                        Button("Delete Quote", role: .destructive) {
                            modelContext.delete(quote)
                            toastMessage = "Quote deleted"
                        }
                    } message: { _ in
                        Text("This quote will be permanently deleted. You can't undo this.")
                    }
                }
            }
            .navigationTitle("Quotes")
            .toolbar {
                Button("New Quote", systemImage: "square.and.pencil") {
                    showingAddQuote = true
                }
            }
            .sheet(isPresented: $showingAddQuote) {
                AddQuoteView { toastMessage = "Quote saved" }
            }
        }
        .toast($toastMessage)
    }
}

struct QuoteRow: View {
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    let quote: Quote

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(quote.projectTitle)
                    .font(.headline)
                if !quote.clientName.isEmpty {
                    Text(quote.clientName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(quote.date, format: .dateTime.day().month().year())
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(quote.total, format: .currency(code: quote.currency ?? preferredCurrency))
        }
    }
}

#Preview {
    QuotesView()
        .modelContainer(for: [Service.self, Quote.self], inMemory: true)
}
