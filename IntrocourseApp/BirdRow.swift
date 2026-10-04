import SwiftUI

struct BirdRow: View {
    let name: String

    var body: some View {
        Label(name, systemImage: "bird")
    }
}

#Preview {
    BirdRow(name: "Robin")
}
