import SwiftUI

struct ContentView: View {
    var body: some View {
        List(["Robin", "Blackbird"], id: \.self) { bird in
            BirdRow(name: bird)
        }
    }
}

#Preview {
    ContentView()
}
