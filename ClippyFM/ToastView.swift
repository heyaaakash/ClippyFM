import SwiftUI
import Combine

/// Toast notification component for brief feedback messages
struct ToastView: View {
    let message: String
    let type: ToastType
    let dismissAction: (() -> Void)?
    let actionTitle: String?
    let action: (() -> Void)?
    
    enum ToastType {
        case success
        case info
        case warning
        case error
        
        var icon: String {
            switch self {
            case .success:
                return "checkmark.circle.fill"
            case .info:
                return "info.circle.fill"
            case .warning:
                return "exclamationmark.circle.fill"
            case .error:
                return "xmark.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .success:
                return .green
            case .info:
                return .blue
            case .warning:
                return .orange
            case .error:
                return .red
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
            
            Spacer()

            if let actionTitle = actionTitle, let action = action {
                Button {
                    action()
                    dismissAction?()
                } label: {
                    Text(actionTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 8)
            }
            
            if dismissAction != nil {
                Button {
                    dismissAction?()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(type.color.opacity(0.9))
                .shadow(color: type.color.opacity(0.3), radius: 6, y: 2)
        )
        .padding(.horizontal, 16)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}

/// Toast container manager for displaying toasts
class ToastManager: ObservableObject {
    static let shared = ToastManager()
    
    @Published var toasts: [ToastItem] = []
    
    struct ToastItem: Identifiable {
        let id = UUID()
        let message: String
        let type: ToastView.ToastType
        let duration: TimeInterval
        let actionTitle: String?
        let action: (() -> Void)?
        
        init(message: String, type: ToastView.ToastType = .info, duration: TimeInterval = 2.5, actionTitle: String? = nil, action: (() -> Void)? = nil) {
            self.message = message
            self.type = type
            self.duration = duration
            self.actionTitle = actionTitle
            self.action = action
        }
    }
    
    func show(_ message: String, type: ToastView.ToastType = .info, duration: TimeInterval = 2.5, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        let toast = ToastItem(message: message, type: type, duration: duration, actionTitle: actionTitle, action: action)
        withAnimation(.easeInOut(duration: 0.15)) {
            toasts.append(toast)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            self.dismiss(toast)
        }
    }
    
    func dismiss(_ toast: ToastItem) {
        withAnimation(.easeInOut(duration: 0.15)) {
            toasts.removeAll { $0.id == toast.id }
        }
    }
}

/// Container view for displaying toasts
struct ToastContainer: View {
    @ObservedObject private var manager = ToastManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(manager.toasts) { toast in
                ToastView(
                    message: toast.message,
                    type: toast.type,
                    dismissAction: { manager.dismiss(toast) },
                    actionTitle: toast.actionTitle,
                    action: toast.action
                )
            }
            Spacer()
        }
        .padding(.vertical, 16)
    }
}

#if !CLIPPYFM_CLI
#Preview {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            ToastView(message: "Item copied to clipboard", type: .success, dismissAction: nil, actionTitle: nil, action: nil)
            ToastView(message: "Item pinned successfully", type: .info, dismissAction: nil, actionTitle: nil, action: nil)
            ToastView(message: "This is a warning message", type: .warning, dismissAction: nil, actionTitle: "Retry", action: {})
            ToastView(message: "An error occurred", type: .error, dismissAction: nil, actionTitle: nil, action: nil)
            
            Spacer()
        }
        .padding(.vertical, 20)
    }
}
#endif
