import SwiftUI
import CuktechCore

struct ModeSelectionCards: View {
    @ObservedObject var model: PanelModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 9) {
                if model.busy { ProgressView().controlSize(.small) }
                Text(model.busy ? "设备正在切换模式…" : !model.snapshot.connected ? "连接充电器后选择模式"
                     : model.snapshot.sceneMode == 0 ? "等待设备回读充电模式" : "当前 · " + SceneMode.name(model.snapshot.sceneMode))
                    .font(Theme.medium.weight(.medium))
                Spacer(minLength: 0)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 12)], spacing: 12) {
                ForEach(SceneMode.all, id: \.value) { mode in
                    let selected = model.snapshot.connected && model.snapshot.sceneMode == mode.value
                    Button { model.setScene(mode.value) } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(mode.name).font(Theme.large.weight(.semibold))
                                Spacer(minLength: 12)
                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selected ? Color.accentColor : .secondary.opacity(0.35))
                                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
                            }
                            Text(mode.hint).font(Theme.medium).foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(18).frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                        .background(selected ? Color.accentColor.opacity(0.065) : Theme.card,
                                    in: RoundedRectangle(cornerRadius: 15))
                        .overlay(RoundedRectangle(cornerRadius: 15)
                            .stroke(selected ? Color.accentColor.opacity(0.55) : Theme.border, lineWidth: selected ? 1.4 : 1))
                        .contentShape(RoundedRectangle(cornerRadius: 15))
                    }
                    .buttonStyle(.plain).disabled(!model.snapshot.connected || model.busy)
                    .accessibilityLabel(mode.name + "，" + mode.hint + (selected ? "，当前模式" : ""))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: model.snapshot.sceneMode)
        }
    }
}
