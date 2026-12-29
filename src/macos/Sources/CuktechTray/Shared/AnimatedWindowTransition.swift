#if os(macOS)
import AppKit
import QuartzCore

/// 独立原生窗口统一的弹出与关闭过渡（显式驱动 Core Animation + NSAnimationContext，不受系统减弱动态效果影响）。
enum AnimatedWindowTransition {
    static func present(_ window: NSWindow) {
        window.alphaValue = 0
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        if let contentView = window.contentView {
            contentView.wantsLayer = true
            contentView.layoutSubtreeIfNeeded()
            if let layer = contentView.layer {
                layer.removeAnimation(forKey: "windowCloseTransform")
                layer.removeAnimation(forKey: "windowPresentTransform")
                let startTransform = centerScaledTransform(scale: 0.95, offsetY: -8, in: contentView, layer: layer)
                let anim = CABasicAnimation(keyPath: "transform")
                anim.fromValue = NSValue(caTransform3D: startTransform)
                anim.toValue = NSValue(caTransform3D: CATransform3DIdentity)
                anim.duration = 0.24
                anim.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
                layer.transform = CATransform3DIdentity
                layer.add(anim, forKey: "windowPresentTransform")
            }
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
            window.animator().alphaValue = 1
        }
    }

    static func close(_ window: NSWindow, completion: @escaping () -> Void) {
        if let contentView = window.contentView {
            contentView.wantsLayer = true
            if let layer = contentView.layer {
                layer.removeAnimation(forKey: "windowPresentTransform")
                let currentTransform = layer.presentation()?.transform ?? layer.transform
                let targetTransform = centerScaledTransform(scale: 0.95, offsetY: -6, in: contentView, layer: layer)
                let anim = CABasicAnimation(keyPath: "transform")
                anim.fromValue = NSValue(caTransform3D: currentTransform)
                anim.toValue = NSValue(caTransform3D: targetTransform)
                anim.duration = 0.18
                anim.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
                layer.transform = targetTransform
                layer.add(anim, forKey: "windowCloseTransform")
            }
        }

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.18
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
            window.animator().alphaValue = 0
        }, completionHandler: {
            DispatchQueue.main.async {
                if let layer = window.contentView?.layer {
                    layer.removeAllAnimations()
                    layer.transform = CATransform3DIdentity
                }
                window.orderOut(nil)
                window.alphaValue = 1
                completion()
            }
        })
    }

    private static func centerScaledTransform(scale: CGFloat, offsetY: CGFloat, in view: NSView, layer: CALayer) -> CATransform3D {
        let anchor = layer.anchorPoint
        let dx = view.bounds.width * (0.5 - anchor.x)
        let dy = view.bounds.height * (0.5 - anchor.y)
        let flipped = layer.isGeometryFlipped || view.isFlipped
        let signedOffsetY = flipped ? -offsetY : offsetY

        var transform = CATransform3DMakeTranslation(dx, dy + signedOffsetY, 0)
        transform = CATransform3DScale(transform, scale, scale, 1)
        transform = CATransform3DTranslate(transform, -dx, -dy, 0)
        return transform
    }
}
#endif
