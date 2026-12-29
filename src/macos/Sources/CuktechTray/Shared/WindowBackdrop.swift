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

// MARK: - 统一毛玻璃材质与微交互动效体系

/// 悬浮浮窗与独立引导卡片共用的液态毛玻璃外壳。
struct GlassFloatingShellModifier: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(.ultraThinMaterial, in: shape)
            .background(Color(nsColor: .windowBackgroundColor).opacity(0.24), in: shape)
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.48),
                            Color.white.opacity(0.14),
                            Color.primary.opacity(0.10)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            )
            .shadow(color: .black.opacity(0.22), radius: 20, x: 0, y: 10)
            .shadow(color: .black.opacity(0.08), radius: 3, x: 0, y: 1)
            .materialActiveAppearance(.active)
    }
}

/// 浮窗与页面内部使用的通透半磨砂分组卡片。
struct GlassInsetCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 14
    var highlightColor: Color? = nil

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let borderGradient: LinearGradient = if let highlightColor {
            LinearGradient(
                colors: [highlightColor.opacity(0.68), highlightColor.opacity(0.32)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            LinearGradient(
                colors: [Color.white.opacity(0.32), Theme.border],
                startPoint: .top,
                endPoint: .bottom
            )
        }

        content
            .background(.thinMaterial.opacity(0.58), in: shape)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.14), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: shape
            )
            .overlay(shape.strokeBorder(borderGradient, lineWidth: highlightColor != nil ? 1.5 : 1))
    }
}

/// 所有 `.popover` 菜单共用的毛玻璃背景与弹出弹性入场动效（全局禁用系统蓝框聚焦高亮）。
struct PopoverGlassContainerModifier: ViewModifier {
    let width: CGFloat
    @ViewState private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .focusEffectDisabled(true)
            .frame(width: width)
            .background(.ultraThinMaterial)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.16), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .materialActiveAppearance(.active)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.90, anchor: .top)
            .offset(y: appeared || reduceMotion ? 0 : -10)
            .opacity(appeared || reduceMotion ? 1 : 0.01)
            .task {
                if reduceMotion {
                    appeared = true
                } else {
                    try? await Task.sleep(for: .milliseconds(16))
                    guard !Task.isCancelled else { return }
                    withAnimation(AppleMotion.surface(reduceMotion)) {
                        appeared = true
                    }
                }
            }
            .onDisappear {
                appeared = false
            }
    }
}

/// 统一按压回弹按钮样式，给面板折叠项、设备选择和动作按钮一致的物理阻尼手感。
struct TactilePressButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.965

    func makeBody(configuration: Configuration) -> some View {
        TactilePressBody(configuration: configuration, scale: scale)
    }

    private struct TactilePressBody: View {
        let configuration: Configuration
        let scale: CGFloat
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .scaleEffect(!reduceMotion && configuration.isPressed ? scale : 1.0)
                .opacity(!reduceMotion && configuration.isPressed ? 0.88 : 1.0)
                .contentShape(Rectangle())
                .animation(AppleMotion.press(reduceMotion), value: configuration.isPressed)
                .focusEffectDisabled(true)
        }
    }
}

extension View {
    func glassFloatingShell(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassFloatingShellModifier(cornerRadius: cornerRadius))
    }

    func glassInsetCard(cornerRadius: CGFloat = 14, highlightColor: Color? = nil) -> some View {
        modifier(GlassInsetCardModifier(cornerRadius: cornerRadius, highlightColor: highlightColor))
    }

    func popoverGlassContainer(width: CGFloat) -> some View {
        modifier(PopoverGlassContainerModifier(width: width))
    }
}
