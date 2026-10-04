import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            NavigationLink("Browse birds") {
                BirdListView()
            }
        }
    }
}

#Preview {
    ContentView()
}
