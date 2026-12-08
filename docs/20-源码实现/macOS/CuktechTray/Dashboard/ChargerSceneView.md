# ChargerSceneView.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。实现体条目包含固定字段；行范围是源码定位，不参与 Symbol_ID 或锚点。

## 普通实现体

<a id="sym-chargersceneview-chargerviewpoint-id-getter-sig1"></a>
### <code>ChargerViewpoint.id</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerViewpoint.id#getter#var id: String { get }
完整签名：var id: String { get }；起止行：9–9；访问级别：internal；所属类型：ChargerViewpoint。
功能与设计目的：提供视角枚举的稳定 Identifiable 值。
输入参数：无。
返回值与错误：String，等于 rawValue；无错误。
实现流程：直接读取 rawValue。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步纯读取。
边界条件：由四个静态枚举值限定。
算法及性能：O(1)，不分配可变状态。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerviewpoint-angles-getter-sig1"></a>
### <code>ChargerViewpoint.angles</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerViewpoint.angles#getter#var angles: SIMD2<Float> { get }<Float> { get }<Float> { get }
完整签名：var angles: SIMD2<Float> { get }；起止行：10–16；访问级别：internal；所属类型：ChargerViewpoint。
功能与设计目的：为 front、ports、back、free 视角提供默认二维角度。
输入参数：无。
返回值与错误：SIMD2<Float>；无错误。
实现流程：按 self 分支返回固定角度；front 与 free 共用角度。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步纯读取。
边界条件：只覆盖 ChargerViewpoint 全部枚举值。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-values-for-method-sig1"></a>
### <code>ChargerScreen.values(for:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]
完整签名：static func values(for snapshot: DeviceSnapshot) -> [String]；起止行：25–40；访问级别：internal；所属类型：ChargerScreen。
功能与设计目的：将快照整理成屏幕总功率、连接状态和四端口读数文本。
输入参数：snapshot 为设备快照。
返回值与错误：按固定索引布局的字符串数组；无错误。
实现流程：筛出启用且非合并乘客端口；完整读数时求和，否则显示缺值；逐端口写名称、功率、电压、电流、状态。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.screenText#getter#private var screenText: [String] { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:)#method#static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.format(_:)#method#public static func format(_ w: Double) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:).closure@let-metered-snapshot-ports-filter#closure#closure($0)#callsite#let metered = snapshot.ports.filter</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:).closure@var-values-complete-wattstyle-format-metered-reduce-0#closure#closure($0, $1)#callsite#var values = [complete ? WattStyle.format(metered.reduce(0)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：仅新建数组。
并发及生命周期：同步执行。
边界条件：未连接、端口关闭、合并乘客、无读数、空载分别显示不同状态。
算法及性能：O(p)，p 为快照端口数；输出 O(p) 字符串。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1"></a>
### <code>ChargerScreen.image(for:transparent:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:)#method#static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?
完整签名：static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?；起止行：42–97；访问级别：internal；所属类型：ChargerScreen。
功能与设计目的：绘制 480×720 设备屏幕图层，供平面图和模型贴图使用。
输入参数：snapshot；transparent 控制清屏或绘制不透明底色。
返回值与错误：CGImage?；图像创建失败时为 nil，不抛错。
实现流程：调用 values；创建 NSImage 绘制回调；画总读数、品牌、四端口卡片和状态；不透明模式叠加渐变；转换 CGImage。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:)#method#static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#ClassicDeviceView.screenImage(for:)#method#private static func screenImage(for snapshot: DeviceSnapshot) -> CGImage?</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 480, height: 720), flipped: false)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只写入新图像上下文，无文件与设备状态变更。
并发及生命周期：同步绘制；图像对象在调用链持有。
边界条件：字体名 DINCondensed-Bold 不存在时用系统粗体；transparent 时不画黑底和渐变。
算法及性能：固定尺寸绘制，四端口 O(1)；分配 NSImage/CGImage。
需求及验证证据：需求编号：当前函数索引未标注需求编号；没有针对该屏幕绘制函数的 XCTest；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-image-for-transparent-closure-let-image-nsimage-size-nssize-width-480-height-720-flipped-false-draw-numeric-nested-function-sig1"></a>
### <code>ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false.draw(_:_:_:_:_:numeric:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false.draw(_:_:_:_:_:numeric:)#nested_function#func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor, numeric: Bool = true)
完整签名：func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor, numeric: Bool = true)；起止行：52–58；访问级别：internal；所属类型：ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false。
功能与设计目的：在当前 NSImage 绘图上下文写一段文本。
输入参数：文本、坐标、字号、颜色及数字字体选择。
返回值与错误：Void；无错误。
实现流程：选择 DIN 数字字体或系统字体，调用 NSString.draw。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：绘制到 NSImage 当前上下文。
并发及生命周期：仅在 image(for:) 的同步绘图回调内调用。
边界条件：DIN 字体缺失时退回系统粗体。
算法及性能：每次文本 O(文本长度)；单次图像中多次调用。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-panelimage-for-method-sig1"></a>
### <code>ChargerScreen.panelImage(for:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:)#method#static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?
完整签名：static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?；起止行：99–113；访问级别：internal；所属类型：ChargerScreen。
功能与设计目的：将屏幕图缩放并放置到机身显示区域，作为三维玻璃材质纹理。
输入参数：snapshot。
返回值与错误：CGImage?；底层 image 返回 nil 时为 nil。
实现流程：生成透明屏幕图；按设备尺寸/像素每米创建黑色面板图；将屏幕图绘入指定矩形并转 CGImage。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:)#method#static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:).closure@let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 480, height: panelHeight * pixelsPerMeter), flipped: false)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：分配两张图像对象，不改快照。
并发及生命周期：同步图像合成；结果由 TextureResource 使用。
边界条件：屏幕图片生成失败即返回 nil。
算法及性能：固定尺寸缩放，O(1) 画布操作；临时图像内存与画布像素数成正比。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargersceneview-makensview-context-method-sig1"></a>
### <code>ChargerSceneView.makeNSView(context:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.makeNSView(context:)#method#func makeNSView(context: Context) -> ChargerMetalView
完整签名：func makeNSView(context: Context) -> ChargerMetalView；起止行：130–135；访问级别：internal；所属类型：ChargerSceneView。
功能与设计目的：为 SwiftUI representable 创建原生 MTKView。
输入参数：SwiftUI Context。
返回值与错误：ChargerMetalView；初始化失败时 view.isReady 为 false。
实现流程：创建 view；设置 onUnavailable；未就绪时异步通知 unavailable；返回 view。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.makeNSView(context:).closure@if-view-isready-dispatchqueue-main-async#closure#closure()#callsite#if !view.isReady { DispatchQueue.main.async</code>；框架动态调用：SwiftUI NSViewRepresentable 生命周期回调；装配、更新或销毁时触发。
状态与副作用：创建 Metal/RealityKit 场景；可能排入主队列通知。
并发及生命周期：SwiftUI 创建原生视图时调用；排队闭包捕获 onUnavailable。
边界条件：Renderer 初始化失败后仍返回降级 view，由上层切换平面画面。
算法及性能：初始化成本由 ChargerMetalView.init/buildDevice 决定；分配 GPU/纹理资源。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargersceneview-dismantlensview-coordinator-method-sig1"></a>
### <code>ChargerSceneView.dismantleNSView(_:coordinator:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.dismantleNSView(_:coordinator:)#method#static func dismantleNSView(_ view: ChargerMetalView, coordinator: ())
完整签名：static func dismantleNSView(_ view: ChargerMetalView, coordinator: ())；起止行：136–136；访问级别：internal；所属类型：ChargerSceneView。
功能与设计目的：释放 representable 持有的原生视图资源。
输入参数：view；空 coordinator。
返回值与错误：Void；无错误。
实现流程：调用 view.tearDown。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI NSViewRepresentable 生命周期回调；装配、更新或销毁时触发。
状态与副作用：清理渲染器、纹理、绘制代理、跟踪区及 Metal device。
并发及生命周期：SwiftUI 拆除原生子视图时调用。
边界条件：清理行为由 tearDown 负责。
算法及性能：释放操作随实体子项数量线性变化。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargersceneview-updatensview-context-method-sig1"></a>
### <code>ChargerSceneView.updateNSView(_:context:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.updateNSView(_:context:)#method#func updateNSView(_ view: ChargerMetalView, context: Context)
完整签名：func updateNSView(_ view: ChargerMetalView, context: Context)；起止行：137–145；访问级别：internal；所属类型：ChargerSceneView。
功能与设计目的：把 SwiftUI 最新值和闭包同步到原生场景。
输入参数：原生 view 与 SwiftUI Context。
返回值与错误：Void；无错误。
实现流程：替换五个回调；调用 view.update 传入快照、端口选择、视角、姿态请求、强调及减动偏好。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI NSViewRepresentable 生命周期回调；装配、更新或销毁时触发。
状态与副作用：更新原生视图闭包及渲染状态。
并发及生命周期：跟随 SwiftUI 更新周期调用；闭包引用随下一次更新替换。
边界条件：所有数据来自当前 View 值。
算法及性能：O(1)，渲染工作由 MTKView delegate 延后执行。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-isready-getter-sig1"></a>
### <code>ChargerMetalView.isReady</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.isReady#getter#var isReady: Bool { get }
完整签名：var isReady: Bool { get }；起止行：182–182；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：报告 RealityRenderer 是否成功创建。
输入参数：无。
返回值与错误：Bool，renderer 非 nil 时为 true。
实现流程：读取 renderer。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：与 view 初始化和 tearDown 同寿命。
边界条件：init 捕获初始化错误后 renderer 为 nil；tearDown 后也为 nil。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-isopaque-getter-sig1"></a>
### <code>ChargerMetalView.isOpaque</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.isOpaque#getter#override var isOpaque: Bool { get }
完整签名：override var isOpaque: Bool { get }；起止行：184–184；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：使 MTKView 使用透明层合成。
输入参数：无。
返回值与错误：Bool，固定 false。
实现流程：返回 false。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：无。
并发及生命周期：原生视图存在期间由框架查询。
边界条件：固定透明，不随背景模式变化。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-acceptsfirstresponder-getter-sig1"></a>
### <code>ChargerMetalView.acceptsFirstResponder</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.acceptsFirstResponder#getter#override var acceptsFirstResponder: Bool { get }
完整签名：override var acceptsFirstResponder: Bool { get }；起止行：185–185；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：允许原生三维视图接收鼠标交互焦点。
输入参数：无。
返回值与错误：Bool，固定 true。
实现流程：返回 true。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：无。
并发及生命周期：视图存在期间由 AppKit 查询。
边界条件：不判断具体事件。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-acceptsfirstmouse-for-method-sig1"></a>
### <code>ChargerMetalView.acceptsFirstMouse(for:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.acceptsFirstMouse(for:)#method#override func acceptsFirstMouse(for event: NSEvent?) -> Bool
完整签名：override func acceptsFirstMouse(for event: NSEvent?) -> Bool；起止行：186–186；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：允许窗口首次点击直接落到三维视图。
输入参数：可选 NSEvent，方法不读取。
返回值与错误：Bool，固定 true；无错误。
实现流程：返回 true。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：无。
并发及生命周期：主线程鼠标事件期间调用。
边界条件：忽略 event 内容。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-init-initializer-sig1"></a>
### <code>ChargerMetalView.init()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()
完整签名：init()；起止行：188–236；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：初始化 MetalKit 视图、RealityKit 渲染器、相机、模型、照明和窗口通知。
输入参数：无。
返回值与错误：完成后 renderer 可能为 nil；RealityKit/网格异常被 catch 并记录，构造器不抛错。
实现流程：指定 MTL device 和像素格式；配置暂停/按需绘制；创建 renderer；追加机身和相机；buildDevice；建立环境贴图、方向光和点光；应用初始姿态；注册 App/window 通知。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init(coder:)#initializer#required init(coder: NSCoder)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.applyPose()#method#private func applyPose()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init(coder:)#initializer#required init(coder: NSCoder)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight()#method#private func studioLight() throws -> CGImage</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：创建 GPU 资源、实体和三条通知订阅；失败时记录 NSLog 并置空 renderer。
并发及生命周期：由 SwiftUI 创建流程调用；通知由 deinit/tearDown 移除。
边界条件：Renderer 或模型初始化 throws 时保留可降级视图。
算法及性能：固定几何/光源数量；首次创建会分配网格、纹理及渲染资源；无测量值。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-init-coder-initializer-sig1"></a>
### <code>ChargerMetalView.init(coder:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init(coder:)#initializer#required init(coder: NSCoder)
完整签名：required init(coder: NSCoder)；起止行：238–238；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：满足 NSView 初始化器要求；不支持归档构造。
输入参数：coder。
返回值与错误：不返回；执行 fatalError。
实现流程：直接终止并报告未实现初始化器。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：触发进程级 fatalError。
并发及生命周期：仅解档构造路径。
边界条件：正常 representable 创建使用 init()，不走此入口。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-deinit-deinitializer-sig1"></a>
### <code>ChargerMetalView.deinit</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.deinit#deinitializer#deinit
完整签名：deinit；起止行：239–239；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：移除对象注册的 NotificationCenter 观察者。
输入参数：无。
返回值与错误：Void；无错误。
实现流程：调用 NotificationCenter.default.removeObserver(self)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：解除通知订阅。
并发及生命周期：对象析构时调用；tearDown 也会移除观察者。
边界条件：只移除 self 的观察项。
算法及性能：与该对象观察项数成正比，当前注册三项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-teardown-method-sig1"></a>
### <code>ChargerMetalView.tearDown()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()
完整签名：func tearDown()；起止行：241–256；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：显式结束 MTKView 和 RealityKit 场景资源。
输入参数：无。
返回值与错误：Void；无错误。
实现流程：暂停并禁用按需显示；清除 delegate、动画与通知；移除 tracking area；置空回调和 renderer；清空模型子项、端口边框、纹理；释放 drawables 并置空 device。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect#closure#closure()#callsite#onSelect =</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate#closure#closure()#callsite#onSelect = { _ in }</code>; <code>onRotate =</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover#closure#closure()#callsite#onSelect = { _ in }</code>; <code>onRotate = {}</code>; <code>onHover =</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject#closure#closure()#callsite#onSelect = { _ in }</code>; <code>onRotate = {}</code>; <code>onHover = { _ in }</code>; <code>onProject =</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject-in-onunavailable#closure#closure()#callsite#onSelect = { _ in }</code>; <code>onRotate = {}</code>; <code>onHover = { _ in }</code>; <code>onProject = { _, _ in }</code>; <code>onUnavailable =</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：解除回调、通知、实体及 GPU 资源引用。
并发及生命周期：SwiftUI 原生视图拆除时执行；当前实现不等待异步 GPU 完成回调。
边界条件：重复由 deinit 移除通知；源码未声明 tearDown 可重复调用的完整幂等保证。
算法及性能：实体清除 O(实体数)，释放资源成本由 MetalKit 决定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-reportunavailable-method-sig1"></a>
### <code>ChargerMetalView.reportUnavailable()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.reportUnavailable()#method#private func reportUnavailable()
完整签名：private func reportUnavailable()；起止行：258–262；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：将渲染不可用事件通知 SwiftUI。
输入参数：无。
返回值与错误：Void。
实现流程：排入主队列闭包并弱捕获 self；执行当前 onUnavailable。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.reportUnavailable().closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只排队主线程回调；闭包返回后释放捕获。
并发及生命周期：主队列异步；self 已析构时闭包不执行。
边界条件：draw 中的调用由 unavailableReported 状态限制为一次。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-setframesize-method-sig1"></a>
### <code>ChargerMetalView.setFrameSize(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.setFrameSize(_:)#method#override func setFrameSize(_ newSize: NSSize)
完整签名：override func setFrameSize(_ newSize: NSSize)；起止行：264–267；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：尺寸变化后安排 drawable 布局更新。
输入参数：新 NSSize。
返回值与错误：Void。
实现流程：先调用 super.setFrameSize，再设 needsLayout。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：请求视图布局。
并发及生命周期：随 AppKit 窗口布局调用。
边界条件：不直接改 drawableSize。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-viewdidmovetowindow-method-sig1"></a>
### <code>ChargerMetalView.viewDidMoveToWindow()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.viewDidMoveToWindow()#method#override func viewDidMoveToWindow()
完整签名：override func viewDidMoveToWindow()；起止行：269–274；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：处理视图进出窗口和帧请求。
输入参数：无。
返回值与错误：Void。
实现流程：调用 super；脱离窗口时暂停、清除 motion 并释放 drawables；标记布局并请求帧。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：暂停动画或请求渲染；窗口切换改变 drawable 持有状态。
并发及生命周期：跟随 NSView 窗口归属变化。
边界条件：window 为 nil 时只走暂停分支，随后 requestFrame 会因无 window 返回。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-layout-method-sig1"></a>
### <code>ChargerMetalView.layout()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.layout()#method#override func layout()
完整签名：override func layout()；起止行：276–283；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：以窗口 backing scale 更新 drawable 像素尺寸并请求帧。
输入参数：无。
返回值与错误：Void。
实现流程：调用 super；尺寸非正则返回；读取 backingScaleFactor；仅在大小变化时写 drawableSize；requestFrame。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：可能更新 drawableSize 和 needsDisplay。
并发及生命周期：窗口布局时调用。
边界条件：宽或高不大于零时提前返回。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-viewdidchangebackingproperties-method-sig1"></a>
### <code>ChargerMetalView.viewDidChangeBackingProperties()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.viewDidChangeBackingProperties()#method#override func viewDidChangeBackingProperties()
完整签名：override func viewDidChangeBackingProperties()；起止行：285–289；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：显示器缩放改变后重新布局并安排帧。
输入参数：无。
返回值与错误：Void。
实现流程：调用 super；标记 needsLayout；requestFrame。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：触发布局/显示刷新。
并发及生命周期：跟随窗口 backing 属性变化。
边界条件：不直接读新缩放比例，layout 负责更新。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-requestframe-method-sig1"></a>
### <code>ChargerMetalView.requestFrame()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()
完整签名：private func requestFrame()；起止行：291–297；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：标记待绘制帧并在尺寸就绪时请求 needsDisplay。
输入参数：无。
返回值与错误：Void。
实现流程：置 frameRequested；要求 window 和正尺寸；以 backing scale 计算目标 drawableSize；尺寸未同步时标 needsLayout，否则 needsDisplay。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.applyPose()#method#private func applyPose()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.layout()#method#override func layout()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mtkView(_:drawableSizeWillChange:)#method#func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.redisplay(_:)#method#@objc private func redisplay(_ notification: Notification)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)#method#func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.viewDidChangeBackingProperties()#method#override func viewDidChangeBackingProperties()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.viewDidMoveToWindow()#method#override func viewDidMoveToWindow()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：修改帧请求标志及原生绘制调度状态。
并发及生命周期：同步调用，最终由 MTKViewDelegate.draw(in:)消费。
边界条件：窗口缺失或尺寸无效时保留 frameRequested 并返回。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-method-sig1"></a>
### <code>ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)#method#func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool)
完整签名：func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool)；起止行：299–318；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：接收 SwiftUI 输入并决定画面刷新或镜头移动。
输入参数：快照、选择/悬停端口、视角、姿态请求计数、模式强调及减动偏好。
返回值与错误：Void。
实现流程：保存旧模式并比较端口选择；更新本地快照和选择；姿态计数变化时移动至视角；否则真实模式回读且前后台条件符合时短暂强调镜头；状态文本/选择变化或已有帧请求时 requestFrame。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.move(to:animated:)#method#private func move(to target: SIMD2<Float>, animated: Bool)<Float>, animated: Bool)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新渲染输入和 motion；不修改设备供电状态。
并发及生命周期：SwiftUI 原生视图更新周期调用；动画在 draw(in:) 推进。
边界条件：模式强调只处理 1...4 且旧模式大于 0；初次姿态不动画；reduceMotion 禁止镜头动画。
算法及性能：O(p) 仅在 selectionKey 后续计算时；此方法自身 O(1)。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-selectionkey-getter-sig1"></a>
### <code>ChargerMetalView.selectionKey</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.selectionKey#getter#private var selectionKey: Int { get }
完整签名：private var selectionKey: Int { get }；起止行：320–327；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：压缩当前选择、合并通道、强调、悬停及读数可用状态为绘制比较键。
输入参数：无。
返回值与错误：Int 位组合。
实现流程：遍历端口算 missing 位；将 selectedPort、mergedOwner、modeEmphasis、hoveredPort 与位掩码编码。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.selectionKey.closure@let-unavailable-snapshot-ports-reduce-0#closure#closure(value, port)#callsite#let unavailable = snapshot.ports.reduce(0)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步计算。
边界条件：端口索引按 1...4 映射位；合并端口按 owner 取数据。
算法及性能：O(p)，p 为端口数；不分配集合。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-screentext-getter-sig1"></a>
### <code>ChargerMetalView.screenText</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.screenText#getter#private var screenText: [String] { get }
完整签名：private var screenText: [String] { get }；起止行：328–330；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：读取当前快照对应的屏幕文字。
输入参数：无。
返回值与错误：[String]。
实现流程：调用 ChargerScreen.values(for:)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步计算。
边界条件：与当前 snapshot 一致。
算法及性能：O(p)，重新生成数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-draw-in-method-sig1"></a>
### <code>ChargerMetalView.draw(in:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)
完整签名：func draw(in view: MTKView)；起止行：332–400；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：提交单帧 RealityKit 渲染，并同步屏幕纹理、端口材质和端口锚点。
输入参数：MTKView 回调参数；实际使用当前实例状态。
返回值与错误：Void；内部绘制错误被捕获、记录并通知 unavailable，不向框架抛出。
实现流程：先判 renderer、活动/请求帧、窗口可见和尺寸；drawable 不存在时释放并最多排一个 retry；更新平滑姿态；文字变化时替换面板纹理；选择变化时逐端口改材质；调用 renderer.updateAndRender，completion present；提交缓存状态并发布端口坐标。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight()#method#private func studioLight() throws -> CGImage</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:).closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:).closure@try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete#closure#closure()#callsite#try renderer.updateAndRender(deltaTime: 0, cameraOutput: output, onComplete:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection()#method#private func publishPortProjection()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.reportUnavailable()#method#private func reportUnavailable()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:)#method#static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：呈交 drawable；改 texture/material、渲染缓存、frameRequested、renderedSize；失败时 NSLog 并报告 unavailable。
并发及生命周期：MTKView 绘制回调；present 在 RealityKit completion 中发生；不可见/最小化窗口释放 drawables。
边界条件：非活动窗口只有显式帧或尺寸变化才绘制；drawable 为空时仅排一个主队列重绘请求。
算法及性能：每帧 O(端口数) 材质更新和固定相机渲染；CPU/GPU耗时及帧率未知。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mtkview-drawablesizewillchange-method-sig1"></a>
### <code>ChargerMetalView.mtkView(_:drawableSizeWillChange:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mtkView(_:drawableSizeWillChange:)#method#func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)
完整签名：func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)；起止行：402–406；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：drawable 尺寸变化时调整相机距离以维持设备画面比例。
输入参数：MTKView 与新 CGSize。
返回值与错误：Void。
实现流程：尺寸为正时按宽高比设置 camera.position.z，再 requestFrame。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：MetalKit MTKViewDelegate 动态调用；绘制或 drawable 尺寸变化时触发。
状态与副作用：修改 camera.position 并请求绘制。
并发及生命周期：MetalKit 尺寸回调；与视图布局同步。
边界条件：非正尺寸直接返回；高度分母至少为 1。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-redisplay-method-sig1"></a>
### <code>ChargerMetalView.redisplay(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.redisplay(_:)#method#@objc private func redisplay(_ notification: Notification)
完整签名：@objc private func redisplay(_ notification: Notification)；起止行：408–417；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：应用活跃/失活或窗口遮挡变化时停止无效动画并请求可见帧。
输入参数：Notification。
返回值与错误：Void。
实现流程：应用不活跃或窗口不可见时暂停、清 motion、释放 drawables；应用重新激活或通知对象为当前窗口时 requestFrame。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：AppKit selector 动态派发；对应通知或控件事件发生时触发。
状态与副作用：改 isPaused、motion 和 drawable 状态。
并发及生命周期：通知回调；观察项由 tearDown/deinit 清除。
边界条件：只对应用激活通知或当前窗口对象请求绘制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mousedown-with-method-sig1"></a>
### <code>ChargerMetalView.mouseDown(with:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseDown(with:)#method#override func mouseDown(with event: NSEvent)
完整签名：override func mouseDown(with event: NSEvent)；起止行：419–421；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：记录拖动起点并把键盘/鼠标焦点设到模型视图。
输入参数：NSEvent。
返回值与错误：Void。
实现流程：清零 dragDistance；保存窗口坐标；makeFirstResponder(self)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：更新 dragDistance、dragPoint 与 responder。
并发及生命周期：主线程鼠标事件。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mousedragged-with-method-sig1"></a>
### <code>ChargerMetalView.mouseDragged(with:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseDragged(with:)#method#override func mouseDragged(with event: NSEvent)
完整签名：override func mouseDragged(with event: NSEvent)；起止行：422–434；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：按拖动位移旋转实体，并在首次越过阈值时报告自由旋转。
输入参数：NSEvent。
返回值与错误：Void。
实现流程：取消 motion 并暂停；计算 dx/dy；累计曼哈顿拖动距离；首次达到 4 调 onRotate；更新角度并夹紧俯仰；applyPose。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.applyPose()#method#private func applyPose()</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：改 dragDistance、dragPoint、angles、motion 和视图绘制状态。
并发及生命周期：主线程鼠标事件。
边界条件：俯仰限制在 ±π/2；4 点阈值用于区分点击和拖动。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mouseup-with-method-sig1"></a>
### <code>ChargerMetalView.mouseUp(with:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseUp(with:)#method#override func mouseUp(with event: NSEvent)
完整签名：override func mouseUp(with event: NSEvent)；起止行：435–438；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：未形成拖动时按拾取结果选择端口。
输入参数：NSEvent。
返回值与错误：Void。
实现流程：dragDistance 达 4 则返回；否则转换点击点并调用 port(at:)；命中时调用 onSelect。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.port(at:)#method#private func port(at point: CGPoint) -> Int?</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：可能改变上层 selectedPort。
并发及生命周期：主线程鼠标事件。
边界条件：拖动不触发选择；被机身遮挡的接口由 port(at:) 排除。
算法及性能：O(端口数)，当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-updatetrackingareas-method-sig1"></a>
### <code>ChargerMetalView.updateTrackingAreas()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.updateTrackingAreas()#method#override func updateTrackingAreas()
完整签名：override func updateTrackingAreas()；起止行：439–444；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：替换追踪区域以接收窗口内悬停事件。
输入参数：无。
返回值与错误：Void。
实现流程：先调用 super；移除旧 area；创建覆盖可视区域且在 key window 激活的 tracking area；添加并保存。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：替换 portTracking。
并发及生命周期：跟随 AppKit tracking area 更新；tearDown 移除。
边界条件：rect 为 zero，使用 inVisibleRect。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mousemoved-with-method-sig1"></a>
### <code>ChargerMetalView.mouseMoved(with:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseMoved(with:)#method#override func mouseMoved(with event: NSEvent)
完整签名：override func mouseMoved(with event: NSEvent)；起止行：445–445；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：将鼠标位置转换成悬停端口并通知上层。
输入参数：NSEvent。
返回值与错误：Void。
实现流程：换算到 view 坐标；调用 port(at:)；把 Int? 传给 onHover。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.port(at:)#method#private func port(at point: CGPoint) -> Int?</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：上层 hoveredPort 可能变化。
并发及生命周期：主线程鼠标事件。
边界条件：未命中时传 nil。
算法及性能：O(端口数)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-mouseexited-with-method-sig1"></a>
### <code>ChargerMetalView.mouseExited(with:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseExited(with:)#method#override func mouseExited(with event: NSEvent)
完整签名：override func mouseExited(with event: NSEvent)；起止行：446–446；访问级别：internal；所属类型：ChargerMetalView。
功能与设计目的：清除悬停端口状态。
输入参数：NSEvent，未读取。
返回值与错误：Void。
实现流程：调用 onHover(nil)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：上层 hoveredPort 变为 nil。
并发及生命周期：主线程鼠标事件。
边界条件：离开视图一律清除。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-port-at-method-sig1"></a>
### <code>ChargerMetalView.port(at:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.port(at:)#method#private func port(at point: CGPoint) -> Int?
完整签名：private func port(at point: CGPoint) -> Int?；起止行：448–467；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：在相机射线与旋转后的接口面相交处命中端口。
输入参数：视图局部 CGPoint。
返回值与错误：命中端口 1...4，否则 nil；无错误。
实现流程：由视场角/长宽比构造相机射线；变换到机身局部坐标；验证相机位于接口外侧且射线朝向接口；求交点并按各口尺寸匹配。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseMoved(with:)#method#override func mouseMoved(with event: NSEvent)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseUp(with:)#method#override func mouseUp(with event: NSEvent)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步鼠标事件计算。
边界条件：背面不可见、射线方向不对或点击落在口区外均返回 nil；USB-A 使用独立尺寸。
算法及性能：O(4)，常数空间。
需求及验证证据：需求编号：当前函数索引未标注需求编号；没有针对该 3D 射线选口函数的 XCTest；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-publishportprojection-method-sig1"></a>
### <code>ChargerMetalView.publishPortProjection()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection()#method#private func publishPortProjection()
完整签名：private func publishPortProjection()；起止行：469–491；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：发布四端口中心、出口点和设备外框的归一化位置。
输入参数：无。
返回值与错误：Void。
实现流程：判断接口面朝向；逐端口调用 project；投影设备八个边界角；归一化；与上次值比较；变化时异步调用 onProject。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.project(_:)#method#private func project(_ local: SIMD3<Float>) -> CGPoint?<Float>) -> CGPoint?</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection().closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection().closure@let-points-portcenters-map#closure#closure(z)#callsite#let points = portCenters.map</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 projectedPorts/projectedBounds；可能排主队列回调。
并发及生命周期：由绘制流程调用；派发闭包弱捕获 self。
边界条件：背向相机或坐标不可投影时对应端口为 nil；结果未改变时不通知。
算法及性能：4 口加 8 个角，固定 O(1)；临时数组上限为四项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-project-method-sig1"></a>
### <code>ChargerMetalView.project(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.project(_:)#method#private func project(_ local: SIMD3<Float>) -> CGPoint?<Float>) -> CGPoint?<Float>) -> CGPoint?
完整签名：private func project(_ local: SIMD3<Float>) -> CGPoint?；起止行：493–500；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：将机身局部三维坐标映射到视图二维点。
输入参数：机身局部 SIMD3<Float>。
返回值与错误：CGPoint?；位于近裁剪面后方返回 nil。
实现流程：旋转点并减相机位置；检查 z 与 near；按透视视场角和 aspect 求归一化坐标。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection()#method#private func publishPortProjection()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步绘制阶段计算。
边界条件：p.z 必须小于负 near。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-applypose-method-sig1"></a>
### <code>ChargerMetalView.applyPose()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.applyPose()#method#private func applyPose()
完整签名：private func applyPose()；起止行：502–505；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：把 angles 转成机身四元数方向并请求绘制。
输入参数：无。
返回值与错误：Void。
实现流程：按 x/y 轴角度组合 quaternion，写 charger.orientation，requestFrame。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.mouseDragged(with:)#method#override func mouseDragged(with event: NSEvent)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.move(to:animated:)#method#private func move(to target: SIMD2<Float>, animated: Bool)<Float>, animated: Bool)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.requestFrame()#method#private func requestFrame()</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：改变实体方向和绘制状态。
并发及生命周期：同步主线程交互或视角更新。
边界条件：角度范围由调用者维护。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-move-to-animated-method-sig1"></a>
### <code>ChargerMetalView.move(to:animated:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.move(to:animated:)#method#private func move(to target: SIMD2<Float>, animated: Bool)<Float>, animated: Bool)<Float>, animated: Bool)
完整签名：private func move(to target: SIMD2<Float>, animated: Bool)；起止行：507–518；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：立即或动画移动镜头姿态到目标角度。
输入参数：目标角度、是否动画。
返回值与错误：Void。
实现流程：动画且 app active 时记录 from/to/start，设 60 FPS 并解除暂停；否则清 motion、暂停、赋角度并 applyPose。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)#method#func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.applyPose()#method#private func applyPose()</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：改 motion、preferredFramesPerSecond、isPaused、angles 或实体 orientation。
并发及生命周期：动画帧由 draw(in:) 推进；不活跃时走立即姿态。
边界条件：reduceMotion 在调用点转为 animated=false。
算法及性能：O(1)，动画渲染资源由 MTKView 管理。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-builddevice-method-sig1"></a>
### <code>ChargerMetalView.buildDevice()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws
完整签名：private func buildDevice() throws；起止行：520–610；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：用米制基础几何生成 AD1204U 机身、显示屏、折叠插脚、品牌文字和四接口。
输入参数：无。
返回值与错误：Void；网格/纹理/面板图创建失败时 throw，调用者 init 捕获。
实现流程：创建多类材质；构造倒角机壳、端盖和屏幕边框；生成面板纹理；添加接缝、插脚、铭文、按键、接口板和逐口边框/腔体/插舌/标签。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:openBottom:openFront:)#method#private func beveledPrism(width: Float, height: Float, depth: Float, radius: Float, bevel: Float, openBottom: Bool = false, openFront: Bool = false) throws -> MeshResource</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.box(_:radius:at:material:)#method#@discardableResult private func box(_ size: SIMD3<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.face(width:height:radius:at:material:)#method#@discardableResult private func face(width: Float, height: Float, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, material: any RealityKit.Material) -> ModelEntity</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.portOpening(width:height:usbA:)#method#private func portOpening(width: Float, height: Float, usbA: Bool) throws -> MeshResource</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.portPlate(centers:)#method#private func portPlate(centers: [Float]) throws -> MeshResource</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.text(_:size:color:)#method#private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:)#method#static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：向 charger 添加固定实体并写 portRims/screenTexture；失败时由 init 丢弃 renderer。
并发及生命周期：初始化阶段一次性建模；对象销毁时由 tearDown 清空。
边界条件：屏幕图 nil 时抛 CocoaError(.fileReadUnknown)；几何尺寸为源内固定值。
算法及性能：生成固定数量实体、四个接口和固定细分网格；CPU 建网格与纹理内存用量未实测。
需求及验证证据：需求编号：R-16；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1"></a>
### <code>ChargerMetalView.box(_:radius:at:material:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.box(_:radius:at:material:)#method#@discardableResult private func box(_ size: SIMD3<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity
完整签名：@discardableResult private func box(_ size: SIMD3<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity；起止行：612–615；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：生成圆角盒子并立即添加到 charger。
输入参数：三轴尺寸、圆角、位置、RealityKit 材质。
返回值与错误：ModelEntity；mesh 工厂不抛错。
实现流程：generateBox；创建 ModelEntity；设位置；加为 charger 子项；返回。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：新增实体到 charger.children。
并发及生命周期：仅 buildDevice 初始化期调用。
边界条件：尺寸和圆角取决于调用点常量。
算法及性能：单实体 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1"></a>
### <code>ChargerMetalView.face(width:height:radius:at:material:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.face(width:height:radius:at:material:)#method#@discardableResult private func face(width: Float, height: Float, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, material: any RealityKit.Material) -> ModelEntity<Float>, material: any RealityKit.Material) -> ModelEntity
完整签名：@discardableResult private func face(width: Float, height: Float, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity；起止行：616–619；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：生成圆角平面、放置并附着到 charger。
输入参数：宽、高、圆角、三维位置、材质。
返回值与错误：ModelEntity。
实现流程：generatePlane；构造实体；赋位置；加子项；返回。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：新增实体。
并发及生命周期：初始化期调用。
边界条件：尺寸由调用点传入。
算法及性能：单平面 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-text-size-color-method-sig1"></a>
### <code>ChargerMetalView.text(_:size:color:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.text(_:size:color:)#method#private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity
完整签名：private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity；起止行：620–624；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：将模型标注文字转成 UnlitMaterial 的挤出网格并添加。
输入参数：字符串、字体尺寸、NSColor。
返回值与错误：ModelEntity；该实现不显式抛错。
实现流程：generateText；创建实体；加到 charger；返回。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：新增文本实体。
并发及生命周期：初始化期调用。
边界条件：字体和文字几何使用硬编码参数。
算法及性能：复杂度随字符串字形数增长；网格资源未测量。
需求及验证证据：需求编号：当前函数索引未标注需求编号；没有针对 3D 文本实体构建的 XCTest；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-beveledprism-width-height-depth-radius-bevel-openbottom-openfront-method-sig1"></a>
### <code>ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:openBottom:openFront:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:openBottom:openFront:)#method#private func beveledPrism(width: Float, height: Float, depth: Float, radius: Float, bevel: Float, openBottom: Bool = false, openFront: Bool = false) throws -> MeshResource
完整签名：private func beveledPrism(width: Float, height: Float, depth: Float, radius: Float, bevel: Float, openBottom: Bool = false, openFront: Bool = false) throws -> MeshResource；起止行：627–678；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：按圆角轮廓与独立边缘倒角生成闭合或指定开口的棱柱网格。
输入参数：尺寸、角半径、倒角宽度、openBottom/openFront 开口选项。
返回值与错误：MeshResource；generate(from:) 错误向上传播。
实现流程：生成圆角环截面位置/法线；按相邻环写三角面；按开口条件跳过面；添加端面扇形；组 MeshDescriptor 并生成资源。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只分配本地 positions/normals/indices 数组。
并发及生命周期：初始化期同步构造。
边界条件：开口条件仅跳过指定 ring/point 或 front 端面；调用者提供有效尺寸组合。
算法及性能：复杂度 O(rings×cornerSteps)，临时内存随顶点/索引数线性增长；参数细分固定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-portopening-width-height-usba-method-sig1"></a>
### <code>ChargerMetalView.portOpening(width:height:usbA:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.portOpening(width:height:usbA:)#method#private func portOpening(width: Float, height: Float, usbA: Bool) throws -> MeshResource
完整签名：private func portOpening(width: Float, height: Float, usbA: Bool) throws -> MeshResource；起止行：681–712；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：构造带空心口沿和内壁的接口边框。
输入参数：宽、高及 USB-A 标志。
返回值与错误：MeshResource；generate(from:) 错误传播。
实现流程：选圆角；生成三层轮廓顶点和法线；连接层间三角形并逐面指定材质；生成网格。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：分配本地网格数组。
并发及生命周期：初始化期同步执行。
边界条件：usbA 改变圆角；层数、轮廓采样固定。
算法及性能：固定 3×36 轮廓点，O(1) 常数规模。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-portplate-centers-method-sig1"></a>
### <code>ChargerMetalView.portPlate(centers:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.portPlate(centers:)#method#private func portPlate(centers: [Float]) throws -> MeshResource
完整签名：private func portPlate(centers: [Float]) throws -> MeshResource；起止行：715–758；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：生成四个开口区域的接口底板，避免口沿间露出透明画布。
输入参数：端口 z 中心数组。
返回值与错误：MeshResource；generate(from:) 错误传播。
实现流程：定义局部 quad；按中心逆序生成口间矩形、左右矩形和圆角补片；补齐末端；设统一法线并生成网格。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：分配本地网格数组。
并发及生命周期：初始化期同步构造。
边界条件：当前输入四个固定中心；USB-A 使用较大开口。
算法及性能：O(p×36)，p 为 centers 个数；当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-portplate-centers-quad-nested-function-sig1"></a>
### <code>ChargerMetalView.portPlate(centers:).quad(_:_:_:_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.portPlate(centers:).quad(_:_:_:_:)#nested_function#func quad(_ x0: Float, _ x1: Float, _ z0: Float, _ z1: Float)
完整签名：func quad(_ x0: Float, _ x1: Float, _ z0: Float, _ z1: Float)；起止行：717–721；访问级别：private；所属类型：ChargerMetalView.portPlate(centers:)。
功能与设计目的：向 portPlate 的顶点和索引数组追加一个矩形。
输入参数：矩形 x/z 边界。
返回值与错误：Void。
实现流程：用当前位置作为 UInt32 起点；追加四个顶点和两个三角形。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：修改捕获的 positions、indices。
并发及生命周期：只在 portPlate 同步调用。
边界条件：坐标顺序由调用点提供。
算法及性能：O(1)，追加固定六个索引。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-studiolight-method-sig1"></a>
### <code>ChargerMetalView.studioLight()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight()#method#private func studioLight() throws -> CGImage
完整签名：private func studioLight() throws -> CGImage；起止行：760–776；访问级别：private；所属类型：ChargerMetalView。
功能与设计目的：生成用于 RealityRenderer 环境光照的 512×256 渐变环境图。
输入参数：无。
返回值与错误：CGImage；渐变或 cgImage 转换失败时 throw CocoaError(.fileReadUnknown)。
实现流程：创建 NSImage 绘制回调；生成背景与柔光渐变；绘制三块区域；取 CGImage，否则抛错。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.init()#initializer#init()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight().closure@let-image-nsimage-size-nssize-width-512-height-256-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 512, height: 256), flipped: false)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：分配环境图像。
并发及生命周期：同步初始化阶段；EnvironmentResource 持有其派生资源。
边界条件：任一 NSGradient 初始化失败，绘制回调返回 false；CGImage 失败抛错。
算法及性能：固定画布像素规模，内存 O(512×256)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体

<a id="sym-chargersceneview-chargerscreen-values-for-closure-let-metered-snapshot-ports-filter-closure-sig1"></a>
### <code>ChargerScreen.values(for:).closure@let-metered-snapshot-ports-filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:).closure@let-metered-snapshot-ports-filter#closure#closure($0)#callsite#let metered = snapshot.ports.filter
完整签名：closure($0)；源码闭包类型：(_ port: PortSlot) -> Bool；起止行：26–26；访问级别：internal；所属类型/上下文：ChargerScreen.values(for:)。
功能与设计目的：父实现体 Symbol_ID 为 src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#CuktechTray.ChargerScreen.values(for:)#static-method#(snapshot: DeviceSnapshot) -> [String]；语法位置为 snapshot.ports.filter；同调用点序号 1；filter 调用时触发。
输入参数：当前端口；捕获 snapshot。
返回值与错误：Bool；不修改状态。
实现流程：判断 enabled 且非 merged passenger。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步执行，未逃逸。
边界条件：只参与当前 snapshot.ports。
算法及性能：每个端口 O(1)，整体 O(p)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-values-for-closure-var-values-complete-wattstyle-format-metered-reduce-0-closure-sig1"></a>
### <code>ChargerScreen.values(for:).closure@var-values-complete-wattstyle-format-metered-reduce-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:).closure@var-values-complete-wattstyle-format-metered-reduce-0#closure#closure($0, $1)#callsite#var values = [complete ? WattStyle.format(metered.reduce(0)
完整签名：closure($0, $1)；源码闭包类型：(_ total: Double, _ port: PortSlot) -> Double；起止行：28–28；访问级别：internal；所属类型/上下文：ChargerScreen.values(for:)。
功能与设计目的：父实现体为 ChargerScreen.values；语法位置为 metered.reduce；同调用点序号 1；complete 为 true 时执行。
输入参数：累计功率与当前端口；捕获 metered。
返回值与错误：新的累计 Double。
实现流程：累计 port.watts。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：不改原数组或快照。
并发及生命周期：同步未逃逸。
边界条件：仅 complete 条件下读取。
算法及性能：O(p)，常量空间。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-image-for-transparent-closure-let-image-nsimage-size-nssize-width-480-height-720-flipped-false-closure-sig1"></a>
### <code>ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 480, height: 720), flipped: false)
完整签名：closure(rect)；源码闭包类型：(_ rect: NSRect) -> Bool；起止行：44–95；访问级别：internal；所属类型/上下文：ChargerScreen.image(for:transparent:)。
功能与设计目的：父实现体为 ChargerScreen.image；语法位置为 NSImage(size:flipped:drawingHandler:)；序号 1；NSImage 需要绘制该图时触发。
输入参数：绘图矩形；捕获 values、transparent 和局部 draw 函数。
返回值与错误：Bool，成功绘制后 true；无抛错。
实现流程：清空透明区或填黑底；绘总读数和品牌；循环绘四个端口卡；非透明图再画渐变。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.image(for:transparent:)#method#static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit NSImage 绘图回调；执行图像绘制时触发。
状态与副作用：写当前图形上下文。
并发及生命周期：同步执行于 image(for:)；闭包未逃逸。
边界条件：端口偏移按四个槽位固定；transparent 关闭底色及渐变。
算法及性能：固定四口、多段文字和路径，O(1)；画布 480×720。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargerscreen-panelimage-for-closure-let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false-closure-sig1"></a>
### <code>ChargerScreen.panelImage(for:).closure@let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:).closure@let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 480, height: panelHeight * pixelsPerMeter), flipped: false)
完整签名：closure(rect)；源码闭包类型：(_ rect: NSRect) -> Bool；起止行：104–111；访问级别：internal；所属类型/上下文：ChargerScreen.panelImage(for:)。
功能与设计目的：父实现体为 ChargerScreen.panelImage；语法位置为 NSImage(size:flipped:drawingHandler:)；序号 1；NSImage 执行绘制时触发。
输入参数：绘图矩形；捕获 screen 与 pixelsPerMeter。
返回值与错误：Bool，完成合成后 true。
实现流程：填黑色面板；把屏幕图绘入模型对应矩形。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.panelImage(for:)#method#static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit NSImage 绘图回调；执行图像绘制时触发。
状态与副作用：写当前图形上下文。
并发及生命周期：同步，闭包未逃逸。
边界条件：screen 已在外层成功构造。
算法及性能：固定画布与目标矩形。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargersceneview-makensview-context-closure-if-view-isready-dispatchqueue-main-async-closure-sig1"></a>
### <code>ChargerSceneView.makeNSView(context:).closure@if-view-isready-dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.makeNSView(context:).closure@if-view-isready-dispatchqueue-main-async#closure#closure()#callsite#if !view.isReady { DispatchQueue.main.async
完整签名：closure()；源码闭包类型：() -> Void；起止行：133–133；访问级别：internal；所属类型/上下文：ChargerSceneView.makeNSView(context:)。
功能与设计目的：父实现体为 ChargerSceneView.makeNSView；语法位置为 DispatchQueue.main.async；序号 1；view 未就绪时排队执行。
输入参数：无；捕获 onUnavailable。
返回值与错误：Void。
实现流程：调用 onUnavailable。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerSceneView.makeNSView(context:)#method#func makeNSView(context: Context) -> ChargerMetalView</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 队列闭包；对应队列派发时触发。
状态与副作用：通知上层改用经典平面实体视图。
并发及生命周期：异步主队列；捕获的回调值随闭包持有。
边界条件：由 isReady false 决定是否排队。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-closure-private-let-accentmaterials-theme-portcolors-map-closure-sig1"></a>
### <code>ChargerMetalView.closure@private-let-accentmaterials-theme-portcolors-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.closure@private-let-accentmaterials-theme-portcolors-map#closure#closure($0)#callsite#private let accentMaterials = Theme.portColors.map
完整签名：closure($0)；源码闭包类型：(_ color: Color) -> UnlitMaterial；起止行：157–157；访问级别：internal；所属类型/上下文：ChargerMetalView。
功能与设计目的：父声明为 ChargerMetalView.accentMaterials；语法位置为 Theme.portColors.map；序号 1；类型实例化时触发。
输入参数：端口 Color；不捕获可变状态。
返回值与错误：用 NSColor 转换结果建 UnlitMaterial。
实现流程：逐项把 Theme.portColors 转成 RealityKit 无光照材质。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：初始化材质数组。
并发及生命周期：ChargerMetalView 初始化期间同步执行。
边界条件：输出个数等于 Theme.portColors 个数。
算法及性能：O(端口色数)，当前四项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。






<a id="sym-chargersceneview-chargermetalview-teardown-closure-onselect-closure-sig1"></a>
### <code>ChargerMetalView.tearDown().closure@onselect</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect#closure#closure()#callsite#onSelect =
完整签名：closure()；源码闭包类型：( Int) -> Void；起止行：249–249；访问级别：internal；所属类型/上下文：ChargerMetalView.tearDown()。
功能与设计目的：父实现体为 ChargerMetalView.tearDown；语法位置为 onSelect 赋值；序号 1；清理时安装。
输入参数：端口号；无捕获。
返回值与错误：Void。
实现流程：空操作。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：解除原回调持有。
并发及生命周期：清理同步执行；作为 teardown 后回调占位。
边界条件：不再通知上层。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-teardown-closure-onselect-in-onrotate-closure-sig1"></a>
### <code>ChargerMetalView.tearDown().closure@onselect-in-onrotate</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate#closure#closure()#callsite#onSelect = { _ in }; onRotate =
完整签名：closure()；源码闭包类型：() -> Void；起止行：249–249；访问级别：internal；所属类型/上下文：ChargerMetalView.tearDown()。
功能与设计目的：父实现体为 ChargerMetalView.tearDown；语法位置为 onRotate 赋值；序号 1；清理时安装。
输入参数：无；无捕获。
返回值与错误：Void。
实现流程：空操作。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：解除原回调持有。
并发及生命周期：清理同步执行。
边界条件：不再通知 SwiftUI 进入自由旋转。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-teardown-closure-onselect-in-onrotate-onhover-closure-sig1"></a>
### <code>ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover#closure#closure()#callsite#onSelect = { _ in }; onRotate = {}; onHover =
完整签名：closure()；源码闭包类型：( Int?) -> Void；起止行：249–249；访问级别：internal；所属类型/上下文：ChargerMetalView.tearDown()。
功能与设计目的：父实现体为 ChargerMetalView.tearDown；语法位置为 onHover 赋值；序号 1。
输入参数：可选端口；无捕获。
返回值与错误：Void。
实现流程：空操作。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：解除原回调持有。
并发及生命周期：清理时同步替换。
边界条件：忽略全部悬停输入。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-teardown-closure-onselect-in-onrotate-onhover-in-onproject-closure-sig1"></a>
### <code>ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject#closure#closure()#callsite#onSelect = { _ in }; onRotate = {}; onHover = { _ in }; onProject =
完整签名：closure()；源码闭包类型：([ChargerPortAnchor?], CGRect) -> Void；起止行：249–249；访问级别：internal；所属类型/上下文：ChargerMetalView.tearDown()。
功能与设计目的：父实现体为 ChargerMetalView.tearDown；语法位置为 onProject 赋值；序号 1。
输入参数：端口锚点及设备矩形；无捕获。
返回值与错误：Void。
实现流程：空操作。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：解除原坐标回调持有。
并发及生命周期：清理时同步替换。
边界条件：不再向上层发布坐标。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-teardown-closure-onselect-in-onrotate-onhover-in-onproject-in-onunavailable-closure-sig1"></a>
### <code>ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject-in-onunavailable</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown().closure@onselect-in-onrotate-onhover-in-onproject-in-onunavailable#closure#closure()#callsite#onSelect = { _ in }; onRotate = {}; onHover = { _ in }; onProject = { _, _ in }; onUnavailable =
完整签名：closure()；源码闭包类型：() -> Void；起止行：249–249；访问级别：internal；所属类型/上下文：ChargerMetalView.tearDown()。
功能与设计目的：父实现体为 ChargerMetalView.tearDown；语法位置为 onUnavailable 赋值；序号 1。
输入参数：无；无捕获。
返回值与错误：Void。
实现流程：空操作。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.tearDown()#method#func tearDown()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：解除原 unavailable 回调持有。
并发及生命周期：清理时同步替换。
边界条件：清理后不触发 SwiftUI 降级通知。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-reportunavailable-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>ChargerMetalView.reportUnavailable().closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.reportUnavailable().closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；源码闭包类型：() -> Void；起止行：261–261；访问级别：private；所属类型/上下文：ChargerMetalView.reportUnavailable()。
功能与设计目的：父实现体为 ChargerMetalView.reportUnavailable；语法位置为 DispatchQueue.main.async；序号 1；主队列调度时触发。
输入参数：无；弱捕获 self。
返回值与错误：Void。
实现流程：self 存在时调用 onUnavailable。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.reportUnavailable()#method#private func reportUnavailable()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 队列闭包；对应队列派发时触发。
状态与副作用：触发 UI 降级通知。
并发及生命周期：异步主队列；weak 防止排队期间延长视图寿命。
边界条件：self 释放后不执行。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-selectionkey-closure-let-unavailable-snapshot-ports-reduce-0-closure-sig1"></a>
### <code>ChargerMetalView.selectionKey.closure@let-unavailable-snapshot-ports-reduce-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.selectionKey.closure@let-unavailable-snapshot-ports-reduce-0#closure#closure(value, port)#callsite#let unavailable = snapshot.ports.reduce(0)
完整签名：closure(value, port)；源码闭包类型：(_ value: Int, _ port: PortSlot) -> Int；起止行：321–325；访问级别：private；所属类型/上下文：ChargerMetalView.selectionKey。
功能与设计目的：父实现体为 ChargerMetalView.selectionKey；语法位置为 snapshot.ports.reduce；序号 1。
输入参数：当前位掩码与端口；捕获 snapshot。
返回值与错误：累加缺数据位掩码。
实现流程：合并时乘客端口读取 owner；按连接、enabled、hasData 判 missing；缺失时设置 index 对应位。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.selectionKey#getter#private var selectionKey: Int { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：端口数组和合并 owner 按 DeviceSnapshot 当前值访问。
算法及性能：O(p)，常量额外空间。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-draw-in-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>ChargerMetalView.draw(in:).closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:).closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；源码闭包类型：() -> Void；起止行：345–348；访问级别：internal；所属类型/上下文：ChargerMetalView.draw(in:)。
功能与设计目的：父实现体为 ChargerMetalView.draw(in:)；语法位置为 DispatchQueue.main.async；序号 1；当前 drawable 为 nil 且 retry 标志尚未设置时触发。
输入参数：无；弱捕获 self。
返回值与错误：Void。
实现流程：检查 self 与 window；调用 requestFrame。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 队列闭包；对应队列派发时触发。
状态与副作用：排入一次主队列重绘请求。
并发及生命周期：异步主队列；弱捕获；执行时要求视图仍在窗口。
边界条件：drawableRetryRequested 防止同一缺失阶段重复排队。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-draw-in-closure-try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete-closure-sig1"></a>
### <code>ChargerMetalView.draw(in:).closure@try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:).closure@try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete#closure#closure()#callsite#try renderer.updateAndRender(deltaTime: 0, cameraOutput: output, onComplete:
完整签名：closure()；源码闭包类型：(_ result: RealityRenderer.RenderResult) -> Void；起止行：385–385；访问级别：internal；所属类型/上下文：ChargerMetalView.draw(in:)。
功能与设计目的：父实现体为 ChargerMetalView.draw(in:)；语法位置为 RealityRenderer.updateAndRender 的 onComplete 参数；序号 1。
输入参数：RealityRenderer 完成结果，闭包未读取；捕获 drawable。
返回值与错误：Void。
实现流程：调用 drawable.present()。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.draw(in:)#method#func draw(in view: MTKView)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：RealityKit 渲染闭包；渲染提交时触发。
状态与副作用：呈交当前 drawable。
并发及生命周期：渲染器完成时异步调用；drawable 必须仍可呈交。
边界条件：闭包不检查 result。
算法及性能：O(1)；GPU 完成时序未知。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-publishportprojection-closure-let-points-portcenters-map-closure-sig1"></a>
### <code>ChargerMetalView.publishPortProjection().closure@let-points-portcenters-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection().closure@let-points-portcenters-map#closure#closure(z)#callsite#let points = portCenters.map
完整签名：closure(z)；源码闭包类型：(_ z: Float) -> ChargerPortAnchor?；起止行：471–476；访问级别：private；所属类型/上下文：ChargerMetalView.publishPortProjection()。
功能与设计目的：父实现体为 ChargerMetalView.publishPortProjection；语法位置为 portCenters.map；序号 1。
输入参数：端口 z 坐标；捕获 frontFacing、bounds。
返回值与错误：可选归一化 ChargerPortAnchor。
实现流程：要求接口面朝前、中心点可投影且在 bounds 内、出口点可投影；返回中心和出口相对坐标。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection()#method#private func publishPortProjection()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：不改状态。
并发及生命周期：同步绘制回调内未逃逸。
边界条件：任一可见条件失败返回 nil。
算法及性能：每口 O(1)，总计四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-publishportprojection-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>ChargerMetalView.publishPortProjection().closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection().closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；源码闭包类型：() -> Void；起止行：490–490；访问级别：private；所属类型/上下文：ChargerMetalView.publishPortProjection()。
功能与设计目的：父实现体为 ChargerMetalView.publishPortProjection；语法位置为 DispatchQueue.main.async；序号 1；锚点数据发生变化时触发。
输入参数：无；捕获 points、deviceBounds，弱捕获 self。
返回值与错误：Void。
实现流程：self 存在时调用 onProject(points, deviceBounds)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.publishPortProjection()#method#private func publishPortProjection()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 队列闭包；对应队列派发时触发。
状态与副作用：上层更新端口锚点/设备边界 ViewState。
并发及生命周期：异步主队列；weak self 不延长原生 view 生命周期。
边界条件：仅在新值与缓存不同后排队。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-chargersceneview-chargermetalview-studiolight-closure-let-image-nsimage-size-nssize-width-512-height-256-flipped-false-closure-sig1"></a>
### <code>ChargerMetalView.studioLight().closure@let-image-nsimage-size-nssize-width-512-height-256-flipped-false</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight().closure@let-image-nsimage-size-nssize-width-512-height-256-flipped-false#closure#closure(rect)#callsite#let image = NSImage(size: NSSize(width: 512, height: 256), flipped: false)
完整签名：closure(rect)；源码闭包类型：(_ rect: NSRect) -> Bool；起止行：761–771；访问级别：private；所属类型/上下文：ChargerMetalView.studioLight()。
功能与设计目的：父实现体为 ChargerMetalView.studioLight；语法位置为 NSImage 绘制回调；序号 1；NSImage 请求图像绘制时触发。
输入参数：绘图矩形；未读取。
返回值与错误：渐变构造成功返回 true，否则 false。
实现流程：建立暗背景和两块柔光渐变；绘制至 rect。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.studioLight()#method#private func studioLight() throws -> CGImage</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit NSImage 绘图回调；执行图像绘制时触发。
状态与副作用：写当前图形上下文。
并发及生命周期：同步闭包；返回 CGImage 后由 EnvironmentResource 派生资源。
边界条件：任一 gradient 构造失败即 false。
算法及性能：固定 512×256 画布，O(1) 色块数。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

