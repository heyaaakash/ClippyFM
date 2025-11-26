import SwiftUI

struct KeyboardHintsFooter: View {
    var body: some View {
        HStack(spacing: 16) {
            HintItem(key: "⏎", action: "Paste")
            HintItem(key: "⌘C", action: "Copy")
            HintItem(key: "P", action: "Pin")
            HintItem(key: "⌫", action: "Delete")
            Spacer()
            HintItem(key: "Esc", action: "Close")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .overlay(
            Rectangle()
                .fill(UITheme.borderColor)
                .frame(height: 1)
                .frame(maxHeight: .infinity, alignment: .top)
        )
    }
}

struct HintItem: View {
    let key: String
    let action: String
    
    var body: some View {
        HStack(spacing: 4) {
            Text(key)
                .font(.caption2.weight(.bold))
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Color.primary.opacity(0.1))
                .cornerRadius(4)
            
            Text(action)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}
