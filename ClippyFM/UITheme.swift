import SwiftUI

enum UITheme {
    // MARK: - Metrics
    static let cornerRadius: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 20
    static let cardPaddingHorizontal: CGFloat = 12
    static let cardPaddingVertical: CGFloat = 10
    static let borderWidth: CGFloat = 1
    
    // MARK: - Colors
    static let borderColor = Color(nsColor: .separatorColor)
    static let highlightOpacity: Double = 0.08
    
    static var cardBackground: Color {
        Color(nsColor: .controlBackgroundColor).opacity(0.5)
    }
    
    static var secondaryBackground: Color {
        Color(nsColor: .windowBackgroundColor)
    }
    
    // MARK: - Shadows
    static let shadowRadius: CGFloat = 4
    static let shadowY: CGFloat = 2
    static let shadowColor = Color.black.opacity(0.1)
    
    static let hoverShadowRadius: CGFloat = 8
    static let hoverShadowY: CGFloat = 4
    static let hoverShadowColor = Color.black.opacity(0.15)
    
    // MARK: - Animation
    static let hoverAnimation = Animation.spring(response: 0.3, dampingFraction: 0.7)
    static let defaultTransition = AnyTransition.opacity.combined(with: .scale(scale: 0.95))
}

struct CardStyle: ViewModifier {
    var isSelected: Bool = false
    var interactive: Bool = false
    @State private var isHovered: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let fillColor: Color = {
            if colorScheme == .dark {
                return Color.white.opacity(isSelected ? 0.15 : (isHovered && interactive ? 0.1 : 0.05))
            } else {
                return Color.black.opacity(isSelected ? 0.1 : (isHovered && interactive ? 0.05 : 0.02))
            }
        }()
        
        let strokeColor: Color = {
            if isSelected { return Color.accentColor }
            if isHovered && interactive { return Color.primary.opacity(0.2) }
            return UITheme.borderColor.opacity(0.5)
        }()

        return content
            .background(
                RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                    .fill(fillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: UITheme.cornerRadius, style: .continuous)
                    .stroke(strokeColor, lineWidth: isSelected ? 1.5 : UITheme.borderWidth)
            )
            .shadow(
                color: (isHovered && interactive) ? UITheme.hoverShadowColor : Color.clear,
                radius: (isHovered && interactive) ? UITheme.hoverShadowRadius : 0,
                x: 0,
                y: (isHovered && interactive) ? UITheme.hoverShadowY : 0
            )
            .scaleEffect((isHovered && interactive) ? 1.01 : 1.0)
            .onHover { hovering in
                if interactive {
                    withAnimation(UITheme.hoverAnimation) {
                        isHovered = hovering
                    }
                }
            }
    }
}

extension View {
    func cardStyle(isSelected: Bool = false, interactive: Bool = false) -> some View {
        modifier(CardStyle(isSelected: isSelected, interactive: interactive))
    }
    
    /// Applies the standard app font style
    func appFont(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> some View {
        self.font(.system(style, design: .default).weight(weight))
    }
}
