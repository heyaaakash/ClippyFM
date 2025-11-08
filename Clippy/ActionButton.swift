import SwiftUI

/// Compact circular action button used in ClipboardItemRow.
/// - Size: 36x36, circular, SF Symbol centered.
/// - Parameters: icon (SF Symbol), bgColor, accessibilityLabel, destructive flag, action closure.
struct ActionButton: View {
    let icon: String
    let bgColor: Color
    let accessibilityLabel: String
    var destructive: Bool = false
    var action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(bgColor)
                )
        }
        .buttonStyle(.plain)
        .scaleEffect(hovering ? 1.06 : 1.0)
        .shadow(color: Color.black.opacity(hovering ? 0.2 : 0.12), radius: hovering ? 8 : 6, x: 0, y: hovering ? 4 : 2)
        .onHover { hover in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                hovering = hover
            }
        }
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityAddTraits(.isButton)
    }
}
