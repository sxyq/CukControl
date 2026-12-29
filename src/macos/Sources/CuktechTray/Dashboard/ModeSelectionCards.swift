import SwiftUI
import CuktechCore

struct ModeSelectionCards: View {
    @ObservedObject var model: PanelModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 9) {
                if model.busy { ProgressView().controlSize(.small) }
                Text(model.busy ? "等待设备确认…" : !model.snapshot.connected ? "连接充电器后选择模式"
                     : model.snapshot.sceneMode == 0 ? "等待设备回读充电模式" : "设备已确认 · " + SceneMode.name(model.snapshot.sceneMode))
                    .font(Theme.medium.weight(.medium))
                Spacer(minLength: 0)
            }
            ViewThatFits(in: .horizontal) {
                options(columns: 4).frame(minWidth: 744, idealWidth: 744)
                options(columns: 2)
            }
            .animation(AppleMotion.control(reduceMotion), value: model.snapshot.sceneMode)
        }
    }

    private func options(columns: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: columns), spacing: 8) {
            ForEach(SceneMode.all, id: \.value) { mode in
                let selected = model.snapshot.connected && model.snapshot.sceneMode == mode.value
                option(mode, selected: selected)
            }
        }
    }

    private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool) -> some View {
        ModeOptionCard(
            name: mode.name,
            hint: mode.hint,
            selected: selected,
            disabled: !model.snapshot.connected || model.busy
        ) {
            withAnimation(AppleMotion.control(reduceMotion)) {
                model.setScene(mode.value)
            }
        }
    }
}

private struct ModeOptionCard: View {
    let name: String
    let hint: String
    let selected: Bool
    let disabled: Bool
    let action: () -> Void
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let controlAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)

        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    ModeIcon(name: name, color: selected ? .accentColor : (isHovered ? .primary : .secondary))
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(Theme.medium)
                            .foregroundStyle(Color.accentColor)
                            .transition(.scale(scale: 0.7).combined(with: .opacity))
                            .accessibilityHidden(true)
                    }
                }
                Text(name).font(Theme.large.weight(.semibold))
                Text(hint).font(Theme.small).foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading).lineSpacing(2)
                    .lineLimit(2, reservesSpace: true)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(
                selected
                    ? Color.accentColor.opacity(isHovered ? 0.14 : 0.10)
                    : (isHovered && !disabled ? Theme.cardOn : Theme.card),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        selected
                            ? Color.accentColor
                            : (isHovered && !disabled ? Color.accentColor.opacity(0.32) : Theme.border),
                        lineWidth: selected ? 1.5 : 1
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.97))
        .animation(controlAnim, value: selected)
        .onHover { inside in
            withAnimation(hoverAnim) {
                isHovered = inside
            }
        }
        .disabled(disabled)
        .accessibilityLabel(name + "，" + hint + (selected ? "，当前模式" : ""))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct ModeIcon: View {
    let name: String
    let color: Color

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 28, y: size.height / 28)
            var path = Path()
            switch name {
            case "AI":
                path.move(to: CGPoint(x: 12, y: 1.5))
                path.addCurve(to: CGPoint(x: 22.5, y: 12), control1: CGPoint(x: 13.5, y: 8.2), control2: CGPoint(x: 15.8, y: 10.3))
                path.addCurve(to: CGPoint(x: 12, y: 22.5), control1: CGPoint(x: 15.8, y: 13.7), control2: CGPoint(x: 13.5, y: 15.8))
                path.addCurve(to: CGPoint(x: 1.5, y: 12), control1: CGPoint(x: 10.3, y: 15.8), control2: CGPoint(x: 8.2, y: 13.7))
                path.addCurve(to: CGPoint(x: 12, y: 1.5), control1: CGPoint(x: 8.2, y: 10.3), control2: CGPoint(x: 10.3, y: 8.2))
                path.closeSubpath()
                context.fill(path, with: .color(color))

                path = Path()
                path.move(to: CGPoint(x: 23, y: 2))
                path.addCurve(to: CGPoint(x: 28, y: 7), control1: CGPoint(x: 23.7, y: 5.3), control2: CGPoint(x: 24.7, y: 6.3))
                path.addCurve(to: CGPoint(x: 23, y: 12), control1: CGPoint(x: 24.7, y: 7.7), control2: CGPoint(x: 23.7, y: 8.7))
                path.addCurve(to: CGPoint(x: 18, y: 7), control1: CGPoint(x: 22.3, y: 8.7), control2: CGPoint(x: 21.3, y: 7.7))
                path.addCurve(to: CGPoint(x: 23, y: 2), control1: CGPoint(x: 21.3, y: 6.3), control2: CGPoint(x: 22.3, y: 5.3))
                path.closeSubpath()
                context.fill(path, with: .color(color))
            case "数码生态":
                path.move(to: CGPoint(x: 14, y: 3))
                path.addLines([CGPoint(x: 26, y: 9.3), CGPoint(x: 14, y: 16), CGPoint(x: 2, y: 9.3)])
                path.closeSubpath()
                path.move(to: CGPoint(x: 2, y: 14))
                path.addLines([CGPoint(x: 14, y: 20.5), CGPoint(x: 26, y: 14)])
                path.move(to: CGPoint(x: 2, y: 18.8))
                path.addLines([CGPoint(x: 14, y: 25.5), CGPoint(x: 26, y: 18.8)])
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2.1, lineCap: .round, lineJoin: .round))
            case "单口":
                path.addRoundedRect(in: CGRect(x: 2, y: 8, width: 24, height: 12), cornerSize: CGSize(width: 6, height: 6), style: .circular)
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2.7, lineCap: .round, lineJoin: .round))
                path = Path()
                path.move(to: CGPoint(x: 8, y: 14))
                path.addLine(to: CGPoint(x: 20, y: 14))
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
            case "均衡":
                path.move(to: CGPoint(x: 14, y: 3))
                path.addLine(to: CGPoint(x: 14, y: 25))
                path.move(to: CGPoint(x: 8, y: 25))
                path.addLine(to: CGPoint(x: 20, y: 25))
                path.move(to: CGPoint(x: 3, y: 7))
                path.addLine(to: CGPoint(x: 25, y: 7))
                path.move(to: CGPoint(x: 7, y: 7))
                path.addLines([CGPoint(x: 1.5, y: 19), CGPoint(x: 12.5, y: 19)])
                path.closeSubpath()
                path.move(to: CGPoint(x: 21, y: 7))
                path.addLines([CGPoint(x: 15.5, y: 19), CGPoint(x: 26.5, y: 19)])
                path.closeSubpath()
                path.move(to: CGPoint(x: 1.5, y: 19))
                path.addQuadCurve(to: CGPoint(x: 12.5, y: 19), control: CGPoint(x: 7, y: 26))
                path.move(to: CGPoint(x: 15.5, y: 19))
                path.addQuadCurve(to: CGPoint(x: 26.5, y: 19), control: CGPoint(x: 21, y: 26))
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
            default:
                break
            }
        }
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
    }
}
