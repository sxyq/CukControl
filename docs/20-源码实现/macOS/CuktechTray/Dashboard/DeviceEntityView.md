# DeviceEntityView.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。ViewState 在 CukControlApp.swift 中是 SwiftUI.State 的 typealias；selectedPort 通过 Binding 与 PanelView 共用。

## 普通实现体

<a id="sym-deviceentityview-deviceentityview-classic-getter-sig1"></a>
### <code>DeviceEntityView.classic</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.classic#getter#private var classic: Bool { get }
完整签名：private var classic: Bool { get }；起止行：19–19；访问级别：private；所属类型：DeviceEntityView。
功能与设计目的：确定是否按用户设置显示经典平面设备图。
输入参数：读取 classicDeviceView、previewMode、modeEmphasis。
返回值与错误：Bool；设置开启且非预览/强调时 true。
实现流程：三条件布尔表达式。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只读状态。
并发及生命周期：同步访问 SwiftUI 状态。
边界条件：预览或模式强调优先使用三维视图。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-showingclassic-getter-sig1"></a>
### <code>DeviceEntityView.showingClassic</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.showingClassic#getter#private var showingClassic: Bool { get }
完整签名：private var showingClassic: Bool { get }；起止行：20–20；访问级别：private；所属类型：DeviceEntityView。
功能与设计目的：统一经典模式和三维场景不可用时的平面回退条件。
输入参数：读取 classic、sceneUnavailable。
返回值与错误：Bool，classic 或 sceneUnavailable。
实现流程：逻辑 OR。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只读。
并发及生命周期：同步。
边界条件：场景不可用总回退经典图，不改变用户设置。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-getter-sig1"></a>
### <code>DeviceEntityView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：22–135；访问级别：internal；所属类型：DeviceEntityView。
功能与设计目的：布局实体视图、端口卡片、锚点连线和视角回调。
输入参数：snapshot、selectedPort Binding、modeEmphasis、previewMode、classicDeviceView、减动环境。
返回值与错误：some View。
实现流程：计算实体容器；按 showingClassic 选择 ClassicDeviceView/ChargerSceneView；三维闭包回写 viewpoint、selectedPort、hoveredPort、portAnchors/deviceBounds 或 sceneUnavailable；非模式预览时列出端口卡；AnchorPreference 汇总实体与卡片边界；Canvas 绘制端口连线；视图模式变化时复位相机，经典模式变化时清理悬停/锚点。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@onchange-of-modeemphasis-1-previewmode-2-0#closure#closure()#callsite#.onChange(of: modeEmphasis ? 1 : previewMode ? 2 : 0)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@onchange-of-showingclassic#closure#closure()#callsite#.onChange(of: showingClassic)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.readout(_:)#method#private func readout(_ port: PortSlot) -> String</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：端口选择写 Binding；其他交互更新 ViewState；设备/端口变化重建视图。
并发及生命周期：SwiftUI 主线程状态更新；ChargerSceneView 原生资源由 dismantleNSView 清理。
边界条件：modeEmphasis/previewMode 隐藏侧卡片；sceneUnavailable 切换平面图；端口合并组共享颜色与选择。
算法及性能：按端口数量线性生成卡片/连线；Canvas 仅画当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-getter-sig1"></a>
### <code>DeviceEntityView.previewAngles</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles#getter#private var previewAngles: some View { get }
完整签名：private var previewAngles: some View { get }；起止行：137–174；访问级别：private；所属类型：DeviceEntityView。
功能与设计目的：显示正面、接口面、背面及复位按钮。
输入参数：viewpoint 与 reduceMotion。
返回值与错误：some View。
实现流程：遍历三个固定视角；按钮更新 viewpoint 与 poseRequest；复位按钮设 front 并递增 poseRequest；动画按减动偏好启用。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：按钮写 viewpoint/poseRequest。
并发及生命周期：SwiftUI 交互同步改状态。
边界条件：自由旋转不显示为预设按钮。
算法及性能：固定四个按钮，O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-readout-method-sig1"></a>
### <code>DeviceEntityView.readout(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.readout(_:)#method#private func readout(_ port: PortSlot) -> String
完整签名：private func readout(_ port: PortSlot) -> String；起止行：176–182；访问级别：private；所属类型：DeviceEntityView。
功能与设计目的：为端口卡选择状态文案或功率读数。
输入参数：PortSlot。
返回值与错误：String；无错误。
实现流程：依次判 disconnected、merged passenger、disabled、no data；否则调用 rowWattsText。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步读取快照。
边界条件：状态判断顺序决定优先展示文案。
算法及性能：O(1)。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1"></a>
### <code>ClassicDeviceView.imageFrame(in:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect
完整签名：static func imageFrame(in size: CGSize) -> CGRect；起止行：200–204；访问级别：private；所属类型：ClassicDeviceView。
功能与设计目的：按原图 542×753 比例，在容器中居中等比缩放。
输入参数：容器 CGSize。
返回值与错误：CGRect。
实现流程：取宽、高比例较小值；计算图片尺寸和居中原点。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body#getter#var body: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self#closure#closure(cards)#callsite#.overlayPreferenceValue(PortCardBounds.self)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas#closure#closure(context)#callsite#Canvas</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：纯计算。
边界条件：size 由 GeometryReader 提供；正尺寸时正常缩放。
算法及性能：O(1)。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-anchors-in-method-sig1"></a>
### <code>ClassicDeviceView.anchors(in:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]
完整签名：static func anchors(in size: CGSize) -> [ChargerPortAnchor?]；起止行：206–214；访问级别：private；所属类型：ClassicDeviceView。
功能与设计目的：将四个相对端口中心转成容器归一化锚点。
输入参数：容器 CGSize。
返回值与错误：四项可选 ChargerPortAnchor 数组。
实现流程：取 imageFrame；对 centers 映射图片内坐标到归一化坐标；生成 outlet 偏移。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self#closure#closure(cards)#callsite#.overlayPreferenceValue(PortCardBounds.self)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas#closure#closure(context)#callsite#Canvas</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:).closure@return-centers-map#closure#closure(point)#callsite#return centers.map</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：分配新数组。
并发及生命周期：同步布局计算。
边界条件：中心位置按透明机身图 542×753 固定。
算法及性能：O(4)，输出四个锚点。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-getter-sig1"></a>
### <code>ClassicDeviceView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：216–267；访问级别：private；所属类型：ClassicDeviceView。
功能与设计目的：绘制真实机身图片、屏幕透视覆盖图和可点选端口区域。
输入参数：snapshot、selectedPort Binding、hoveredPort Binding、GeometryProxy。
返回值与错误：some View。
实现流程：按 imageFrame 定位图片；资源存在时叠屏幕图；资源缺失时显示占位卡；对每口绘选择按钮与 hover 区。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.screenImage(for:)#method#private static func screenImage(for snapshot: DeviceSnapshot) -> CGImage?</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：点击写 selectedPort；hover 写 hoveredPort。
并发及生命周期：SwiftUI 视图与用户事件周期。
边界条件：deviceImage 缺失时走占位图，不绘屏幕纹理；屏幕图 nil 时只显示机身。
算法及性能：四个端口区域，图像缩放 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-screenimage-for-method-sig1"></a>
### <code>ClassicDeviceView.screenImage(for:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.screenImage(for:)#method#private static func screenImage(for snapshot: DeviceSnapshot) -> CGImage?
完整签名：private static func screenImage(for snapshot: DeviceSnapshot) -> CGImage?；起止行：269–280；访问级别：private；所属类型：ClassicDeviceView。
功能与设计目的：将 ChargerScreen 图像透视变形并裁剪至实体照片屏幕区域。
输入参数：DeviceSnapshot。
返回值与错误：CGImage?；图像或 CIFilter 缺失、输出为空时 nil。
实现流程：取透明屏幕图；创建 CIPerspectiveTransform；设置四角输入；裁剪 542×753 bounds；用 CIContext 生成 CGImage。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:)#method#static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：写 CIFilter 参数，不修改快照。
并发及生命周期：同步 Core Image 计算；screenContext 为静态共享 CIContext。
边界条件：三维坐标角点固定；失败路径返回 nil。
算法及性能：透视变换成本依图像像素数；画布 542×753；耗时未知。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-portcardbounds-defaultvalue-getter-sig1"></a>
### <code>PortCardBounds.defaultValue</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#PortCardBounds.defaultValue#getter#static var defaultValue: [Int: Anchor<CGRect>] { get }<CGRect>] { get }<CGRect>] { get }
完整签名：static var defaultValue: [Int: Anchor<CGRect>] { get }；起止行：284–284；访问级别：private；所属类型：PortCardBounds。
功能与设计目的：提供空的 Anchor preference 初值。
输入参数：无。
返回值与错误：空字典。
实现流程：返回 [:]。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：静态纯读取。
边界条件：未收集锚点时为空。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-portcardbounds-reduce-value-nextvalue-method-sig1"></a>
### <code>PortCardBounds.reduce(value:nextValue:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#PortCardBounds.reduce(value:nextValue:)#method#static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])
完整签名：static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])；起止行：285–287；访问级别：private；所属类型：PortCardBounds。
功能与设计目的：合并多个子视图提供的端口锚点。
输入参数：可变 value 字典、返回下一个字典的 nextValue 闭包。
返回值与错误：Void。
实现流程：调用 nextValue；merge 并在键重复时选新值。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#PortCardBounds.reduce(value:nextValue:).closure@value-merge-nextvalue-uniquingkeyswith#closure#closure($0, $1)#callsite#value.merge(nextValue(), uniquingKeysWith:</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：修改 value。
并发及生命周期：SwiftUI preference 合并阶段同步执行。
边界条件：相同端口键采用 nextValue 值。
算法及性能：O(n+m)，n/m 为两字典项数。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)
完整签名：closure()；源码闭包类型：() -> some View；起止行：23–126；访问级别：internal；所属类型/上下文：DeviceEntityView.body。
功能与设计目的：语法位置为最外层 VStack；包容实体区与可选视角按钮；无捕获值以外的状态复制。
输入参数：无；捕获当前 View self。
返回值与错误：some View。
实现流程：先构建 GeometryReader 实体和端口区；previewMode 时附加 previewAngles。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：只生成视图树。
并发及生命周期：SwiftUI 按状态重算。
边界条件：previewMode 决定是否显示角度选择。
算法及性能：随端口数量线性。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader
完整签名：closure(container)；源码闭包类型：(_ container: GeometryProxy) -> some View；起止行：24–124；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5。
功能与设计目的：按容器大小并排/堆叠实体与端口卡。
输入参数：GeometryProxy；捕获模式状态。
返回值与错误：some View。
实现流程：构造 HStack；把 scene 区置左；非模式/预览时加入端口卡组。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10#closure#closure()#callsite#GeometryReader { container in HStack(spacing: 10)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self#closure#closure(cards)#callsite#.overlayPreferenceValue(PortCardBounds.self)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：窗口尺寸变化触发重算。
边界条件：宽高由父布局提供。
算法及性能：端口卡 O(p)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10#closure#closure()#callsite#GeometryReader { container in HStack(spacing: 10)
完整签名：closure()；源码闭包类型：() -> some View；起止行：24–79；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader。
功能与设计目的：容纳设备视图和侧边端口卡。
输入参数：无；捕获 container 与 View 状态。
返回值与错误：some View。
实现流程：建立 ZStack scene；按模式分支设置 scene 宽度；非强调/预览时生成四口卡。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6#closure#closure()#callsite#VStack(spacing: 6)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack#closure#closure()#callsite#ZStack</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：绑定选择和悬停回调更新状态。
并发及生命周期：SwiftUI 构建。
边界条件：modeEmphasis/previewMode 决定实体占满宽度。
算法及性能：O(p)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack#closure#closure()#callsite#ZStack
完整签名：closure()；源码闭包类型：() -> some View；起止行：25–45；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10。
功能与设计目的：提供实体显示区域及 GeometryReader 子容器。
输入参数：无；捕获快照、模式状态。
返回值与错误：some View。
实现流程：绘制内层几何；按 showingClassic 分支；设置端口锚点偏好并铺满。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10#closure#closure()#callsite#GeometryReader { container in HStack(spacing: 10)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader#closure#closure(proxy)#callsite#GeometryReader</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：三维回调会变更状态。
并发及生命周期：SwiftUI 构建；native view 生命周期由 representable 管理。
边界条件：sceneUnavailable 切平面。
算法及性能：O(1) 构建。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader#closure#closure(proxy)#callsite#GeometryReader
完整签名：closure(proxy)；源码闭包类型：(_ proxy: GeometryProxy) -> some View；起止行：26–44；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack。
功能与设计目的：计算三维/平面设备容器大小。
输入参数：GeometryProxy。
返回值与错误：some View。
实现流程：width=min(proxy.width, proxy.height×1.55)；构造 Group；给实体 view 指定尺寸；写 PortCardBounds anchor preference。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack#closure#closure()#callsite#ZStack</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@anchorpreference-key-portcardbounds-self-value-bounds#closure#closure($0)#callsite#.anchorPreference(key: PortCardBounds.self, value: .bounds)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group#closure#closure()#callsite#Group</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无直接写状态。
并发及生命周期：布局回调周期重算。
边界条件：宽度上限由高度比例限制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group#closure#closure()#callsite#Group
完整签名：closure()；源码闭包类型：() -> some View；起止行：28–40；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader。
功能与设计目的：在经典图和三维图间切换，并传递交互闭包。
输入参数：无；捕获 snapshot、selectedPort、hoveredPort、viewpoint、poseRequest。
返回值与错误：some View。
实现流程：showingClassic 时 ClassicDeviceView；否则构造 ChargerSceneView 和回调。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader#closure#closure(proxy)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover-hoveredport-0-onproject#closure#closure(points, bounds)#callsite#onHover: { hoveredPort = $0 }, onProject:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate#closure#closure()#callsite#onRotate:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate-viewpoint-free-onselect#closure#closure($0)#callsite#onRotate: { viewpoint = .free }, onSelect:</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：闭包回写 selectedPort、viewpoint、hoveredPort、portAnchors、deviceBounds、sceneUnavailable。
并发及生命周期：SwiftUI 更新原生 view；事件回调进入 SwiftUI 状态写入。
边界条件：classic 优先于 sceneUnavailable 仅用于视图选择结果相同的路径。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-onrotate-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate#closure#closure()#callsite#onRotate:
完整签名：closure()；源码闭包类型：() -> Void；起止行：34–34；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group。
功能与设计目的：语法位置为 ChargerSceneView.onRotate 参数；拖动旋转超过阈值时触发。
输入参数：无；捕获 viewpoint。
返回值与错误：Void。
实现流程：viewpoint = free。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group#closure#closure()#callsite#Group</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：更改 viewpoint。
并发及生命周期：AppKit mouseDragged 主线程回调。
边界条件：只在拖动阈值跨越时由原生视图触发。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-onrotate-viewpoint-free-onselect-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate-viewpoint-free-onselect</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onrotate-viewpoint-free-onselect#closure#closure($0)#callsite#onRotate: { viewpoint = .free }, onSelect:
完整签名：closure($0)；源码闭包类型：( Int) -> Void；起止行：34–34；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group。
功能与设计目的：语法位置为 ChargerSceneView.onSelect；命中端口时改选择绑定。
输入参数：端口 Int。
返回值与错误：Void。
实现流程：selectedPort = port。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group#closure#closure()#callsite#Group</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新父面板选中端口。
并发及生命周期：AppKit 鼠标回调主线程。
边界条件：端口值来自原生 1...4 拾取。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-onhover-hoveredport-0-onproject-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover-hoveredport-0-onproject</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover-hoveredport-0-onproject#closure#closure(points, bounds)#callsite#onHover: { hoveredPort = $0 }, onProject:
完整签名：closure(points, bounds)；源码闭包类型：( Int?) -> Void；起止行：35–37；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group。
功能与设计目的：语法位置为 ChargerSceneView.onHover；同步模型端口 hover。
输入参数：可选端口号。
返回值与错误：Void。
实现流程：hoveredPort = port。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group#closure#closure()#callsite#Group</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onunavailable#closure#closure()#callsite#}, onUnavailable:</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新悬停状态。
并发及生命周期：原生鼠标事件主线程。
边界条件：nil 清除高亮。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-onhover-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover#closure#closure($0)#callsite#onHover:
完整签名：closure($0)；源码闭包类型：([ChargerPortAnchor?], CGRect) -> Void；起止行：35–35；访问级别：internal；所属类型/上下文：DeviceEntityView。
功能与设计目的：接收三维场景端口与设备边界坐标。
输入参数：points、bounds。
返回值与错误：Void。
实现流程：分别写 portAnchors、deviceBounds。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新画布偏好层使用的归一化坐标。
并发及生命周期：DispatchQueue.main.async 之后执行。
边界条件：points 按四口位置排列，可含 nil。
算法及性能：O(1) 赋值。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-group-closure-onunavailable-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onunavailable</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onunavailable#closure#closure()#callsite#}, onUnavailable:
完整签名：closure()；源码闭包类型：() -> Void；起止行：37–37；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover-hoveredport-0-onproject。
功能与设计目的：三维初始化/绘制失败时切换平面设备图。
输入参数：无；捕获 sceneUnavailable。
返回值与错误：Void。
实现流程：sceneUnavailable = true。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@group.closure@onhover-hoveredport-0-onproject#closure#closure(points, bounds)#callsite#onHover: { hoveredPort = $0 }, onProject:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：触发 showingClassic 变为 true。
并发及生命周期：初始化失败异步通知可能在主队列；绘制错误回调派到主队列。
边界条件：状态无恢复三维的代码路径，随视图重建重置。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-zstack-closure-geometryreader-closure-anchorpreference-key-portcardbounds-self-value-bounds-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@anchorpreference-key-portcardbounds-self-value-bounds</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader.closure@anchorpreference-key-portcardbounds-self-value-bounds#closure#closure($0)#callsite#.anchorPreference(key: PortCardBounds.self, value: .bounds)
完整签名：closure($0)；源码闭包类型：(Anchor<CGRect>) -> [Int: Anchor<CGRect>]；起止行：42–42；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader。
功能与设计目的：将实体视图 bounds 存为 key 0 的 Anchor。
输入参数：Anchor<CGRect>。
返回值与错误：单元素字典 [0: anchor]。
实现流程：构造字典。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@zstack.closure@geometryreader#closure#closure(proxy)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：向 preference tree 提供锚点。
并发及生命周期：SwiftUI preference 收集周期。
边界条件：key 0 保留作实体场景。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6#closure#closure()#callsite#VStack(spacing: 6)
完整签名：closure()；源码闭包类型：() -> some View；起止行：50–76；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10。
功能与设计目的：垂直显示端口选择卡。
输入参数：无；捕获 snapshot 和选择/悬停状态。
返回值与错误：some View。
实现流程：ForEach snapshot.ports；计算 merged owner、颜色和选中态；生成按钮并加动画。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10#closure#closure()#callsite#GeometryReader { container in HStack(spacing: 10)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：按钮与悬停闭包写绑定/State。
并发及生命周期：SwiftUI 状态变化重算。
边界条件：模型固定四端口。
算法及性能：O(p)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)
完整签名：closure(port)；源码闭包类型：(_ port: PortSlot) -> some View；起止行：51–75；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6。
功能与设计目的：父实现体为 DeviceEntityView.body；每个端口生成单独卡。
输入参数：PortSlot。
返回值与错误：some View。
实现流程：求 merge channel/color/selected；按钮显示名称及 readout；设置 selection/highlight/hover/accessibility。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6#closure#closure()#callsite#VStack(spacing: 6)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@anchorpreference-key-portcardbounds-self-value-bounds#closure#closure($0)#callsite#.anchorPreference(key: PortCardBounds.self, value: .bounds)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label#closure#closure()#callsite#Button { selectedPort = port.index } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@onhover#closure#closure($0)#callsite#.onHover</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：用户动作写 selectedPort/hoveredPort。
并发及生命周期：SwiftUI 行构建和输入事件。
边界条件：合并 C3+A 的 3/4 口共享 owner/color/selection。
算法及性能：每口 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-button-selectedport-port-index-label-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label#closure#closure()#callsite#Button { selectedPort = port.index } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：55–69；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index。
功能与设计目的：点击端口卡选择对应端口。
输入参数：无；捕获 port 与 selectedPort Binding。
返回值与错误：Void。
实现流程：selectedPort = port.index。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：改变面板选中端口。
并发及生命周期：用户点击主线程。
边界条件：port 来自 snapshot.ports。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-button-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button#closure#closure()#callsite#Button
完整签名：closure()；源码闭包类型：() -> some View；起止行：55–55；访问级别：internal；所属类型/上下文：DeviceEntityView。
功能与设计目的：构建端口名称、读数和选中样式。
输入参数：无；捕获 port、color、selected。
返回值与错误：some View。
实现流程：VStack 展示 Circle/Text 与 readout；按 selected 调颜色、背景、边框。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：内容不触发操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-button-selectedport-port-index-label-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：closure()；源码闭包类型：() -> some View；起止行：56–63；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label。
功能与设计目的：把端口标签行和读数行纵向组合。
输入参数：无；捕获 port、color、selected。
返回值与错误：some View。
实现流程：HStack 放颜色点与 rowName；Text 放 readout。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label#closure#closure()#callsite#Button { selectedPort = port.index } label:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4.closure@hstack#closure#closure()#callsite#HStack</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：数值格式由 readout 控制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-button-selectedport-port-index-label-closure-vstack-alignment-leading-spacing-4-closure-hstack-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4.closure@hstack#closure#closure()#callsite#HStack
完整签名：closure()；源码闭包类型：() -> some View；起止行：57–60；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4。
功能与设计目的：显示端口颜色标记和快照行名。
输入参数：无；捕获 color、snapshot、port。
返回值与错误：some View。
实现流程：Circle 填充色；Text 使用 snapshot.rowName(port)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：不修改端口状态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-onhover-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@onhover</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@onhover#closure#closure($0)#callsite#.onHover
完整签名：closure($0)；源码闭包类型：( Bool) -> Void；起止行：71–71；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index。
功能与设计目的：更新端口卡 hover 状态。
输入参数：inside 布尔值；捕获 port、hoveredPort。
返回值与错误：Void。
实现流程：inside 时设 port.index，否则 nil。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新悬停端口并刷新样式/连线强调。
并发及生命周期：框架鼠标事件回调。
边界条件：退出卡片清除状态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-geometryreader-container-in-hstack-spacing-10-closure-vstack-spacing-6-closure-foreach-snapshot-ports-id-index-closure-anchorpreference-key-portcardbounds-self-value-bounds-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@anchorpreference-key-portcardbounds-self-value-bounds</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index.closure@anchorpreference-key-portcardbounds-self-value-bounds#closure#closure($0)#callsite#.anchorPreference(key: PortCardBounds.self, value: .bounds)
完整签名：closure($0)；源码闭包类型：(Anchor<CGRect>) -> [Int: Anchor<CGRect>]；起止行：72–72；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index。
功能与设计目的：以 port.index 为 key 发布端口卡片矩形锚点。
输入参数：Anchor<CGRect>。
返回值与错误：单元素字典。
实现流程：返回 [port.index: anchor]。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@geometryreader-container-in-hstack-spacing-10.closure@vstack-spacing-6.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：向偏好树提交锚点。
并发及生命周期：视图布局时由框架调用。
边界条件：端口索引作为唯一 key。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self#closure#closure(cards)#callsite#.overlayPreferenceValue(PortCardBounds.self)
完整签名：closure(cards)；源码闭包类型：([Int: Anchor<CGRect>]) -> some View；起止行：80–123；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader。
功能与设计目的：读取实体/端口卡锚点并覆盖 Canvas 连线层。
输入参数：cards 锚点字典；捕获快照/选择/投影状态。
返回值与错误：some View。
实现流程：GeometryReader/Canvas；获取场景 anchor 与 frame；根据经典图或三维缓存选设备边界/端口点；逐端口算连接曲线、透明度和圆环；禁止 hit testing。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader#closure#closure(container)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：只绘图，不写状态。
并发及生命周期：SwiftUI preference 更新时重算。
边界条件：scene anchor 缺失/尺寸小于等于1/边界无效即不画；读数 owner 按合并规则取值。
算法及性能：O(p)，每口构造一条 Path 和 ring；当前 p=4。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader
完整签名：closure(geometry)；源码闭包类型：(_ geometry: GeometryProxy) -> some View；起止行：81–121；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self。
功能与设计目的：将 Anchor 坐标解析到 Canvas 本地坐标。
输入参数：GeometryProxy；捕获 cards、snapshot。
返回值与错误：some View。
实现流程：返回 Canvas closure；通过 geometry[anchor] 解出 rect。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self#closure#closure(cards)#callsite#.overlayPreferenceValue(PortCardBounds.self)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas#closure#closure(context)#callsite#Canvas</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：布局变化时框架调用。
边界条件：依赖 overlayPreferenceValue 的 anchor 集合。
算法及性能：按端口数解析。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-canvas-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas#closure#closure(context)#callsite#Canvas
完整签名：closure(context)；源码闭包类型：(_ context: GraphicsContext, _ size: CGSize) -> Void；起止行：82–120；访问级别：internal；所属类型/上下文：DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader。
功能与设计目的：绘制设备端口与侧卡间的曲线及高亮环。
输入参数：GraphicsContext、Canvas size；第二参数未读取。
返回值与错误：Void。
实现流程：验证 scene anchor/frame；选 classic anchors 或三维 portAnchors；遍历 snapshot.ports；读取每口 owner、card anchor、selected/hovered；绘 Bézier Path、填充/描边圆环。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.imageFrame(in:)#method#static func imageFrame(in size: CGSize) -> CGRect</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：写绘图 context。
并发及生命周期：绘制时框架同步调用。
边界条件：缺 scene anchor/投影点/card anchor/有效 bounds 时跳过相应绘制；显示强度按连接、enabled、hasData 调整。
算法及性能：O(p)，每项创建路径对象；GPU/CPU 绘制耗时未知。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-onchange-of-modeemphasis-1-previewmode-2-0-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@onchange-of-modeemphasis-1-previewmode-2-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@onchange-of-modeemphasis-1-previewmode-2-0#closure#closure()#callsite#.onChange(of: modeEmphasis ? 1 : previewMode ? 2 : 0)
完整签名：closure()；源码闭包类型：(_ oldValue: Int, _ newValue: Int) -> Void；起止行：127–127；访问级别：internal；所属类型/上下文：DeviceEntityView.body。
功能与设计目的：模式强调/预览状态变化时复位前视角。
输入参数：旧/新组合状态值；未读取。
返回值与错误：Void。
实现流程：viewpoint = front；poseRequest += 1。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：请求原生相机复位。
并发及生命周期：视图状态变化回调。
边界条件：合成值区分 modeEmphasis、previewMode 与普通模式。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1"></a>
### <code>DeviceEntityView.body.closure@onchange-of-showingclassic</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body.closure@onchange-of-showingclassic#closure#closure()#callsite#.onChange(of: showingClassic)
完整签名：closure()；源码闭包类型：(_ oldValue: Bool, _ newValue: Bool) -> Void；起止行：128–134；访问级别：internal；所属类型/上下文：DeviceEntityView.body。
功能与设计目的：三维/平面模式切换时清理旧场景几何状态并复位前视角。
输入参数：旧/新 showingClassic；未读取。
返回值与错误：Void。
实现流程：hoveredPort=nil；portAnchors=[]；deviceBounds=.zero；viewpoint=front；poseRequest+=1。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：清理悬停/坐标状态并请求相机复位。
并发及生命周期：视图状态变化回调。
边界条件：仅 showingClassic 值变化时触发。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()；源码闭包类型：() -> some View；起止行：138–172；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles。
功能与设计目的：横向排列三种视角和复位控件。
输入参数：无；捕获 viewpoint、reduceMotion。
返回值与错误：some View。
实现流程：ForEach 正面/接口面/背面；再添加复位按钮；动画随 reduceMotion 控制。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles#getter#private var previewAngles: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label#closure#closure()#callsite#Button { viewpoint = .front</code>; <code>poseRequest += 1 } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back#closure#closure(angle)#callsite#ForEach([ChargerViewpoint.front, .ports, .back])</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：包含子闭包写 viewpoint/poseRequest。
并发及生命周期：SwiftUI 构建。
边界条件：自由视角由拖动产生，不在列表内。
算法及性能：固定四项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-foreach-chargerviewpoint-front-ports-back-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back#closure#closure(angle)#callsite#ForEach([ChargerViewpoint.front, .ports, .back])
完整签名：closure(angle)；源码闭包类型：(_ angle: ChargerViewpoint) -> some View；起止行：139–159；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8。
功能与设计目的：为 front/ports/back 生成视角切换按钮。
输入参数：ChargerViewpoint。
返回值与错误：some View。
实现流程：计算 selected；按钮动作设 viewpoint 并递增 poseRequest；图标按角度选择。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@button#closure#closure()#callsite#Button</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label#closure#closure()#callsite#} label:</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：按钮改变 viewpoint 和 poseRequest。
并发及生命周期：SwiftUI 行构建与用户 action。
边界条件：固定三个元素。
算法及性能：O(3)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-foreach-chargerviewpoint-front-ports-back-closure-button-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@button#closure#closure()#callsite#Button
完整签名：closure()；源码闭包类型：() -> Void；起止行：141–144；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back。
功能与设计目的：选中对应预设视角并通知三维视图。
输入参数：无；捕获 angle/viewpoint/poseRequest。
返回值与错误：Void。
实现流程：viewpoint=angle；poseRequest+=1。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back#closure#closure(angle)#callsite#ForEach([ChargerViewpoint.front, .ports, .back])</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：改变本地视角状态。
并发及生命周期：用户点击主线程。
边界条件：angle 由固定列表产生。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-foreach-chargerviewpoint-front-ports-back-closure-label-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label#closure#closure()#callsite#} label:
完整签名：closure()；源码闭包类型：() -> some View；起止行：144–156；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back。
功能与设计目的：绘制视角图标、名称及选中态背景。
输入参数：无；捕获 angle、selected。
返回值与错误：some View。
实现流程：VStack 中显示 Image/Text；按 selected 选择颜色、底色和描边。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back#closure#closure(angle)#callsite#ForEach([ChargerViewpoint.front, .ports, .back])</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：Label 文本最多一行。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-foreach-chargerviewpoint-front-ports-back-closure-label-closure-vstack-spacing-5-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label.closure@vstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)
完整签名：closure()；源码闭包类型：() -> some View；起止行：145–149；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label。
功能与设计目的：组合预设视角图标和名称。
输入参数：无；捕获 angle。
返回值与错误：some View。
实现流程：生成对应 SF Symbol 与 angle.rawValue。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@foreach-chargerviewpoint-front-ports-back.closure@label#closure#closure()#callsite#} label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定视角枚举。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-button-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button
完整签名：closure()；源码闭包类型：() -> Void；起止行：160–160；访问级别：internal；所属类型/上下文：DeviceEntityView。
功能与设计目的：复位相机到 front 视角。
输入参数：无；捕获 viewpoint、poseRequest。
返回值与错误：Void。
实现流程：viewpoint=.front；poseRequest+=1。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：改变相机目标状态。
并发及生命周期：用户点击时同步执行。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-button-viewpoint-front-poserequest-1-label-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label#closure#closure()#callsite#Button { viewpoint = .front; poseRequest += 1 } label:
完整签名：closure()；源码闭包类型：() -> some View；起止行：160–170；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8。
功能与设计目的：绘制复位按钮图标与文字。
输入参数：无。
返回值与错误：some View。
实现流程：显示 arrow.counterclockwise 与“复位”，加卡片底色和边框。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)</code>；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定标签。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-button-viewpoint-front-poserequest-1-label-closure-vstack-spacing-5-closure-sig1"></a>
### <code>DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label.closure@vstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label.closure@vstack-spacing-5#closure#closure()#callsite#VStack(spacing: 5)
完整签名：closure()；源码闭包类型：() -> some View；起止行：161–165；访问级别：private；所属类型/上下文：DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label。
功能与设计目的：组合复位图标和文本。
输入参数：无。
返回值与错误：some View。
实现流程：构建 Image 与 Text。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#DeviceEntityView.previewAngles.closure@hstack-spacing-8.closure@button-viewpoint-front-poserequest-1-label#closure#closure()#callsite#Button { viewpoint = .front</code>; <code>poseRequest += 1 } label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定内容。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-closure-private-static-let-deviceimage-nsimage-closure-sig1"></a>
### <code>ClassicDeviceView.closure@private-static-let-deviceimage-nsimage</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.closure@private-static-let-deviceimage-nsimage#closure#closure()#callsite#private static let deviceImage: NSImage? =
完整签名：closure()；源码闭包类型：() -> NSImage?；起止行：189–192；访问级别：private；所属类型/上下文：ClassicDeviceView。
功能与设计目的：从主 Bundle 读取 UltraTree-device.png 一次性图像资源。
输入参数：无；捕获 Bundle.main。
返回值与错误：NSImage?，资源缺失或解码失败为 nil。
实现流程：查找同名 PNG URL；存在时 NSImage(contentsOf:)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit NSImage 绘图回调；执行图像绘制时触发。
状态与副作用：静态缓存图像引用。
并发及生命周期：类型首次访问时执行一次；静态存储持有。
边界条件：图片不可用时 ClassicDeviceView.body 显示占位卡。
算法及性能：一次资源读取/解码；图像内存未知。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-anchors-in-closure-return-centers-map-closure-sig1"></a>
### <code>ClassicDeviceView.anchors(in:).closure@return-centers-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:).closure@return-centers-map#closure#closure(point)#callsite#return centers.map
完整签名：closure(point)；源码闭包类型：(_ point: CGPoint) -> ChargerPortAnchor?；起止行：208–213；访问级别：private；所属类型/上下文：ClassicDeviceView.anchors(in:)。
功能与设计目的：父实现体为 ClassicDeviceView.anchors；语法位置为 centers.map；逐个固定中心点转换。
输入参数：归一化端口 CGPoint；捕获 image 和 size。
返回值与错误：ChargerPortAnchor。
实现流程：把点乘图片尺寸加原点再除容器尺寸；outlet 向下偏移。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.anchors(in:)#method#static func anchors(in size: CGSize) -> [ChargerPortAnchor?]</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：输入 centers 固定四项。
算法及性能：O(4)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader
完整签名：closure(geometry)；源码闭包类型：(_ geometry: GeometryProxy) -> some View；起止行：217–266；访问级别：private；所属类型/上下文：ClassicDeviceView.body。
功能与设计目的：按可用尺寸放置机身、屏幕图层和端口按钮。
输入参数：GeometryProxy；捕获 snapshot、绑定值。
返回值与错误：some View。
实现流程：算 imageFrame；构造 ZStack；若设备图存在则显示机身与屏幕 overlay，否则画占位；逐端口加透明点击区域。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading#closure#closure()#callsite#ZStack(alignment: .topLeading)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：端口动作更新 selectedPort；hover 更新 hoveredPort。
并发及生命周期：SwiftUI 布局与交互周期。
边界条件：设备资源 nil 时不显示屏幕 overlay。
算法及性能：四个端口区域 O(4)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading#closure#closure()#callsite#ZStack(alignment: .topLeading)
完整签名：closure()；源码闭包类型：() -> some View；起止行：219–265；访问级别：private；所属类型/上下文：ClassicDeviceView.body.closure@geometryreader。
功能与设计目的：叠加设备图、屏幕变换层和四个端口按钮。
输入参数：无；捕获 image、snapshot、selectedPort。
返回值与错误：some View。
实现流程：条件绘制资源图；否则 fallback；ForEach 生成点击区域。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@overlay#closure#closure()#callsite#.overlay</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：点击/hover 状态写绑定。
并发及生命周期：SwiftUI 构建。
边界条件：deviceImage nil 时走 fallback 分支。
算法及性能：O(4)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-overlay-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@overlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@overlay#closure#closure()#callsite#.overlay
完整签名：closure()；源码闭包类型：() -> some View；起止行：239–243；访问级别：private；所属类型/上下文：ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading。
功能与设计目的：无设备图片时显示“设备图片不可用”占位内容。
输入参数：无。
返回值与错误：some View。
实现流程：绘制文字并使用 secondary 色。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading#closure#closure()#callsite#ZStack(alignment: .topLeading)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：仅 deviceImage 为 nil 时调用。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-foreach-snapshot-ports-id-index-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)
完整签名：closure(port)；源码闭包类型：(_ port: PortSlot) -> some View；起止行：245–264；访问级别：private；所属类型/上下文：ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading。
功能与设计目的：为每端口绘制真实图像上的可点选区域。
输入参数：PortSlot。
返回值与错误：some View。
实现流程：由 index 取 centers；按合并 owner 取颜色/选中态；建 Button、定位、hover 和 accessibility。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading#closure#closure()#callsite#ZStack(alignment: .topLeading)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label#closure#closure()#callsite#Button { selectedPort = port.index } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@onhover#closure#closure($0)#callsite#.onHover</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：按钮写 selectedPort；hover 写 hoveredPort。
并发及生命周期：SwiftUI 行构建/鼠标事件。
边界条件：port.index 为 1...4。
算法及性能：O(4)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-foreach-snapshot-ports-id-index-closure-button-selectedport-port-index-label-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@button-selectedport-port-index-label#closure#closure()#callsite#Button { selectedPort = port.index } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：251–258；访问级别：private；所属类型/上下文：ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index。
功能与设计目的：点击平面机身端口区域时选择该端口。
输入参数：无；捕获 port、selectedPort Binding。
返回值与错误：Void。
实现流程：selectedPort = port.index。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：更新面板选中端口。
并发及生命周期：用户点击事件。
边界条件：端口值来自 ForEach。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-foreach-snapshot-ports-id-index-closure-button-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@button#closure#closure()#callsite#Button
完整签名：closure()；源码闭包类型：() -> some View；起止行：251–251；访问级别：private；所属类型/上下文：ClassicDeviceView。
功能与设计目的：绘制透明圆角热点，并在选中/悬停时描边填色。
输入参数：无；捕获 color、selected、hoveredPort、port、image。
返回值与错误：some View。
实现流程：RoundedRectangle 填充和 stroke；固定宽高下限；旋转 24°。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：未强调时填充 alpha 0.001 保留命中区。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-zstack-alignment-topleading-closure-foreach-snapshot-ports-id-index-closure-onhover-closure-sig1"></a>
### <code>ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@onhover</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index.closure@onhover#closure#closure($0)#callsite#.onHover
完整签名：closure($0)；源码闭包类型：( Bool) -> Void；起止行：261–261；访问级别：private；所属类型/上下文：ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index。
功能与设计目的：更新平面端口热点的 hover 状态。
输入参数：inside。
返回值与错误：Void。
实现流程：inside 时设端口 index，否则清 nil。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.body.closure@geometryreader.closure@zstack-alignment-topleading.closure@foreach-snapshot-ports-id-index#closure#closure(port)#callsite#ForEach(snapshot.ports, id: \.index)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：影响卡片及连线强调。
并发及生命周期：鼠标跟踪回调。
边界条件：退出时清空 hoveredPort。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-deviceentityview-portcardbounds-reduce-value-nextvalue-closure-value-merge-nextvalue-uniquingkeyswith-closure-sig1"></a>
### <code>PortCardBounds.reduce(value:nextValue:).closure@value-merge-nextvalue-uniquingkeyswith</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#PortCardBounds.reduce(value:nextValue:).closure@value-merge-nextvalue-uniquingkeyswith#closure#closure($0, $1)#callsite#value.merge(nextValue(), uniquingKeysWith:
完整签名：closure($0, $1)；源码闭包类型：(Anchor<CGRect>, Anchor<CGRect>) -> Anchor<CGRect>；起止行：286–286；访问级别：private；所属类型/上下文：PortCardBounds.reduce(value:nextValue:)。
功能与设计目的：重复 key 时选新锚点。
输入参数：旧/新 Anchor。
返回值与错误：返回 new。
实现流程：取第二参数。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#PortCardBounds.reduce(value:nextValue:)#method#static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：结果写入 value 字典。
并发及生命周期：同步未逃逸。
边界条件：只在 key 重复时调用。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

