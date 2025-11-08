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

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                            .stroke(isSelected ? Color.accentColor : UITheme.borderColor, lineWidth: isSelected ? 1.5 : UITheme.borderWidth)
                    )
                    .background(
                        RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                            .fill(interactive ? Color.primary.opacity(0.1) : Color.clear)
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
