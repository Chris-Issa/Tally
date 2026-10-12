import SwiftUI
import PopupView

extension View {
    /// Shows a short confirmation at the top that hides itself, and reads it out with VoiceOver.
    func toast(_ message: Binding<String?>) -> some View {
        popup(item: message) { message in
            Label(message, systemImage: "checkmark.circle.fill")
                .padding()
                .background(.regularMaterial, in: .capsule)
                .onAppear { AccessibilityNotification.Announcement(message).post() }
        } customize: {
            $0.type(.floater()).position(.top).autohideIn(2)
        }
    }
}
