import SwiftUI

/// Keyboard hints overlay showing available keyboard shortcuts
/// Displays in a subtle, non-intrusive way in the UI
struct KeyboardHintsView: View {
    let isVisible: Bool
    let position: Position
    
    enum Position {
        case topRight
        case bottomRight
        case topLeft
    }
    
    var body: some View {
        if isVisible {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: "keyboard.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 12) {
                            Label("⌘1–⌘9", systemImage: "")
                                .font(.caption2.monospaced().weight(.semibold))
                            Text("Copy item")
                                .font(.caption2)
                        }
                        
                        HStack(spacing: 12) {
                            Label("↵", systemImage: "")
                                .font(.caption2.monospaced().weight(.semibold))
                            Text("Copy selected")
                                .font(.caption2)
                        }
                        
                        HStack(spacing: 12) {
                            Label("P", systemImage: "")
                                .font(.caption2.monospaced().weight(.semibold))
                            Text("Pin/Unpin")
                                .font(.caption2)
                        }
                        
                        HStack(spacing: 12) {
                            Label("⌫", systemImage: "")
                                .font(.caption2.monospaced().weight(.semibold))
                            Text("Delete")
                                .font(.caption2)
                        }
                        
                        HStack(spacing: 12) {
                            Label("Esc", systemImage: "")
                                .font(.caption2.monospaced().weight(.semibold))
                            Text("Close")
                                .font(.caption2)
                        }
                    }
                }
                .padding(10)
                .background(Color.black.opacity(0.75))
                .cornerRadius(8)
                .foregroundColor(.white)
                .transition(.opacity.combined(with: .move(edge: positionEdge)))
            }
            .zIndex(999)
        }
    }
    
    private var positionEdge: Edge {
        switch position {
        case .topRight, .topLeft:
            return .top
        case .bottomRight:
            return .bottom
        }
    }
}

/// Compact keyboard hint badge for inline display
struct KeyboardHintBadge: View {
    let hint: String
    let action: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(hint)
                .font(.caption.monospaced().weight(.semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color.black.opacity(0.6))
                .cornerRadius(4)
            
            if let action = action {
                Text(action)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#if !CLIPPYFM_CLI
#Preview {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()
        
        VStack(alignment: .leading, spacing: 20) {
            KeyboardHintsView(isVisible: true, position: .topRight)
            
            Spacer()
            
            HStack {
                KeyboardHintBadge(hint: "1", action: "Copy")
                KeyboardHintBadge(hint: "P", action: "Pin")
                Spacer()
            }
        }
        .padding()
    }
}
#endif
