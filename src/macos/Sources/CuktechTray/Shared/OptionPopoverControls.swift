#if os(macOS)
import SwiftUI
import CuktechCore

/// 统一的选项弹出触发器：圆角背景、悬停反馈与单枚旋转箭头，点击展开独立 `.popover` 界面。
struct OptionPopoverTrigger<LabelContent: View>: View {
    @Binding var isPresented: Bool
    var disabled = false
    var fullWidth = false
    @ViewBuilder let label: () -> LabelContent
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.84)) {
                isPresented.toggle()
            }
        } label: {
            HStack(spacing: 6) {
                label()
                if fullWidth { Spacer(minLength: 4) }
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isPresented ? Color.accentColor : .secondary)
                    .rotationEffect(.degrees(isPresented ? 180 : 0))
                    .animation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.82), value: isPresented)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: fullWidth ? .infinity : nil, alignment: .leading)
            .background(
                isPresented
                    ? Color.accentColor.opacity(0.10)
                    : (isHovered ? Theme.cardOn : Color.primary.opacity(0.045)),
                in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isPresented ? Color.accentColor.opacity(0.50) : Theme.border, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.55 : 1.0)
        .onHover { hovering in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.14)) {
                isHovered = hovering
            }
        }
    }
}

/// 独立选项弹出面板中的单行交互条目。
struct OptionPopoverRow<Leading: View>: View {
    let title: String
    var subtitle: String? = nil
    var badge: String? = nil
    var selected: Bool = false
    var tint: Color = .primary
    let action: () -> Void
    @ViewBuilder let leading: () -> Leading
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                leading()
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 12.5, weight: selected ? .semibold : .medium))
                        .foregroundStyle(tint)
                        .lineLimit(1)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 8)
                if let badge, !badge.isEmpty {
                    Text(badge)
                        .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.cardOn, in: Capsule())
                }
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(
                selected
                    ? Color.accentColor.opacity(0.11)
                    : (isHovered ? (tint == Theme.bad ? Theme.bad.opacity(0.10) : Theme.cardOn) : Color.clear),
                in: RoundedRectangle(cornerRadius: 8)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.12)) {
                isHovered = hovering
            }
        }
    }
}

extension OptionPopoverRow where Leading == EmptyView {
    init(title: String, subtitle: String? = nil, badge: String? = nil,
         selected: Bool = false, tint: Color = .primary, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.badge = badge
        self.selected = selected
        self.tint = tint
        self.action = action
        self.leading = { EmptyView() }
    }
}

/// 端口线材样式独立选项面板。
struct CableStylePickerPopover: View {
    let port: Int
    let currentValue: String
    let onSelect: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let portName = PortData.portName(port)
        let color = Theme.portColors[max(0, min(3, port - 1))]
        let options = CablePresets.options(for: port)
        let trimmed = currentValue.trimmingCharacters(in: .whitespacesAndNewlines)

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                RealisticPortSocket(portIndex: port, active: true, color: color, scale: 0.82)
                Text("\(portName) 线材样式")
                    .font(.system(size: 13, weight: .semibold))
                Spacer(minLength: 4)
                if !trimmed.isEmpty {
                    Button("清空") {
                        onSelect("")
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                ForEach(options) { item in
                    let swatch = Color(red: item.tintRGB.0, green: item.tintRGB.1, blue: item.tintRGB.2)
                    let isSelected = trimmed == item.id || trimmed == item.code
                    OptionPopoverRow(
                        title: item.code,
                        subtitle: item.material,
                        badge: item.spec,
                        selected: isSelected
                    ) {
                        onSelect(item.id)
                        dismiss()
                    } leading: {
                        Image(systemName: item.iconName)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(swatch.gradient, in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
        }
        .padding(14)
        .frame(width: 268)
        .font(Theme.small)
    }
}

/// 充电器硬件倒计时独立选项面板。
struct CountdownPickerPopover: View {
    let port: Int
    let currentMinutes: Int?
    let onSelect: (Int) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let portName = PortData.portName(port)
        let color = Theme.portColors[max(0, min(3, port - 1))]
        let active = (currentMinutes ?? 0) > 0

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                RealisticPortSocket(portIndex: port, active: active, color: color, scale: 0.82)
                Text("\(portName) 定时断电")
                    .font(.system(size: 13, weight: .semibold))
                Spacer(minLength: 4)
            }

            Divider()

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(CountdownOption.all, id: \.self) { minutes in
                    let selected = currentMinutes == minutes
                    Button {
                        onSelect(minutes)
                        dismiss()
                    } label: {
                        Text(CountdownOption.label(minutes))
                            .font(.system(size: 12, weight: selected ? .semibold : .medium).monospacedDigit())
                            .foregroundStyle(selected ? Color.accentColor : .primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                selected ? Color.accentColor.opacity(0.12) : Theme.card,
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(selected ? Color.accentColor.opacity(0.55) : Theme.border, lineWidth: 1)
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .frame(width: 244)
        .font(Theme.small)
    }
}
#endif
