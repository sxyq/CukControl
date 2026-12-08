# ModeSelectionCards.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。模式卡只提交选择请求；当前高亮由后续设备快照的 sceneMode 决定。

## 普通实现体

<a id="sym-modeselectioncards-modeselectioncards-body-getter-sig1"></a>
### <code>ModeSelectionCards.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：10–28；访问级别：internal；所属类型：ModeSelectionCards。
功能与设计目的：显示连接/当前模式状态行和自适应模式卡网格。
输入参数：model 的 busy/connected/sceneMode，accessibilityReduceMotion 环境。
返回值与错误：some View。
实现流程：状态行按 busy、未连接、sceneMode=0、当前模式分支；ViewThatFits 先选四列，空间不足时两列；边框/背景及模式变化动画。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:)#method#private func options(columns: Int) -> some View</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：只读 model；模式卡按钮由子方法处理。
并发及生命周期：SwiftUI 依 @ObservedObject 更新。
边界条件：sceneMode 0 显示等待回读；reduceMotion 时关闭动画。
算法及性能：四个模式卡，布局规模固定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-options-columns-method-sig1"></a>
### <code>ModeSelectionCards.options(columns:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:)#method#private func options(columns: Int) -> some View
完整签名：private func options(columns: Int) -> some View；起止行：30–38；访问级别：private；所属类型：ModeSelectionCards。
功能与设计目的：按传入列数构造 SceneMode.all 网格。
输入参数：列数。
返回值与错误：some View。
实现流程：创建 columns 个 flexible GridItem；ForEach 带索引 ID；计算 selected；调用 option。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:)#method#private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool, index: Int, columns: Int) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0#closure#closure()#callsite#LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只读 model。
并发及生命周期：SwiftUI 网格构建。
边界条件：当前调用仅传 4 或 2。
算法及性能：O(m)，m 为模式数量；当前四项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-method-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:)#method#private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool, index: Int, columns: Int) -> some View
完整签名：private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool, index: Int, columns: Int) -> some View；起止行：40–96；访问级别：private；所属类型：ModeSelectionCards。
功能与设计目的：构造单模式卡及选中指示、网格分隔线和无障碍文案。
输入参数：模式 tuple、selected、索引、列数。
返回值与错误：some View。
实现流程：计算行数；按钮 action 调 model.setScene；绘制 ModeIcon、名称、hint；选中时勾选、底色与边框；按索引绘列/行分隔线；设置 disabled 与 accessibility。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:)#method#private func options(columns: Int) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：按钮将 mode.value 写入模型回调；不直接改 snapshot。
并发及生命周期：点击事件调用 setScene；实际高亮待快照回读。
边界条件：断连或 model.busy 时禁用；卡片排列由 columns 控制。
算法及性能：单卡 O(1)；四张卡的布局 O(m)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeicon-body-getter-sig1"></a>
### <code>ModeIcon.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeIcon.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：103–165；访问级别：private；所属类型：ModeIcon。
功能与设计目的：用 Canvas 按模式名称绘制自定义小图标。
输入参数：name 与 color。
返回值与错误：some View。
实现流程：将画布缩放到 28×28；按 AI、数码生态、单口、均衡绘制 Path；填充或描边；隐藏无障碍树。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeIcon.body.closure@canvas#closure#closure(context, size)#callsite#Canvas</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：仅绘制 context。
并发及生命周期：SwiftUI 绘制时执行闭包。
边界条件：未知名称进入 default 并不绘制路径。
算法及性能：单图固定路径段数，O(1)；绘图开销未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体

<a id="sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-sig1"></a>
### <code>ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)
完整签名：closure()；源码闭包类型：() -> some View；起止行：11–27；访问级别：internal；所属类型/上下文：ModeSelectionCards.body。
功能与设计目的：组合模式提示行和自适应网格。
输入参数：无；捕获 model、reduceMotion。
返回值与错误：some View。
实现流程：HStack 显示状态；ViewThatFits 选择 columns 4/2；附加卡片边框和动画。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-9#closure#closure()#callsite#HStack(spacing: 9)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@viewthatfits-in-horizontal#closure#closure()#callsite#ViewThatFits(in: .horizontal)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无写入。
并发及生命周期：SwiftUI 构建。
边界条件：网格适配由可用横向空间决定。
算法及性能：固定结构。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-hstack-spacing-9-closure-sig1"></a>
### <code>ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-9</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-9#closure#closure()#callsite#HStack(spacing: 9)
完整签名：closure()；源码闭包类型：() -> some View；起止行：12–18；访问级别：internal；所属类型/上下文：ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16。
功能与设计目的：显示切换进度或当前连接/模式提示。
输入参数：无；捕获 model。
返回值与错误：some View。
实现流程：busy 时 ProgressView；Text 按 busy/connected/sceneMode 选择；末尾 Spacer。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：只读 model。
并发及生命周期：SwiftUI 构建。
边界条件：sceneMode 0 使用等待回读提示。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-viewthatfits-in-horizontal-closure-sig1"></a>
### <code>ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@viewthatfits-in-horizontal</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@viewthatfits-in-horizontal#closure#closure()#callsite#ViewThatFits(in: .horizontal)
完整签名：closure()；源码闭包类型：() -> some View；起止行：19–22；访问级别：internal；所属类型/上下文：ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16。
功能与设计目的：提供四列优先、两列回退的候选布局。
输入参数：无；捕获当前宽度。
返回值与错误：some View。
实现流程：首先构造四列并设 minWidth=544；其次构造两列。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：布局测量时框架选择匹配项。
边界条件：四列最小宽度为 4×136。
算法及性能：最多构造两套固定模式网格。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-options-columns-closure-lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0-closure-sig1"></a>
### <code>ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0#closure#closure()#callsite#LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0)
完整签名：closure()；源码闭包类型：() -> some View；起止行：31–37；访问级别：private；所属类型/上下文：ModeSelectionCards.options(columns:)。
功能与设计目的：为模式网格生成模式条目。
输入参数：无；捕获 columns/model。
返回值与错误：some View。
实现流程：ForEach SceneMode.all.enumerated；按连接及当前模式求 selected；调用 option。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:)#method#private func options(columns: Int) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0.closure@foreach-array-scenemode-all-enumerated-id-offset#closure#closure(entry)#callsite#ForEach(Array(SceneMode.all.enumerated()), id: \.offset)</code>；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI 懒加载网格构建。
边界条件：模式集合来自 SceneMode.all。
算法及性能：可见项按 SwiftUI LazyVGrid 需求构建；数据项 m。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-options-columns-closure-lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0-closure-foreach-array-scenemode-all-enumerated-id-offset-closure-sig1"></a>
### <code>ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0.closure@foreach-array-scenemode-all-enumerated-id-offset</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0.closure@foreach-array-scenemode-all-enumerated-id-offset#closure#closure(entry)#callsite#ForEach(Array(SceneMode.all.enumerated()), id: \.offset)
完整签名：closure(entry)；源码闭包类型：(_ entry: EnumeratedSequence<[SceneMode]>.Element) -> some View；起止行：32–36；访问级别：private；所属类型/上下文：ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0。
功能与设计目的：将枚举后的模式元素转成 option 子视图。
输入参数：索引及 mode tuple。
返回值与错误：some View。
实现流程：取 entry.element；判断已连接且 sceneMode 相等；调用 option。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0#closure#closure()#callsite#LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns), spacing: 0)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：视图构建。
边界条件：offset 用作稳定 ID 和网格分隔位置。
算法及性能：每项 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button#closure#closure()#callsite#return Button
完整签名：closure()；源码闭包类型：() -> Void；起止行：43–43；访问级别：internal；所属类型/上下文：ModeSelectionCards。
功能与设计目的：请求设备切换至所选模式。
输入参数：无；捕获 model、mode.value。
返回值与错误：Void。
实现流程：调用 model.setScene(mode.value)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：通过 onSetScene 回调发出设备命令请求；不直接改 sceneMode。
并发及生命周期：用户点击时触发；设备回读异步更新状态。
边界条件：按钮断连或 busy 时禁用。
算法及性能：O(1) 发起回调。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:
完整签名：closure()；源码闭包类型：() -> some View；起止行：43–91；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:)。
功能与设计目的：构造模式卡所有可视装饰、文案和选中标记。
输入参数：无；捕获 mode、selected、index、columns、rows。
返回值与错误：some View。
实现流程：VStack 标题/icon/hint；selected 时勾选/底色/描边；按行列条件画分隔线；contentShape 覆盖全卡。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:)#method#private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool, index: Int, columns: Int) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@background#closure#closure()#callsite#.background</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay#closure#closure()#callsite#.overlay</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-bottom#closure#closure()#callsite#.overlay(alignment: .bottom)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-trailing#closure#closure()#callsite#.overlay(alignment: .trailing)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing#closure#closure()#callsite#ZStack(alignment: .topTrailing)</code>；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无直接写入。
并发及生命周期：SwiftUI 构建。
边界条件：边缘行列不画分隔线。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-zstack-alignment-toptrailing-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing#closure#closure()#callsite#ZStack(alignment: .topTrailing)
完整签名：closure()；源码闭包类型：() -> some View；起止行：44–63；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label。
功能与设计目的：放置模式主体内容和选中勾选。
输入参数：无；捕获 selected/mode。
返回值与错误：some View。
实现流程：VStack 内容在底；selected 时右上叠 checkmark。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：checkmark 只在 selected 时存在。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-zstack-alignment-toptrailing-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing.closure@vstack-alignment-leading-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)
完整签名：closure()；源码闭包类型：() -> some View；起止行：45–55；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing。
功能与设计目的：纵向排模式图标、标题、说明及弹性空间。
输入参数：无；捕获 mode、selected。
返回值与错误：some View。
实现流程：ModeIcon；Spacer；模式名；hint；底部 Spacer。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@zstack-alignment-toptrailing#closure#closure()#callsite#ZStack(alignment: .topTrailing)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：hint 可多行。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-background-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@background</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@background#closure#closure()#callsite#.background
完整签名：closure()；源码闭包类型：() -> some View；起止行：66–72；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label。
功能与设计目的：选中卡片时提供浅色圆角底。
输入参数：无；捕获 selected。
返回值与错误：some View 或条件空内容。
实现流程：selected 时生成 RoundedRectangle 并填 accent opacity 0.08。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：未选中时不绘制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-overlay-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay#closure#closure()#callsite#.overlay
完整签名：closure()；源码闭包类型：() -> some View；起止行：73–79；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label。
功能与设计目的：选中时绘制强调边框。
输入参数：无；捕获 selected。
返回值与错误：some View 或空内容。
实现流程：selected 时画圆角描边。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：未选中不绘制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-overlay-alignment-trailing-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-trailing</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-trailing#closure#closure()#callsite#.overlay(alignment: .trailing)
完整签名：closure()；源码闭包类型：() -> some View；起止行：80–84；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label。
功能与设计目的：为非末列卡片绘制竖向分隔线。
输入参数：无；捕获 index/columns。
返回值与错误：some View 或空内容。
实现流程：当 (index+1)%columns !=0 时生成宽 1 矩形。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：末列不画。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-overlay-alignment-bottom-closure-sig1"></a>
### <code>ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-bottom</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label.closure@overlay-alignment-bottom#closure#closure()#callsite#.overlay(alignment: .bottom)
完整签名：closure()；源码闭包类型：() -> some View；起止行：85–89；访问级别：private；所属类型/上下文：ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label。
功能与设计目的：非末行卡片绘制横向分隔线。
输入参数：无；捕获 index/columns/rows。
返回值与错误：some View 或空内容。
实现流程：index/columns < rows-1 时生成高 1 矩形。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label#closure#closure()#callsite#return Button { model.setScene(mode.value) } label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：最后一行不画。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-modeselectioncards-modeicon-body-closure-canvas-closure-sig1"></a>
### <code>ModeIcon.body.closure@canvas</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeIcon.body.closure@canvas#closure#closure(context, size)#callsite#Canvas
完整签名：closure(context, size)；源码闭包类型：(_ context: GraphicsContext, _ size: CGSize) -> Void；起止行：104–162；访问级别：private；所属类型/上下文：ModeIcon.body。
功能与设计目的：根据 name 绘制 AI、数码生态、单口或均衡图形。
输入参数：GraphicsContext、CGSize；捕获 name/color。
返回值与错误：Void。
实现流程：缩放到 28×28；switch name 构建 Path；AI 两个填充形状，数码生态多条线，单口圆角矩形/横线，均衡支架/托盘。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeIcon.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：写绘制 context。
并发及生命周期：绘制时框架同步调用。
边界条件：default 不画。
算法及性能：固定 Path 段数，O(1)；运行成本未知。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

