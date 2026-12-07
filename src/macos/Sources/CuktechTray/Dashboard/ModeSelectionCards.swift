import SwiftUI
import CuktechCore

struct ModeSelectionCards: View {
    @ObservedObject var model: PanelModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let minimumFourColumnWidth: CGFloat = 4 * 136

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 9) {
                if model.busy { ProgressView().controlSize(.small) }
                Text(model.busy ? "设备正在切换模式…" : !model.snapshot.connected ? "连接充电器后选择模式"
                     : model.snapshot.sceneMode == 0 ? "等待设备回读充电模式" : "当前 · " + SceneMode.name(model.snapshot.sceneMode))
                    .font(Theme.medium.weight(.medium))
                Spacer(minLength: 0)
            }
            ViewThatFits(in: .horizontal) {
                options(columns: 4).frame(minWidth: minimumFourColumnWidth)
                options(columns: 2)
            }
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: model.snapshot.sceneMode)
        }
    }

    private func options(columns: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0) {
            ForEach(Array(SceneMode.all.enumerated()), id: \.offset) { entry in
                let mode = entry.element
                let selected = model.snapshot.connected && model.snapshot.sceneMode == mode.value
                option(mode, selected: selected, index: entry.offset, columns: columns)
            }
        }
    }

    private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool,
                        index: Int, columns: Int) -> some View {
        let rows = (SceneMode.all.count + columns - 1) / columns
        return Button { model.setScene(mode.value) } label: {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 0) {
                    ModeIcon(name: mode.name, color: selected ? .accentColor : .secondary)
                        .frame(height: 32, alignment: .topLeading)
                    Spacer(minLength: 24)
                    Text(mode.name).font(Theme.large.weight(.semibold))
                    Text(mode.hint).font(Theme.small).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading).lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                    Spacer(minLength: 24)
                }
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(Theme.medium)
                        .foregroundStyle(Color.accentColor)
                        .padding(12)
                        .accessibilityHidden(true)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: 13)
                        .fill(Color.accentColor.opacity(0.08))
                        .padding(1)
                }
            }
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(Color.accentColor.opacity(0.75), lineWidth: 1.4)
                        .padding(1)
                }
            }
            .overlay(alignment: .trailing) {
                if (index + 1) % columns != 0 {
                    Rectangle().fill(Theme.border).frame(width: 1)
                }
            }
            .overlay(alignment: .bottom) {
                if index / columns < rows - 1 {
                    Rectangle().fill(Theme.border).frame(height: 1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!model.snapshot.connected || model.busy)
        .accessibilityLabel(mode.name + "，" + mode.hint + (selected ? "，当前模式" : ""))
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
