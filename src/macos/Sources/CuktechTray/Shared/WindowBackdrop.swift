import AppKit
import SwiftUI

/// 窗口共用一层系统模糊，内容卡片只负责对比度。
struct WindowBackdrop: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .underWindowBackground
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow
    var state: NSVisualEffectView.State = .followsWindowActiveState
    var clearsWindowBackground = true

    final class EffectView: NSVisualEffectView {
        var clearsWindowBackground = true

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            updateWindowBackground()
        }

        func updateWindowBackground() {
            guard clearsWindowBackground, window?.styleMask.contains(.fullSizeContentView) == true else { return }
            window?.isOpaque = false
            window?.backgroundColor = .clear
        }
    }

    func makeNSView(context: Context) -> EffectView {
        let view = EffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        view.clearsWindowBackground = clearsWindowBackground
        return view
    }

    func updateNSView(_ view: EffectView, context: Context) {
        let previousClearsWindowBackground = view.clearsWindowBackground
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        view.clearsWindowBackground = clearsWindowBackground
        if previousClearsWindowBackground != clearsWindowBackground {
            if clearsWindowBackground {
                view.updateWindowBackground()
            } else if view.window?.styleMask.contains(.fullSizeContentView) == true {
                view.window?.isOpaque = true
                view.window?.backgroundColor = .windowBackgroundColor
            }
        }
    }
}
