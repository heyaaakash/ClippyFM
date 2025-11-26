import SwiftUI

struct GlassBackground: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow
    var state: NSVisualEffectView.State = .active
    var emphasize: Bool = false

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        view.isEmphasized = emphasize
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = state
        nsView.isEmphasized = emphasize
    }
}

extension View {
    func glassBackground(material: NSVisualEffectView.Material = .hudWindow, 
                         blendingMode: NSVisualEffectView.BlendingMode = .behindWindow) -> some View {
        self.background(GlassBackground(material: material, blendingMode: blendingMode))
    }
}
