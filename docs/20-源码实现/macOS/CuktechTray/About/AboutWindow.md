# AboutWindow.swift

源码：<code>src/macos/Sources/CuktechTray/About/AboutWindow.swift</code>；源码版本 <code>5ce95d67116dd8ab943c62da124c6caaa9387a89</code>；385 行。文件内 20 个普通实现体、20 个闭包表达式。需求 R-14、R-17；窗口入口属 R-01。
；CSV 实现体 39 条。

## 类型与属性

| 类型/属性 | 实际状态与数据流 |
|---|---|
| UpdateChecker.Release | version 是包名解析值；pageURL、assetURL、publishedAt、digest 可空；供关于界面和下载器共享。 |
| UpdateChecker.Outcome | found(Release) 或 failed(String)，网络错误转成展示消息。 |
| UpdateChecker.Request.pending | actor 内的在途 Task；并发查询复用，完成后清空。 |
| UpdateChecker.repo/projectURL/releasesAPI/request | 固定公开仓库 sxyq/CukControl；API 请求 20 项；静态 actor 管理同进程查询。 |
| AboutModel.State/state | idle、checking、upToDate、newer、failed；@Published 驱动界面和窗口拟合。 |
| AboutView.model/installingUpdate | model 观察控制器共享对象；installingUpdate 是视图局部状态。 |
| AboutView.version/showsStatus/isChecking/checkingTitle/statusRow | 只读派生值；版本来自 BuildInfo，状态来自 model。 |
| AboutController.shared/window/hosting/model/stateObserver | 单例保留一窗、一 host、一模型和 Combine 订阅；窗口关后仍复用。 |
| FirstMouseHostingView<Content> | 没有属性；覆盖 AppKit 首次点击策略。 |

## 普通实现体

<a id="sym-aboutwindow-updatechecker-request-latest-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.Request.latest()#method#func latest() async -> Outcome

完整签名：func latest() async -> Outcome。起止行：L32–L39；访问级别：internal。
功能与设计目的：合并同时到来的 release 查询。
输入参数：无。
返回值与错误：返回 task 的 Outcome；不抛错。
实现流程：复用 pending；否则建 task 调静态抓取，保存、await、清空 pending。
调用关系：直接调用者 UpdateChecker.latestMacRelease；被调闭包 ID src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.Request.latest#closure#task-fetch-release#() async -> Outcome#1，后者调用 UpdateChecker.fetchLatestMacRelease。
状态与副作用：只改 pending 并发起网络任务。
并发及生命周期：actor 隔离；一个在途 task 由 actor 强持有至完成。
边界条件：请求完成后 pending 归 nil；task 不抛错。
算法及性能：O(1) 协调；下载与解析成本由 fetchLatestMacRelease 承担。
需求及验证证据：R-14；无 Tray 直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-updatechecker-latestmacrelease-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.latestMacRelease()#method#static func latestMacRelease() async -> Outcome

完整签名：static func latestMacRelease() async -> Outcome。起止行：L44–L46；访问级别：internal。
功能与设计目的：公开 actor 合并后的发布查询。
输入参数：无。
返回值与错误：返回 Outcome；错误以 failed(String) 编码。
实现流程：await request.latest() 并返回结果。
调用关系：直接调用者 AboutModel.check、TrayController.performUpdateCheck；被调 UpdateChecker.Request.latest。
状态与副作用：转发请求，无额外状态。
并发及生命周期：异步等待 actor。
边界条件：调用者只收到 found/failed。
算法及性能：O(1) 转发。
需求及验证证据：R-14；无 Tray 直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-updatechecker-fetchlatestmacrelease-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.fetchLatestMacRelease()#method#private static func fetchLatestMacRelease() async -> Outcome

完整签名：private static func fetchLatestMacRelease() async -> Outcome。起止行：L48–L100；访问级别：private。
功能与设计目的：筛出仓库已发布的最新 macOS zip。
输入参数：无。
返回值与错误：不抛错；网络、HTTP、JSON、限流和无包状态成为 failed(String)。
实现流程：GET releases API，15 秒请求超时；检查 HTTP 响应；解析最多 20 个 release；略过 draft/prerelease；按文件名、https URL 主机/路径及 sha256 摘要格式过滤资产；解析版本并保留最大版本。
调用关系：直接调用者 Request.latest 的 task 闭包；被调 URLSession.shared.data、macVersion、isNewer。
状态与副作用：向 GitHub 公开 API 发 HTTPS 请求；不写本机文件。
并发及生命周期：由 Request actor 合并并发；URLSession task 至函数返回。
边界条件：403 可读取 x-ratelimit-reset；非 200、非 HTTP、解析失败和无效资产均有独立失败文字。
算法及性能：最多扫描 20 项 release 的所有资产；O(资产数×版本段数)，保存 JSON 列表和当前最佳项。
需求及验证证据：R-14；无 Tray 直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-updatechecker-macversion-inassetname-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.macVersion(inAssetName:)#method#static func macVersion(inAssetName name: String) -> String?

完整签名：static func macVersion(inAssetName name: String) -> String?。起止行：L102–L108；访问级别：internal。
功能与设计目的：从 zip 资产名提取三段 macOS 版本。
输入参数：name 为完整资产文件名。
返回值与错误：格式不符返回 nil；不抛错。
实现流程：匹配 CukControl- 与 -mac.zip；切取中间段；要求 3 段且每段为十进制数字。
调用关系：直接调用者 fetchLatestMacRelease；被调 String 操作与 allSatisfy 闭包。
状态与副作用：无。
并发及生命周期：同步纯函数。
边界条件：空段、非数字、段数不为 3 均返回 nil。
算法及性能：O(版本字符串长度)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-updatechecker-isnewer-than-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.isNewer(_:than:)#method#static func isNewer(_ remote: String, than local: String) -> Bool

完整签名：static func isNewer(_ remote: String, than local: String) -> Bool。起止行：L111–L119；访问级别：internal。
功能与设计目的：按点分整数段判断 remote 是否新于 local。
输入参数：remote、local 版本字符串。
返回值与错误：首个不同段决定布尔值；相同返回 false；不抛错。
实现流程：两侧调用 parts；缺失段按 0；逐项比较后返回。
调用关系：直接调用者 fetchLatestMacRelease、AboutModel.check、TrayController.afterUpdateCheck；被调 parts。
状态与副作用：无。
并发及生命周期：同步纯函数。
边界条件：本调用路径的版本由 macVersion 限定为三段数字；函数本身对任意文本将非数字段转为 0。
算法及性能：O(n) 时间，O(n) 分段数组。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-updatechecker-parts-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.parts(_:)#method#private static func parts(_ v: String) -> [Int]

完整签名：private static func parts(_ v: String) -> [Int]。起止行：L121–L123；访问级别：private。
功能与设计目的：解析版本比较所需的整数数组。
输入参数：v 为点分版本字符串。
返回值与错误：返回段数组；无法转换的段取 0。
实现流程：按点切分；提取每段前导数字；转 Int。
调用关系：直接调用者 UpdateChecker.isNewer；被调 String.split/map。
状态与副作用：无。
并发及生命周期：同步纯函数。
边界条件：没有前导数字时该段为 0。
算法及性能：O(n) 时间与分段空间。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-aboutmodel-reset-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutModel.reset()#method#func reset()

完整签名：func reset()。起止行：L140–L143；访问级别：internal。
功能与设计目的：每次显示窗口时清除旧结果，保留正在进行的请求。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：checking 时返回；否则 state 设 idle。
调用关系：直接调用者 AboutController.show；被调状态 setter。
状态与副作用：发布 @Published state。
并发及生命周期：同步；不取消 check task。
边界条件：checking 不重置。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-aboutmodel-check-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutModel.check()#method#func check()

完整签名：func check()。起止行：L146–L165；访问级别：internal。
功能与设计目的：仅在用户触发时查询发布。
输入参数：无。
返回值与错误：同步返回 Void；错误由 Outcome.failed 展示。
实现流程：checking 时返回；设 checking；Task await latestMacRelease；MainActor.run 比较 BuildInfo.version，写 newer/upToDate/failed。
调用关系：直接调用者 AboutView.statusRow 闭包；被调 UpdateChecker.latestMacRelease、UpdateChecker.isNewer。
状态与副作用：更新 model.state，产生网络访问。
并发及生命周期：Task 不存为属性，窗口关闭不取消查询；状态发布在主线程。
边界条件：重复点击在 checking 状态忽略。
算法及性能：主要成本为一次 API 请求与版本段比较。
需求及验证证据：R-14；无 Tray UI 测试；未验证：本轮未执行测试或构建验证。

<a id="sym-aboutwindow-aboutview-version-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.version#getter#private var version: String { get }

完整签名：private var version: String { get }。起止行：L174–L174；访问级别：private。
功能与设计目的：提供当前应用版本文案。
输入参数：无。
返回值与错误：BuildInfo.version；不抛错。
实现流程：直接读取静态常量。
调用关系：直接调用者 AboutView.body、statusRow；被调 BuildInfo.version。
状态与副作用：无。
并发及生命周期：同步。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：R-14；SmokeTests.testBuildInfo 仅覆盖 BuildInfo；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-showsstatus-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.showsStatus#getter#private var showsStatus: Bool { get }

完整签名：private var showsStatus: Bool { get }。起止行：L177–L180；访问级别：private。
功能与设计目的：idle 时收起状态行。
输入参数：无。
返回值与错误：model.state 是否 idle；不抛错。
实现流程：模式匹配，idle 返回 false，其余 true。
调用关系：直接调用者 AboutView.body；读取 AboutModel.state。
状态与副作用：只读。
并发及生命周期：随 SwiftUI 求值。
边界条件：覆盖 State 全部 case。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-body-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body#getter#var body: some View { get }

完整签名：var body: some View { get }。起止行：L182–L225；访问级别：internal。
功能与设计目的：展示产品信息、查询入口和按状态展开的内容。
输入参数：model 与局部 installingUpdate。
返回值与错误：SwiftUI View；无抛错。
实现流程：显示图标/名称/版本；非 idle 时加入 statusRow；显示仓库与查询按钮；宽 380 点并套用 WindowBackdrop。
调用关系：SwiftUI hosting 求值；直接调用者 AboutController.makeWindow 创建的 host；被调 label、pill、statusRow 与 WindowBackdrop。
状态与副作用：仓库按钮打开项目 URL，查询按钮调用 model.check；视图构建本身不联网。
并发及生命周期：UI 由 SwiftUI 主线程呈现；局部 state 随视图身份保留。
边界条件：状态行仅在非 idle 出现；安装中按钮禁用。
算法及性能：固定数量 View 构造，O(1)。
需求及验证证据：R-01/R-14/R-17；无 Tray UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-ischecking-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.isChecking#getter#private var isChecking: Bool { get }

完整签名：private var isChecking: Bool { get }。起止行：L227–L230；访问级别：private。
功能与设计目的：决定查询按钮标题与禁用状态。
输入参数：无。
返回值与错误：model.state 是否 checking；不抛错。
实现流程：模式匹配。
调用关系：直接调用者 checkingTitle、body；读取 AboutModel.state。
状态与副作用：只读。
并发及生命周期：随 View 求值。
边界条件：checking 以外均 false。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-checkingtitle-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.checkingTitle#getter#private var checkingTitle: String { get }

完整签名：private var checkingTitle: String { get }。起止行：L232–L234；访问级别：private。
功能与设计目的：给查询按钮提供状态文案。
输入参数：无。
返回值与错误：checking 时「检查中…」，其余「检查更新」。
实现流程：读取 isChecking 后选字符串。
调用关系：直接调用者 body；被调 isChecking。
状态与副作用：无。
并发及生命周期：同步视图派生值。
边界条件：同 isChecking。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-statusrow-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow#getter#private var statusRow: some View { get }

完整签名：private var statusRow: some View { get }。起止行：L237–L278；访问级别：private。
功能与设计目的：按查询状态展示进度、版本、失败文字及安装按钮。
输入参数：model.state、installingUpdate。
返回值与错误：SwiftUI View；安装错误以 NSAlert 显示。
实现流程：switch State；newer 分支显示版本和安装动作；可用 pageURL 时显示说明链接。
调用关系：直接调用者 AboutView.body；被调 label、pill、CukControlUpdater.downloadAndInstall、NSWorkspace.open。
状态与副作用：安装按钮改局部状态并启下载，失败时复位并呈现 NSError。
并发及生命周期：下载在 Task 中异步运行；视图离开不显式取消。
边界条件：idle/checking 共用进度分支；page URL 缺失时不绘制链接。
算法及性能：O(1) 状态分派；下载由 updater 完成。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-label-color-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.label(_:color:)#method#private func label(_ text: String, color: Color) -> some View

完整签名：private func label(_ text: String, color: Color) -> some View。起止行：L280–L286；访问级别：private。
功能与设计目的：统一状态文字样式。
输入参数：文本、颜色。
返回值与错误：最多两行的 Text View；不抛错。
实现流程：设置字体、前景色、行数及纵向固定尺寸。
调用关系：直接调用者 statusRow；被调 SwiftUI Text modifiers。
状态与副作用：无。
并发及生命周期：同步构造。
边界条件：长文字最多两行。
算法及性能：O(1) View 构造。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutview-pill-prominent-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.pill(_:prominent:_:)#method#private func pill(_ title: String, prominent: Bool, _ action: @escaping () -> Void) -> some View

完整签名：private func pill(_ title: String, prominent: Bool, _ action: @escaping () -> Void) -> some View。起止行：L288–L301；访问级别：private。
功能与设计目的：构造统一按钮样式。
输入参数：标题、强调样式、点击闭包。
返回值与错误：Button View；不抛错。
实现流程：Button(action:)；以字体、文字颜色、圆角底色形成标签。
调用关系：直接调用者 body、statusRow；被调 action 由 SwiftUI Button 触发。
状态与副作用：自身不写状态；动作副作用由 action 决定。
并发及生命周期：闭包随 Button 存留。
边界条件：prominent 决定标题样式与背景。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-firstmousehostingview-acceptsfirstmouse-for-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#FirstMouseHostingView.acceptsFirstMouse(for:)#method#override func acceptsFirstMouse(for event: NSEvent?) -> Bool

完整签名：override func acceptsFirstMouse(for event: NSEvent?) -> Bool。起止行：L309–L309；访问级别：internal。
功能与设计目的：允许菜单栏 App 的浮动窗口响应首次点击。
输入参数：可选 NSEvent，不读取。
返回值与错误：恒 true；不抛错。
实现流程：直接返回 true。
调用关系：AppKit 动态调用；AboutController.makeWindow 与 SettingsController.makeWindow 构造该类。
状态与副作用：无。
并发及生命周期：窗口命中测试期间同步回调。
边界条件：所有 event 相同处理。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutcontroller-show-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutController.show()#method#func show()

完整签名：func show()。起止行：L320–L333；访问级别：internal。
功能与设计目的：显示或复用 About 窗口。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：判断首次创建；makeWindow 或复用；model.reset；首次居中；置前、激活；fitWindow(false)。
调用关系：直接调用者 TrayController.showAbout、TrayController.wirePanel 的关于闭包、CukControlApp.body 的关于命令；被调 makeWindow、fitWindow。
状态与副作用：保留用户拖动位置；不主动发网络请求。
并发及生命周期：AppKit 主线程窗口动作；controller 为 static shared。
边界条件：checking 状态由 reset 保留。
算法及性能：一次窗口操作与 fitting layout。
需求及验证证据：R-01/R-14；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutcontroller-makewindow-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutController.makeWindow()#method#private func makeWindow() -> NSWindow

完整签名：private func makeWindow() -> NSWindow。起止行：L335–L367；访问级别：private。
功能与设计目的：创建可复用 About NSWindow。
输入参数：无。
返回值与错误：NSWindow；不抛错。
实现流程：创建 FirstMouseHostingView；先算 fittingSize；建透明标题栏浮动窗并设 delegate/host；订阅 model.$state，变化后排主队列拟合窗口。
调用关系：直接调用者 AboutController.show；被调 fitWindow 由订阅闭包触发；框架调用 NSWindowDelegate。
状态与副作用：写 window/hosting/stateObserver；Combine sink 持续到 controller 释放。
并发及生命周期：AppKit 主线程；闭包弱捕获 controller，另以 DispatchQueue.main.async 延后一轮。
边界条件：fitting 高度由当前 SwiftUI 内容决定。
算法及性能：两次布局测量；窗口布局随状态变化执行。
需求及验证证据：R-01/R-14；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-aboutwindow-aboutcontroller-fitwindow-animated-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutController.fitWindow(animated:)#method#private func fitWindow(animated: Bool)

完整签名：private func fitWindow(animated: Bool)。起止行：L373–L383；访问级别：private。
功能与设计目的：令窗口高度贴合内容且保持顶边位置。
输入参数：animated 控制 setFrame 动画。
返回值与错误：Void；无抛错。
实现流程：取得 win/host；布局；读 fitting 高度；过滤无效或微小差异；按左上锚点重设 380 宽窗口。
调用关系：直接调用者 show、makeWindow 的 sink 子闭包；被调 host.layoutSubtreeIfNeeded、win.setFrame。
状态与副作用：改变窗口 frame。
并发及生命周期：要求窗口与 host 同时存活；由主线程 show/队列闭包调用。
边界条件：高度 ≤1 或变化 ≤0.5 不处理。
算法及性能：一次布局测量和 frame 写入。
需求及验证证据：R-01/R-14；无 UI 测试；未验证：本轮未执行测试或构建。

## 闭包实现体

下列闭包访问级别继承父实现体；无单独持久化；闭包字段用父项明示的线程/需求/验证状态补足。所有行号仅定位。

<a id="sym-aboutwindow-updatechecker-request-latest-closure-let-task-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.Request.latest().closure@let-task-task#closure#closure()#callsite#let task = Task
完整签名：closure()。起止行：L34–L34；访问级别：词法闭包。
功能与设计目的：启动共享 release 请求。输入参数：无。返回值与错误：Outcome，任务不抛错。实现流程：调用 fetchLatestMacRelease。调用关系：由 Request.latest 建立，调用 fetchLatestMacRelease 的 Symbol_ID。状态与副作用：新建网络任务。并发及生命周期：actor 持有 Task 至完成。边界条件：失败由 Outcome.failed 表达。算法及性能：由 fetchLatestMacRelease 决定。需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。捕获值：无；触发条件：pending 为空；输入输出：无输入/Outcome；状态变化：写入 pending。

<a id="sym-aboutwindow-updatechecker-macversion-inassetname-closure-return-parts-count-3-parts-allsatisfy-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.macVersion(inAssetName:).closure@return-parts-count-3-parts-allsatisfy#closure#closure($0)#callsite#return parts.count == 3 && parts.allSatisfy
完整签名：closure($0)。起止行：L107–L107；访问级别：词法闭包。
功能与设计目的：接受全数字版本段。输入参数：当前版本段。返回值与错误：布尔值，无错误。实现流程：要求 Int 可解析且每字符为数字。调用关系：Swift 标准 allSatisfy 回调；闭包内无外部调用。状态与副作用：无。并发及生命周期：同步。边界条件：空段判 false。算法及性能：O(段字符数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：无；触发条件：遍历每段；输入输出：Substring→Bool；状态变化：无。

<a id="sym-aboutwindow-updatechecker-parts-closure-v-split-separator-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.parts(_:).closure@v-split-separator-map#closure#closure($0)#callsite#v.split(separator: ".").map
完整签名：closure($0)。起止行：L122–L122；访问级别：词法闭包。
功能与设计目的：解析单个版本段。输入参数：Substring。返回值与错误：Int，失败段取 0。实现流程：取前导数字并转整数。调用关系：Swift 标准 map；无其他调用。状态与副作用：无。并发及生命周期：同步。边界条件：无数字时 0。算法及性能：O(段字符数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：无；触发条件：每段；输入输出：Substring→Int；状态变化：无。

<a id="sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutModel.check().closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L149–L164；访问级别：词法闭包。
功能与设计目的：后台等待更新结果。输入参数：无。返回值与错误：Void；查询错误以 Outcome 返回。实现流程：await latestMacRelease，再进入 MainActor.run。调用关系：由 check 创建；调用 UpdateChecker.latestMacRelease 与同父 MainActor 闭包。状态与副作用：最终写 model.state。并发及生命周期：任务未保存、不随窗关闭取消。边界条件：重复 check 在开始处被忽略。算法及性能：网络主导。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：self；触发条件：用户按钮；输入输出：无/Void；状态变化：checking→结果。

<a id="sym-aboutwindow-aboutmodel-check-closure-task-closure-await-mainactor-run-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutModel.check().closure@task.closure@await-mainactor-run#closure#closure()#callsite#await MainActor.run
完整签名：closure()。起止行：L151–L163；访问级别：词法闭包。
功能与设计目的：在主 actor 发布查询结果。输入参数：无。返回值与错误：Void。实现流程：按 found/failed 分支比较版本并赋 state。调用关系：由 check 的 Task 调用；被调 UpdateChecker.isNewer。状态与副作用：写 @Published state。并发及生命周期：MainActor 隔离。边界条件：release 不新于本机时 upToDate。算法及性能：O(版本段数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：self、result；触发条件：查询完成；输入输出：无/Void；状态变化：发布结果。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)
完整签名：closure()。起止行：L183–L217；访问级别：词法闭包。
功能与设计目的：组装 About 视图。输入参数：无。返回值与错误：View。实现流程：组合标题、状态行和按钮区。调用关系：SwiftUI ViewBuilder 动态求值；调用 AboutView.statusRow/ pill。状态与副作用：构造视图，无网络动作。并发及生命周期：SwiftUI 主线程呈现；由 model 更新重算。边界条件：statusRow 条件显示。算法及性能：固定子项 O(1)。需求及验证证据：R-01/R-14/R-17；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：model、installingUpdate；触发条件：SwiftUI 求值；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-alignment-top-spacing-12#closure#closure()#callsite#HStack(alignment: .top, spacing: 12)
完整签名：closure()。起止行：L184–L200；访问级别：词法闭包。
功能与设计目的：排列应用图标和产品信息。输入参数：无。返回值与错误：View。实现流程：图标加名称/版本/副标题。调用关系：SwiftUI ViewBuilder；读取 BuildInfo 与 NSApp。状态与副作用：无。并发及生命周期：呈现时执行。边界条件：副标题直接来自 BuildInfo。算法及性能：O(1)。需求及验证证据：R-17；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：BuildInfo/NSApp；触发条件：body 求值；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-vstack-alignment-leading-spacing-3-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-alignment-top-spacing-12.closure@vstack-alignment-leading-spacing-3#closure#closure()#callsite#VStack(alignment: .leading, spacing: 3)
完整签名：closure()。起止行：L188–L198；访问级别：词法闭包。
功能与设计目的：显示产品名、版本、副标题。输入参数：无。返回值与错误：View。实现流程：创建 3 个 Text。调用关系：SwiftUI ViewBuilder；读取 BuildInfo。状态与副作用：无。并发及生命周期：呈现时执行。边界条件：版本静态值。算法及性能：O(1)。需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：BuildInfo；触发条件：body 求值；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()。起止行：L209–L216；访问级别：词法闭包。
功能与设计目的：排列仓库和更新按钮。输入参数：无。返回值与错误：View。实现流程：两个 pill 与 Spacer。调用关系：SwiftUI ViewBuilder；调用两个紧邻动作闭包。状态与副作用：由按钮动作决定。并发及生命周期：按钮闭包随视图持有。边界条件：无。算法及性能：O(1)。需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：model、URL；触发条件：body 求值；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-pill-github-prominent-false-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-8.closure@pill-github-prominent-false#closure#closure()#callsite#pill("GitHub 仓库", prominent: false) {
完整签名：closure()。起止行：L210–L212；访问级别：词法闭包。
功能与设计目的：打开公开仓库。输入参数：无。返回值与错误：Void；open 结果未检查。
实现流程：NSWorkspace.shared.open(UpdateChecker.projectURL)。
调用关系：Button action；被调 UpdateChecker.projectURL、NSWorkspace.open。
状态与副作用：切换外部工作区页面。
并发及生命周期：用户点击时同步调用。
边界条件：系统 open 失败无界面处理。
算法及性能：O(1) 系统调用。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。
捕获值：UpdateChecker.projectURL；触发条件：点击仓库按钮；输入输出：无/Void；状态变化：外部应用/浏览器请求。

<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-pill-checkingtitle-prominent-false-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-8.closure@pill-checkingtitle-prominent-false#closure#closure()#callsite#pill(checkingTitle, prominent: false)
完整签名：closure()。起止行：L213–L213；访问级别：词法闭包。
功能与设计目的：响应明确的更新查询操作。输入参数：无。返回值与错误：Void。
实现流程：调用 model.check()。
调用关系：Button action；被调 AboutModel.check。
状态与副作用：置 checking 并启动异步网络任务。
并发及生命周期：点击回调同步，后续 Task 异步。
边界条件：模型 checking 时忽略。
算法及性能：O(1) 分派。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。
捕获值：model；触发条件：点击检查更新按钮；输入输出：无/Void；状态变化：idle/结果→checking。

<a id="sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-6-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)
完整签名：closure()。起止行：L241–L246；访问级别：词法闭包。
功能与设计目的：绘制 checking 进度。输入参数：无。返回值与错误：View。
实现流程：ProgressView 与提示文本。调用关系：SwiftUI ViewBuilder；无直接调用。状态与副作用：无。并发及生命周期：随状态重算。边界条件：仅 checking 分支。算法及性能：O(1)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：无；触发条件：state 为 checking；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()。起止行：L254–L274；访问级别：词法闭包。
功能与设计目的：构造新版提示、安装和说明按钮。输入参数：无。返回值与错误：View。
实现流程：显示版本 label；插入下载按钮；若 pageURL 可用则插入说明按钮。
调用关系：SwiftUI ViewBuilder；调用 label、pill 及下方动作闭包。
状态与副作用：安装动作由子闭包执行。
并发及生命周期：release 随 AboutModel.State 持有。
边界条件：无 pageURL 时隐藏说明按钮。
算法及性能：O(1)。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。
捕获值：release、version、installingUpdate；触发条件：state newer；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-pill-installingupdate-prominent-true-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow.closure@hstack-spacing-8.closure@pill-installingupdate-prominent-true#closure#closure()#callsite#pill(installingUpdate ? "正在安装…" : "下载并安装", prominent: true) {
完整签名：closure()。起止行：L256–L268；访问级别：词法闭包。
功能与设计目的：开始安装已找到的 release。输入参数：无。返回值与错误：Void；错误由 task catch 显示。
实现流程：防重复；置 installingUpdate；创建 Task 调 updater；失败复位并呈 NSAlert。
调用关系：Button action；被调 CukControlUpdater.downloadAndInstall。
状态与副作用：局部状态更新并启动下载/安装。
并发及生命周期：action 同步启动 Task；Task 单独存续。
边界条件：安装中 guard 和 disabled 双重约束由源代码保留。
算法及性能：O(1) 分派，更新耗时由 updater 决定。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。
捕获值：release、installingUpdate；触发条件：用户点击且未安装；输入输出：无/Void；状态变化：false→true。

<a id="sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-pill-installingupdate-prominent-true-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow.closure@hstack-spacing-8.closure@pill-installingupdate-prominent-true.closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L259–L267；访问级别：词法闭包。
功能与设计目的：等待下载和交接。输入参数：无。返回值与错误：Void；内部 catch NSError。
实现流程：await updater；失败时局部状态复位，建 NSAlert 并 runModal。
调用关系：由安装 action 建立；调用 CukControlUpdater.downloadAndInstall。
状态与副作用：成功时当前 App 将退出；失败显示系统 alert。
并发及生命周期：Task 异步；源代码未持有 task handle。
边界条件：仅 catch 更新器错误。
算法及性能：网络/磁盘成本由 updater 决定。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。
捕获值：release、SwiftUI 状态存储；触发条件：安装 action；输入输出：无/Void；状态变化：错误时复位。

<a id="sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-pill-prominent-false-nswo-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.statusRow.closure@hstack-spacing-8.closure@pill-prominent-false-nswo#closure#closure()#callsite#pill("看说明", prominent: false) { NSWo
完整签名：closure()。起止行：L271–L271；访问级别：词法闭包。
功能与设计目的：打开 release 页面。输入参数：无。返回值与错误：Void；open 结果不检查。
实现流程：NSWorkspace.shared.open(page)。
调用关系：Button action；被调 NSWorkspace.open。
状态与副作用：请求外部打开 URL。
并发及生命周期：点击同步执行。
边界条件：仅 pageURL 非 nil 时创建。
算法及性能：O(1)。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。
捕获值：page；触发条件：点击「看说明」；输入输出：无/Void；状态变化：外部页面请求。

<a id="sym-aboutwindow-aboutview-pill-prominent-closure-button-action-action-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutView.pill(_:prominent:_:).closure@button-action-action#closure#closure()#callsite#Button(action: action)
完整签名：closure()。起止行：L289–L299；访问级别：词法闭包。
功能与设计目的：生成 pill 按钮文字及背景。输入参数：无。返回值与错误：View。
实现流程：Text、字体、颜色、padding、圆角背景。
调用关系：SwiftUI Button 构造；无额外函数调用。
状态与副作用：只读 title/prominent。
并发及生命周期：按钮渲染时求值。
边界条件：prominent 切换强调样式。
算法及性能：O(1)。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。
捕获值：title、prominent；触发条件：SwiftUI 求值；输入输出：无/View；状态变化：无。

<a id="sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutController.makeWindow().closure@sink#closure#closure()#callsite#.sink
完整签名：closure()。起止行：L361–L364；访问级别：词法闭包。
功能与设计目的：模型状态变化后调整窗口高度。输入参数：新 State。返回值与错误：Void。
实现流程：在主 RunLoop 接收事件，再派发主队列闭包。
调用关系：Combine Publisher 动态调用；被调 DispatchQueue.main.async 中的 fitWindow。
状态与副作用：仅请求窗口适配。
并发及生命周期：stateObserver 保留订阅；弱捕获 self。
边界条件：self 释放后无动作。
算法及性能：每次状态变更一次派发。
需求及验证证据：R-01/R-14；无 UI 测试；未验证：本轮未执行测试或构建。
捕获值：weak self；触发条件：model.state 发布；输入输出：State/Void；状态变化：窗口尺寸可能更新。

<a id="sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-dispatchqueue-main-async-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/About/AboutWindow.swift#AboutController.makeWindow().closure@sink.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()。起止行：L363–L363；访问级别：词法闭包。
功能与设计目的：等待 SwiftUI 完成新布局后再适配窗口。
输入参数：无。返回值与错误：Void。
实现流程：弱引用 controller 存在时调用 fitWindow(animated: true)。
调用关系：由 Combine sink 安排；被调 AboutController.fitWindow。
状态与副作用：可能更新 NSWindow frame。
并发及生命周期：主队列下一轮执行；weak self。
边界条件：controller 释放时空操作。
算法及性能：一次布局拟合。
需求及验证证据：R-01/R-14；未验证：本轮未执行测试或构建。
捕获值：weak self；触发条件：sink 收到 state；输入输出：无/Void；状态变化：窗口 frame 可能改变。

