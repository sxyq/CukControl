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
            withAnimation(AppleMotion.control(reduceMotion)) {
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
                    .animation(AppleMotion.control(reduceMotion), value: isPresented)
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
        .buttonStyle(TactilePressButtonStyle())
        .disabled(disabled)
        .opacity(disabled ? 0.55 : 1.0)
        .onHover { hovering in
            withAnimation(AppleMotion.hover(reduceMotion)) {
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
        .buttonStyle(TactilePressButtonStyle(scale: 0.985))
        .onHover { hovering in
            withAnimation(AppleMotion.hover(reduceMotion)) {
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
                    let isSelected = trimmed == item.id || trimmed == item.code
                    OptionPopoverRow(
                        title: item.code,
                        subtitle: "\(item.material) · \(item.textureTag)",
                        badge: item.spec,
                        selected: isSelected
                    ) {
                        onSelect(item.id)
                        dismiss()
                    } leading: {
                        RealisticCableSwatch(kind: item.materialKind, showConnectorCap: true)
                            .frame(width: 48, height: 24)
                    }
                }
            }
        }
        .padding(14)
        .popoverGlassContainer(width: 304)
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
                    CountdownOptionCell(
                        title: CountdownOption.label(minutes),
                        selected: currentMinutes == minutes
                    ) {
                        onSelect(minutes)
                        dismiss()
                    }
                }
            }
        }
        .padding(14)
        .popoverGlassContainer(width: 244)
        .font(Theme.small)
    }
}

private struct CountdownOptionCell: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: selected ? .semibold : .medium).monospacedDigit())
                .foregroundStyle(selected ? Color.accentColor : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(
                    selected
                        ? Color.accentColor.opacity(0.14)
                        : (isHovered ? Theme.cardOn : Theme.card),
                    in: RoundedRectangle(cornerRadius: 8)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(
                            selected
                                ? Color.accentColor.opacity(0.55)
                                : (isHovered ? Color.accentColor.opacity(0.25) : Theme.border),
                            lineWidth: 1
                        )
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.94))
        .onHover { inside in
            withAnimation(AppleMotion.hover(reduceMotion)) {
                isHovered = inside
            }
        }
    }
}

/// 全应用统一的分段胶囊切换控件：通过单枚持久化测量滑块确保点击切换时物理位移跟手，
/// 同时不把动画事务透传给外部图表，避免与曲线揭幕动画冲突。
struct UnifiedSegmentedControl<Value: Hashable>: View {
    let items: [Value]
    let selection: Value
    var horizontalPadding: CGFloat = 10
    var height: CGFloat = 23
    var fontSize: CGFloat = 12
    var fixedWidth: CGFloat? = nil
    let label: (Value) -> String
    var systemImage: ((Value) -> String?)? = nil
    let onSelect: (Value) -> Void

    @ViewState private var visualSelection: Value
    @ViewState private var hoveredItem: Value?
    @ViewState private var itemFrames: [Int: CGRect] = [:]
    @ViewState private var hasMeasuredFrames = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        items: [Value],
        selection: Value,
        horizontalPadding: CGFloat = 10,
        height: CGFloat = 23,
        fontSize: CGFloat = 12,
        fixedWidth: CGFloat? = nil,
        label: @escaping (Value) -> String,
        systemImage: ((Value) -> String?)? = nil,
        onSelect: @escaping (Value) -> Void
    ) {
        self.items = items
        self.selection = selection
        self.horizontalPadding = horizontalPadding
        self.height = height
        self.fontSize = fontSize
        self.fixedWidth = fixedWidth
        self.label = label
        self.systemImage = systemImage
        self.onSelect = onSelect
        _visualSelection = ViewState(initialValue: selection)
    }

    var body: some View {
        let pillAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)

        HStack(spacing: 2) {
            ForEach(Array(items.enumerated()), id: \.element) { idx, item in
                let selected = visualSelection == item
                let hovered = hoveredItem == item && !selected
                Button {
                    withAnimation(pillAnim) {
                        visualSelection = item
                    }
                    onSelect(item)
                } label: {
                    HStack(spacing: 4) {
                        if let icon = systemImage?(item) {
                            Image(systemName: icon)
                                .font(.system(size: max(10, fontSize - 1), weight: selected ? .semibold : .medium))
                        }
                        Text(label(item))
                            .fontWeight(selected ? .semibold : .medium)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, fixedWidth == nil ? horizontalPadding : 0)
                    .frame(width: fixedWidth, height: height)
                    .background {
                        if hovered {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.primary.opacity(0.055))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.94))
                .foregroundStyle(selected ? .primary : .secondary)
                .animation(pillAnim, value: visualSelection)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .named("segmentedTrack"))
                } action: { rect in
                    if rect.width > 0, itemFrames[idx] != rect {
                        itemFrames[idx] = rect
                        if !hasMeasuredFrames, itemFrames.count == items.count {
                            DispatchQueue.main.async { hasMeasuredFrames = true }
                        }
                    }
                }
                .onHover { inside in
                    withAnimation(hoverAnim) {
                        hoveredItem = inside ? item : (hoveredItem == item ? nil : hoveredItem)
                    }
                }
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .coordinateSpace(name: "segmentedTrack")
        .background(alignment: .topLeading) {
            if let activeIdx = items.firstIndex(of: visualSelection),
               let rect = itemFrames[activeIdx] {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.32), lineWidth: 0.75)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 2, y: 0.8)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                    .animation(hasMeasuredFrames ? pillAnim : nil, value: visualSelection)
                    .animation(hasMeasuredFrames ? pillAnim : nil, value: rect)
                    .allowsHitTesting(false)
            }
        }
        .font(.system(size: fontSize).monospacedDigit())
        .padding(2)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
        .onChange(of: selection) { _, next in
            guard visualSelection != next else { return }
            withAnimation(pillAnim) {
                visualSelection = next
            }
        }
    }
}
#endif
