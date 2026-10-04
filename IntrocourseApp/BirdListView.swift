import SwiftUI

struct BirdListView: View {
    var body: some View {
        List(["Robin", "Blackbird"], id: \.self) { bird in
            Text(bird)
        }
        .navigationTitle("Birds")
    }
}

#Preview {
    NavigationStack {
        BirdListView()
    }
}
