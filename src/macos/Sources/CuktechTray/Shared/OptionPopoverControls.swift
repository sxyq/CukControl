#if os(macOS)
import SwiftUI
import CuktechCore

/// 全局统一的弹出菜单按钮层：自带圆角触发器、旋转箭头、悬停与按压阻尼、毛玻璃弹层以及焦点蓝框禁用。
struct OptionPopoverButton<LabelContent: View, PopoverContent: View>: View {
    @Binding var isPresented: Bool
    var popoverWidth: CGFloat
    var arrowEdge: Edge = .bottom
    var disabled = false
    var fullWidth = false
    @ViewBuilder let label: () -> LabelContent
    @ViewBuilder let popoverContent: () -> PopoverContent

    var body: some View {
        OptionPopoverTrigger(
            isPresented: $isPresented,
            disabled: disabled,
            fullWidth: fullWidth,
            label: label
        )
        .popover(isPresented: $isPresented, arrowEdge: arrowEdge) {
            popoverContent()
                .popoverGlassContainer(width: popoverWidth)
        }
    }
}

/// 统一的选项弹出触发器：圆角背景、悬停反馈与单枚旋转箭头。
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
        .focusEffectDisabled(true)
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
        .focusEffectDisabled(true)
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
                    .focusEffectDisabled(true)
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
        .focusEffectDisabled(true)
        .onHover { inside in
            withAnimation(AppleMotion.hover(reduceMotion)) {
                isHovered = inside
            }
        }
    }
}

/// 由 `Animatable` 逐帧插值驱动的单枚持久化滑动指示胶囊：全应用所有分段切换条共用同一底层路径与物理曲线。
struct SlidingPillShape: InsettableShape, Animatable {
    var rect: CGRect
    var cornerRadius: CGFloat = 6
    var insetAmount: CGFloat = 0

    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<CGFloat, CGFloat>> {
        get {
            AnimatablePair(
                AnimatablePair(rect.origin.x, rect.origin.y),
                AnimatablePair(rect.size.width, rect.size.height)
            )
        }
        set {
            rect = CGRect(
                x: newValue.first.first,
                y: newValue.first.second,
                width: max(0, newValue.second.first),
                height: max(0, newValue.second.second)
            )
        }
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in bounds: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard insetRect.width > 1, insetRect.height > 1 else { return Path() }
        return Path(roundedRect: insetRect, cornerRadius: max(0, cornerRadius - insetAmount), style: .continuous)
    }
}

private struct SlidingPillTrackBackdrop: View {
    let rect: CGRect

    var body: some View {
        ZStack {
            SlidingPillShape(rect: rect)
                .fill(.background)
                .shadow(color: .black.opacity(0.14), radius: 2, y: 0.8)
            SlidingPillShape(rect: rect)
                .strokeBorder(Color.white.opacity(0.32), lineWidth: 0.75)
        }
        .allowsHitTesting(false)
    }
}

/// 全应用唯一分段胶囊切换控件（基于 `SlidingPillShape` 直接插值几何尺寸与位移，点击即滑）。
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

    @ViewState private var trackSpaceID = UUID()
    @ViewState private var visualSelection: Value
    @ViewState private var hoveredItem: Value?
    @ViewState private var itemFrames: [Int: CGRect] = [:]
    @ViewState private var indicatorRect: CGRect = .zero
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
                        if let target = itemFrames[idx] {
                            indicatorRect = target
                        }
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
                    proxy.frame(in: .named(trackSpaceID))
                } action: { rect in
                    guard rect.width > 0 else { return }
                    if itemFrames[idx] != rect {
                        itemFrames[idx] = rect
                        if visualSelection == item {
                            if indicatorRect == .zero || reduceMotion {
                                indicatorRect = rect
                            } else {
                                withAnimation(pillAnim) { indicatorRect = rect }
                            }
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
        .coordinateSpace(name: trackSpaceID)
        .background { SlidingPillTrackBackdrop(rect: indicatorRect) }
        .font(.system(size: fontSize).monospacedDigit())
        .padding(2)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
        .onChange(of: selection) { _, next in
            guard visualSelection != next else { return }
            withAnimation(pillAnim) {
                visualSelection = next
                if let idx = items.firstIndex(of: next), let target = itemFrames[idx] {
                    indicatorRect = target
                }
            }
        }
    }
}

/// 实时曲线专用分段栏（带尾部弹出菜单槽），直接复用统一 `SlidingPillShape` 底层实现。
struct UnifiedMetricSegmentedBar<Metric: Hashable, PopoverContent: View>: View {
    let regularItems: [Metric]
    let selection: Metric
    let isTrailingSelected: Bool
    let trailingLabel: String
    @Binding var showTrailingPopover: Bool
    var popoverWidth: CGFloat = 176
    let label: (Metric) -> String
    let onSelect: (Metric) -> Void
    @ViewBuilder let popoverContent: () -> PopoverContent

    @ViewState private var trackSpaceID = UUID()
    @ViewState private var visualSelection: Metric
    @ViewState private var hoveredIndex: Int?
    @ViewState private var itemFrames: [Int: CGRect] = [:]
    @ViewState private var indicatorRect: CGRect = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        regularItems: [Metric],
        selection: Metric,
        isTrailingSelected: Bool,
        trailingLabel: String,
        showTrailingPopover: Binding<Bool>,
        popoverWidth: CGFloat = 176,
        label: @escaping (Metric) -> String,
        onSelect: @escaping (Metric) -> Void,
        @ViewBuilder popoverContent: @escaping () -> PopoverContent
    ) {
        self.regularItems = regularItems
        self.selection = selection
        self.isTrailingSelected = isTrailingSelected
        self.trailingLabel = trailingLabel
        _showTrailingPopover = showTrailingPopover
        self.popoverWidth = popoverWidth
        self.label = label
        self.onSelect = onSelect
        self.popoverContent = popoverContent
        _visualSelection = ViewState(initialValue: selection)
    }

    private func activeIndex(for value: Metric) -> Int {
        regularItems.firstIndex(of: value) ?? regularItems.count
    }

    var body: some View {
        let pillAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)
        let activeIdx = activeIndex(for: visualSelection)

        HStack(spacing: 2) {
            ForEach(Array(regularItems.enumerated()), id: \.element) { idx, item in
                let selected = activeIdx == idx
                let hovered = hoveredIndex == idx && !selected
                Button {
                    withAnimation(pillAnim) {
                        visualSelection = item
                        if let target = itemFrames[idx] {
                            indicatorRect = target
                        }
                    }
                    onSelect(item)
                } label: {
                    Text(label(item))
                        .fontWeight(selected ? .semibold : .medium)
                        .foregroundStyle(selected ? .primary : .secondary)
                        .frame(width: 48, height: 23)
                        .background {
                            if hovered {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.primary.opacity(0.055))
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.94))
                .animation(pillAnim, value: visualSelection)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .named(trackSpaceID))
                } action: { rect in
                    guard rect.width > 0 else { return }
                    if itemFrames[idx] != rect {
                        itemFrames[idx] = rect
                        if activeIdx == idx {
                            if indicatorRect == .zero || reduceMotion {
                                indicatorRect = rect
                            } else {
                                withAnimation(pillAnim) { indicatorRect = rect }
                            }
                        }
                    }
                }
                .onHover { inside in
                    withAnimation(hoverAnim) {
                        hoveredIndex = inside ? idx : (hoveredIndex == idx ? nil : hoveredIndex)
                    }
                }
                .accessibilityAddTraits(selected ? .isSelected : [])
            }

            let trailingIdx = regularItems.count
            let trailingSelected = activeIdx == trailingIdx
            let trailingHovered = hoveredIndex == trailingIdx && !trailingSelected
            Button {
                withAnimation(pillAnim) { showTrailingPopover.toggle() }
            } label: {
                HStack(spacing: 3) {
                    Text(trailingLabel)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(showTrailingPopover ? 180 : 0))
                        .animation(pillAnim, value: showTrailingPopover)
                }
                .fontWeight(trailingSelected ? .semibold : .medium)
                .foregroundStyle(trailingSelected ? .primary : .secondary)
                .frame(width: 62, height: 23)
                .background {
                    if trailingHovered {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.primary.opacity(0.055))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(TactilePressButtonStyle(scale: 0.94))
            .animation(pillAnim, value: visualSelection)
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .named(trackSpaceID))
            } action: { rect in
                guard rect.width > 0 else { return }
                if itemFrames[trailingIdx] != rect {
                    itemFrames[trailingIdx] = rect
                    if activeIdx == trailingIdx {
                        if indicatorRect == .zero || reduceMotion {
                            indicatorRect = rect
                        } else {
                            withAnimation(pillAnim) { indicatorRect = rect }
                        }
                    }
                }
            }
            .onHover { inside in
                withAnimation(hoverAnim) {
                    hoveredIndex = inside ? trailingIdx : (hoveredIndex == trailingIdx ? nil : hoveredIndex)
                }
            }
            .accessibilityLabel("累计指标")
            .help("从所选时段起点累计，按端口显示")
            .popover(isPresented: $showTrailingPopover, arrowEdge: .bottom) {
                popoverContent()
                    .popoverGlassContainer(width: popoverWidth)
            }
        }
        .coordinateSpace(name: trackSpaceID)
        .background { SlidingPillTrackBackdrop(rect: indicatorRect) }
        .font(.system(size: 12))
        .padding(2)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
        .onChange(of: selection) { _, next in
            guard visualSelection != next else { return }
            withAnimation(pillAnim) {
                visualSelection = next
                let targetIdx = activeIndex(for: next)
                if let target = itemFrames[targetIdx] {
                    indicatorRect = target
                }
            }
        }
    }
}

/// 实时曲线及监测栏共用的端口过滤芯片，带悬停微亮、按压回弹与对勾符号替换动效。
struct PortFilterChip: View {
    let title: String
    let color: Color
    let enabled: Bool
    let compact: Bool
    let height: CGFloat
    let helpText: String
    let accessibilityText: String
    let action: () -> Void

    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let controlAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)

        Button {
            withAnimation(controlAnim) {
                action()
            }
        } label: {
            HStack(spacing: compact ? 3 : 5) {
                Image(systemName: enabled ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(enabled ? color : color.opacity(isHovered ? 0.85 : 0.55))
                    .contentTransition(.symbolEffect(.replace))
                    .scaleEffect(enabled ? 1.0 : 0.88)
                Text(title)
                    .foregroundStyle(enabled ? .primary : .secondary)
            }
            .frame(width: compact ? 38 : 48, height: height)
            .background(
                enabled
                    ? color.opacity(isHovered ? 0.17 : 0.11)
                    : (isHovered ? Theme.cardOn : Theme.card),
                in: RoundedRectangle(cornerRadius: 7)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .strokeBorder(
                        enabled
                            ? color.opacity(isHovered ? 0.52 : 0.34)
                            : (isHovered ? color.opacity(0.24) : Theme.border),
                        lineWidth: 1
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
        .focusEffectDisabled(true)
        .animation(controlAnim, value: enabled)
        .onHover { inside in
            withAnimation(hoverAnim) {
                isHovered = inside
            }
        }
        .help(helpText)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(enabled ? .isSelected : [])
    }
}
#endif
