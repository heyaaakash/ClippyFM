import SwiftUI

enum UITheme {
    static let cornerRadius: CGFloat = 10
    static let cardPaddingHorizontal: CGFloat = 12
    static let cardPaddingVertical: CGFloat = 10
    static let borderColor = Color(nsColor: .separatorColor)
    static let borderWidth: CGFloat = 1
    static let highlightOpacity: Double = 0.08
}

struct CardStyle: ViewModifier {
    var isSelected: Bool = false
    var interactive: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let fillColor: Color = {
            // Slightly darker card fill when in dark mode to improve contrast
            if colorScheme == .dark {
                return Color.black.opacity(0.32)
            } else {
                return Color.white.opacity(0.5)
            }
        }()

        content
            .background(
                RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                    .fill(fillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                            .stroke(isSelected ? Color.accentColor : UITheme.borderColor, lineWidth: isSelected ? 1.5 : UITheme.borderWidth)
                    )
                    .background(
                        RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                            .fill(interactive ? (colorScheme == .dark ? Color.white.opacity(0.02) : Color.primary.opacity(0.1)) : Color.clear)
                    )
            )
            .cornerRadius(UITheme.cornerRadius)
            .opacity(interactive ? 2.0 : 0.95)
    }
}

extension View {
    func cardStyle(isSelected: Bool = false, interactive: Bool = false) -> some View {
        modifier(CardStyle(isSelected: isSelected, interactive: interactive))
    }
}
