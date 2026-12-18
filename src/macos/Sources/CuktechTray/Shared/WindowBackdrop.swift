import AppKit
import SwiftUI

/// 窗口共用一层系统模糊，内容卡片只负责对比度。
struct WindowBackdrop: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .underWindowBackground

    final class EffectView: NSVisualEffectView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard window?.styleMask.contains(.fullSizeContentView) == true else { return }
            window?.isOpaque = false
            window?.backgroundColor = .clear
        }
    }

    func makeNSView(context: Context) -> EffectView {
        let view = EffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: EffectView, context: Context) {
        view.material = material
    }
}
