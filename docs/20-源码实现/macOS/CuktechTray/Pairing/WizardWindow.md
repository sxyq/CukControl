# WizardWindow.swift 实现说明

源码：src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift；源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。

本页覆盖 69 个当前索引实现体。
## 文件职责与配对流程

WizardModel 管理 welcome/login/pick/done 四步、XiaomiClient 登录任务和 BleScanner 附近扫描。米家设备选择须有 24 位 token 与有效 MAC；手动入口同样通过 DeviceProfile 校验。WizardController 复用单个窗口；关闭或切换目标时取消任务并清理临时凭据。

## 实现体

<a id="sym-wizardwindow-wizardmodel-prepare-target-ondone-method-sig1"></a>
### <code>WizardModel.prepare(target:onDone:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.prepare(target:onDone:)#method#func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)
完整签名：<code>func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；起止行：36–46；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：重置向导 step、状态、错误和设备列表；保存目标/完成回调并预填目标 MAC。
输入参数：target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void
返回值与错误：Void)；throws 错误由调用者处理。
实现流程：源码 L36–L46 顺序：<code>func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void) {；self.target = target；self.onDone = onDone；…；manualMac = target?.mac ?? &quot;&quot;；manualToken = &quot;&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：self.target = target；self.onDone = onDone；step = .welcome
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定数量状态字段重置与赋值，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-beginlogin-method-sig1"></a>
### <code>WizardModel.beginLogin()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()
完整签名：<code>func beginLogin()</code>；起止行：50–99；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：请求、下载并显示二维码；轮询扫码登录、读取账号设备并进入选择步骤。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：防止重复忙碌；取消旧登录并设 login；建立 XiaomiClient；MainActor Task 请求票据/二维码、解码 NSImage、设置过期时间；await 扫码与设备列表；成功进入 pick 并启动扫描；catch 清二维码并显示错误。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin().closure@let-c-xiaomiclient-logger#closure#closure(line)#callsite#let c = XiaomiClient(logger:</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin().closure@logintask-task#closure#closure()#callsite#loginTask = Task</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.cancelLogin()#method#func cancelLogin()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：busy = true；error = nil；qrImage = nil
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard !busy else { return }；guard let image = NSImage(data: png) else {；guard !Task.isCancelled else { return }
算法及性能：本地协调为固定步骤；设备/文件/窗口操作耗时未实测。
需求及验证证据：需求编号 R-02；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-beginlogin-closure-let-c-xiaomiclient-logger-closure-sig1"></a>
### <code>WizardModel.beginLogin().closure@let-c-xiaomiclient-logger</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin().closure@let-c-xiaomiclient-logger#closure#closure(line)#callsite#let c = XiaomiClient(logger:
完整签名：<code>closure(line)</code>；起止行：60–60；访问级别：internal；所属类型/上下文：WizardModel.beginLogin()。
功能与设计目的：把 XiaomiClient 的诊断行交给本地 LogFile 写入。
输入参数：line: String，XiaomiClient 提供的诊断行。
返回值与错误：Void；不抛错。
实现流程：XiaomiClient 调用 logger(line)；闭包调用 log.write(line)，由 LogFile 异步追加。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：XiaomiClient 输出诊断信息时调用 logger。；位置见语法字段。
状态与副作用：请求将 line 追加到本地日志。
并发及生命周期：闭包同步调用 LogFile.write；磁盘追加由 LogFile 的串行队列异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：单次日志分派；文件写入未在本轮量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardModel.beginLogin()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>。
语法位置：let c = XiaomiClient(logger:；源码定位 L60–L60。
触发条件：XiaomiClient 输出诊断信息时调用 logger。
捕获值：捕获 LogFile 实例 log，并接收 line: String。
输入输出与状态变化：输入 line；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardmodel-beginlogin-closure-logintask-task-closure-sig1"></a>
### <code>WizardModel.beginLogin().closure@logintask-task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin().closure@logintask-task#closure#closure()#callsite#loginTask = Task
完整签名：<code>closure()</code>；起止行：63–98；访问级别：internal；所属类型/上下文：WizardModel.beginLogin()。
功能与设计目的：串起二维码申请、图像解码、扫码登录、设备列表读取及配对步骤更新。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：请求 QR ticket 并下载 PNG；检查取消、解码 NSImage、保存到期时间；等待扫码并取设备列表；成功切到 pick 并启动扫描。失败时忽略已取消任务，否则清二维码、写入错误与状态并清 busy。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：父方法完成状态初始化后创建并保存 Task。；位置见语法字段。
状态与副作用：更新登录/扫描状态、二维码、设备列表与提示；按流程写本地日志。
并发及生命周期：两个 Task 显式运行于 MainActor；await 可重入，句柄分别由 loginTask/scanTask 保存并可取消。
边界条件：guard let image = NSImage(data: png) else {；guard !Task.isCancelled else { return }
算法及性能：业务步骤固定；网络与 BLE 等待耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardModel.beginLogin()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>。
语法位置：loginTask = Task；源码定位 L63–L98。
触发条件：父方法完成状态初始化后创建并保存 Task。
捕获值：登录任务捕获 c、log 和 WizardModel self；扫描任务捕获 scanner 和 self。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardmodel-startscan-method-sig1"></a>
### <code>WizardModel.startScan()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()
完整签名：<code>func startScan()</code>；起止行：102–128；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：以 BleScanner 扫描附近广播，仅在 scanner 身份匹配时发布结果。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：避免重复扫描；清 nearby 并创建 scanner；MainActor Task 以 6 秒超时扫描；广播回调再次投递 MainActor 并核对 scanner 身份；完成/失败时发布列表或错误并清理 scanner/task/scanning。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.rescan()#method#func rescan()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task#closure#closure()#callsite#scanTask = Task</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：nearby = []；scanning = true；scanError = nil
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard !scanning else { return }；if self.scanner === scanner { self.nearby = list }；guard self.scanner === scanner else { return }
算法及性能：本地协调为固定步骤；设备/文件/窗口操作耗时未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-sig1"></a>
### <code>WizardModel.startScan().closure@scantask-task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task#closure#closure()#callsite#scanTask = Task
完整签名：<code>closure()</code>；起止行：109–127；访问级别：internal；所属类型/上下文：WizardModel.startScan()。
功能与设计目的：运行六秒附近设备扫描，发布扫描结果并收尾扫描状态。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 scanner.scan(timeout: 6)；onUpdate 列表经 MainActor Task 发布；完成或失败时核对 scanner 身份、更新列表/错误，再清 scanner、scanTask、scanning。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6#closure#closure(list)#callsite#let found = try await scanner.scan(timeout: 6)</code>；框架动态调用：父方法完成状态初始化后创建并保存 Task。；位置见语法字段。
状态与副作用：更新登录/扫描状态、二维码、设备列表与提示；按流程写本地日志。
并发及生命周期：两个 Task 显式运行于 MainActor；await 可重入，句柄分别由 loginTask/scanTask 保存并可取消。
边界条件：if self.scanner === scanner { self.nearby = list }；guard self.scanner === scanner else { return }；guard self.scanner === scanner else { return }
算法及性能：业务步骤固定；网络与 BLE 等待耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardModel.startScan()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()</code>。
语法位置：scanTask = Task；源码定位 L109–L127。
触发条件：父方法完成状态初始化后创建并保存 Task。
捕获值：登录任务捕获 c、log 和 WizardModel self；扫描任务捕获 scanner 和 self。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-sig1"></a>
### <code>WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6#closure#closure(list)#callsite#let found = try await scanner.scan(timeout: 6)
完整签名：<code>closure(list)</code>；起止行：111–115；访问级别：internal；所属类型/上下文：WizardModel.startScan().closure@scantask-task。
功能与设计目的：接收 BleScanner 的设备列表更新，并切换到主 actor 发布。
输入参数：list: [BleFoundDevice]，扫描期间设备快照。
返回值与错误：Void；不抛错。
实现流程：接收 [BleFoundDevice] 列表并创建 MainActor Task，不在扫描回调上下文直接更新 ObservableObject。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task#closure#closure()#callsite#scanTask = Task</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6.closure@task#closure#closure()#callsite#Task</code>；框架动态调用：BleScanner 发现设备或列表变化时调用 onUpdate。；位置见语法字段。
状态与副作用：调度异步 UI 更新；不直接写模型字段。
并发及生命周期：扫描回调创建 MainActor Task，不在 CoreBluetooth 扫描队列直接改模型。
边界条件：if self.scanner === scanner { self.nearby = list }
算法及性能：每次发现更新创建一个轻量 Task；广播频率未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardModel.startScan().closure@scantask-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task#closure#closure()#callsite#scanTask = Task</code>。
语法位置：let found = try await scanner.scan(timeout: 6)；源码定位 L111–L115。
触发条件：BleScanner 发现设备或列表变化时调用 onUpdate。
捕获值：list: [BleFoundDevice]、本次 scanner 和 WizardModel self。
输入输出与状态变化：输入 list；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-task-closure-sig1"></a>
### <code>WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6.closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6.closure@task#closure#closure()#callsite#Task
完整签名：<code>closure()</code>；起止行：112–114；访问级别：internal；所属类型/上下文：WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6。
功能与设计目的：确认回调所属 scanner 仍为当前实例后更新 nearby。
输入参数：无显式参数；读取外层回调的 [BleFoundDevice]。
返回值与错误：Task<Void, Never>；不抛错。
实现流程：在 MainActor 比较 self.scanner 与捕获的 scanner；相同才把 list 写入 nearby。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6#closure#closure(list)#callsite#let found = try await scanner.scan(timeout: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：扫描 onUpdate 回调为当前列表创建 Task。；位置见语法字段。
状态与副作用：scanner 仍为当前实例时替换 nearby。
并发及生命周期：Task 显式运行于 MainActor，并以对象身份丢弃旧扫描实例的迟到结果。
边界条件：if self.scanner === scanner { self.nearby = list }
算法及性能：一次身份比较和快照赋值；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan().closure@scantask-task.closure@let-found-try-await-scanner-scan-timeout-6#closure#closure(list)#callsite#let found = try await scanner.scan(timeout: 6)</code>。
语法位置：Task；源码定位 L112–L114。
触发条件：扫描 onUpdate 回调为当前列表创建 Task。
捕获值：捕获 list、scanner 与 WizardModel self。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardmodel-rescan-method-sig1"></a>
### <code>WizardModel.rescan()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.rescan()#method#func rescan()
完整签名：<code>func rescan()</code>；起止行：130–132；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：复用 startScan 启动附近 BLE 扫描。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L130–L132 顺序：<code>func rescan() {；startScan()</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定状态分支；扫描启动本身为 O(1)，BLE 工作在异步扫描任务中。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-pick-method-sig1"></a>
### <code>WizardModel.pick(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.pick(_:)#method#func pick(_ device: MiDevice)
完整签名：<code>func pick(_ device: MiDevice)</code>；起止行：134–145；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：校验账号设备 token 长度和规范化 MAC；通过后构造 DeviceProfile 并交给 finish。
输入参数：_ device: MiDevice
返回值与错误：Void；不抛错。
实现流程：源码 L134–L145 顺序：<code>func pick(_ device: MiDevice) {；guard let token = device.tokenHex, token.count == 24 else {；error = &quot;这台设备没拿到 12 字节 token（\(device.tokenSource.isEmpty ? &quot;云端无&quot; : device.tokenSource)），换一台试，或者退回手动填。&quot;；…；return；finish(DeviceProfile(mac: address, tokenHex: token, name: device.name))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.finish(_:)#method#private func finish(_ profile: DeviceProfile)</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -&gt; String?</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let token = device.tokenHex, token.count == 24 else {；error = &quot;这台设备没拿到 12 字节 token（\(device.tokenSource.isEmpty ? &quot;云端无&quot; : device.tokenSource)），换一台试，或者退回手动填。&quot;；guard let address = DeviceProfile.normalizedMac(device.mac) else {
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let token = device.tokenHex, token.count == 24 else {；guard let address = DeviceProfile.normalizedMac(device.mac) else {
算法及性能：常数次 token/MAC 校验与 profile 构造，O(1)。
需求及验证证据：需求编号 R-02；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-submitmanual-method-sig1"></a>
### <code>WizardModel.submitManual()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.submitManual()#method#func submitManual()
完整签名：<code>func submitManual()</code>；起止行：147–154；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：规范化手动 MAC、裁剪 token 并交给 finish。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L147–L154 顺序：<code>func submitManual() {；guard let mac = DeviceProfile.normalizedMac(manualMac) else {；error = &quot;MAC 要 6 段十六进制，例如 3C:CD:73:27:61:A0&quot;；…；let token = manualToken.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()；finish(DeviceProfile(mac: mac, tokenHex: token))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.finish(_:)#method#private func finish(_ profile: DeviceProfile)</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -&gt; String?</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let mac = DeviceProfile.normalizedMac(manualMac) else {；error = &quot;MAC 要 6 段十六进制，例如 3C:CD:73:27:61:A0&quot;；let token = manualToken.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let mac = DeviceProfile.normalizedMac(manualMac) else {
算法及性能：MAC/token 规范化和常数字段更新，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-close-method-sig1"></a>
### <code>WizardModel.close()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.close()#method#func close()
完整签名：<code>func close()</code>；起止行：156–164；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：取消扫码与扫描任务、清理敏感手动输入，并调用 onClose。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：先 cancelLogin、stopScan；清 client/devices/manualToken/onDone；最后调用 onClose。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.cancelLogin()#method#func cancelLogin()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.stopScan()#method#private func stopScan()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：client = nil；devices = []；manualToken = &quot;&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定取消/清理调用，O(1)；任务收尾成本取决于被取消的异步工作。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-cancellogin-method-sig1"></a>
### <code>WizardModel.cancelLogin()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.cancelLogin()#method#func cancelLogin()
完整签名：<code>func cancelLogin()</code>；起止行：166–175；访问级别：internal；所属类型/上下文：WizardModel。
功能与设计目的：取消 login Task 并清二维码、busy/error；登录页返回 welcome。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L166–L175 顺序：<code>func cancelLogin() {；loginTask?.cancel()；loginTask = nil；…；error = nil；if step == .login { step = .welcome }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.beginLogin()#method#func beginLogin()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.close()#method#func close()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.finish(_:)#method#private func finish(_ profile: DeviceProfile)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：loginTask?.cancel()；loginTask = nil；client = nil
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if step == .login { step = .welcome }
算法及性能：本地协调为固定步骤；设备/文件/窗口操作耗时未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-stopscan-method-sig1"></a>
### <code>WizardModel.stopScan()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.stopScan()#method#private func stopScan()
完整签名：<code>private func stopScan()</code>；起止行：177–183；访问级别：private；所属类型/上下文：WizardModel。
功能与设计目的：取消扫描任务并停止 scanner，清理扫描状态。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L177–L183 顺序：<code>private func stopScan() {；scanTask?.cancel()；scanTask = nil；…；scanner = nil；scanning = false</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.close()#method#func close()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.finish(_:)#method#private func finish(_ profile: DeviceProfile)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：scanTask?.cancel()；scanTask = nil；scanner = nil
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：本地协调为固定步骤；设备/文件/窗口操作耗时未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardmodel-finish-method-sig1"></a>
### <code>WizardModel.finish(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.finish(_:)#method#private func finish(_ profile: DeviceProfile)
完整签名：<code>private func finish(_ profile: DeviceProfile)</code>；起止行：185–210；访问级别：private；所属类型/上下文：WizardModel。
功能与设计目的：调用保存回调；成功时收尾任务并进入完成页，抛错时保留错误给界面。
输入参数：_ profile: DeviceProfile
返回值与错误：Void；不抛错。
实现流程：验证 12 字节 token 与重配设备 MAC；调用 onDone；错误只发布 error；成功后取消任务、清 client/devices/token/error，记录配置路径并设 done/status。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.pick(_:)#method#func pick(_ device: MiDevice)</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.submitManual()#method#func submitManual()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.cancelLogin()#method#func cancelLogin()</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.stopScan()#method#private func stopScan()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：error = &quot;设备密钥须为 24 位十六进制（12 字节）。&quot;；error = &quot;重新配对的目标是 \(target.mac)。要连接另一台充电器，请使用「添加设备」。&quot;；self.error = &quot;\(error)&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard profile.tokenBytes != nil else {；if let target, profile.mac != target.mac {
算法及性能：调用一个完成回调并更新固定数量状态字段，O(1)；回调写入耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-chargers-getter-sig1"></a>
### <code>WizardView.chargers</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.chargers#getter#private var chargers: [BleFoundDevice] { get }
完整签名：<code>private var chargers: [BleFoundDevice] { get }</code>；起止行：218–218；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：筛出附近广播中的酷态科充电器。
输入参数：无显式参数；读取实例状态。
返回值与错误：[BleFoundDevice]；不抛错。
实现流程：源码 L218–L218 顺序：<code>private var chargers: [BleFoundDevice] { model.nearby.filter(\.isCuktechCharger) }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：集合项或视图行遍历随项数线性增长；耗时与分配未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-body-getter-sig1"></a>
### <code>WizardView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body#getter#var body: some View { get }
完整签名：<code>var body: some View { get }</code>；起止行：220–283；访问级别：internal；所属类型/上下文：WizardView。
功能与设计目的：按 step 构建欢迎、扫码、设备选择或完成页，并呈现错误、手动输入 sheet 和关闭按钮。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：显示应用图标和目标说明；ScrollView 按 step 切子页并附 error；底栏处理手动模式与关闭/返回；sheet 中提交手动凭据，成功才关闭 sheet。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual#closure#closure()#callsite#.sheet(isPresented: $manual)</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；框架动态调用：SwiftUI 在窗口首次呈现及观察到关联状态变化时读取该 body。；位置见语法字段。
状态与副作用：源码可见写入/调用：if let error = model.error {；if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }；Button(&quot;取消&quot;) { manual = false }
并发及生命周期：同步 SwiftUI body 求值；model 的 @Published/ObservedObject 与 view state 改变后由 SwiftUI 重新求值，不在 body 内创建任务。
边界条件：switch model.step {；case .welcome: welcome；case .login: login
算法及性能：切换当前 step 并构造固定标题/底栏；滚动列表成本随当前设备行数增长，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)
完整签名：<code>closure()</code>；起止行：221–258；访问级别：internal；所属类型/上下文：WizardView.body。
功能与设计目的：组合向导标题栏、当前步骤内容和底部操作区。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L221–L258 顺序：<code>VStack(alignment: .leading, spacing: 20) {；HStack(spacing: 12) {；Image(nsImage: NSApp.applicationIconImage)；…；Text(&quot;扫码只向小米云取得这台设备的配对凭据；日常读数在 Mac 与充电器之间传输。&quot;)；.font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview#closure#closure()#callsite#ScrollView</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：switch model.step {；case .welcome: welcome；case .login: login
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body#getter#var body: some View { get }</code>。
语法位置：VStack(alignment: .leading, spacing: 20)；源码定位 L221–L258。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-spacing-12-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：<code>closure()</code>；起止行：222–231；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：呈现应用图标、添加或重配标题及目标设备说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L222–L231 顺序：<code>HStack(spacing: 12) {；Image(nsImage: NSApp.applicationIconImage)；.resizable().frame(width: 42, height: 42)；…；Text(model.target?.label ?? &quot;首次扫码配对，随后蓝牙直连。&quot;)；.font(Theme.medium).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：HStack(spacing: 12)；源码定位 L222–L231。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：<code>closure()</code>；起止行：226–230；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12。
功能与设计目的：根据 target 显示添加/重配标题及目标设备说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L226–L230 顺序：<code>VStack(alignment: .leading, spacing: 4) {；Text(model.target == nil ? &quot;添加充电器&quot; : &quot;重新配对&quot;).font(Theme.large.weight(.semibold))；Text(model.target?.label ?? &quot;首次扫码配对，随后蓝牙直连。&quot;)；.font(Theme.medium).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>。
语法位置：VStack(alignment: .leading, spacing: 4)；源码定位 L226–L230。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-scrollview-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview#closure#closure()#callsite#ScrollView
完整签名：<code>closure()</code>；起止行：232–245；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：建立可滚动的步骤内容区域，并在有 error 时显示提示。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L232–L245 顺序：<code>ScrollView {；VStack(alignment: .leading, spacing: 22) {；switch model.step {；…；.font(Theme.medium).foregroundStyle(.red).textSelection(.enabled)；}.frame(maxWidth: .infinity, alignment: .leading)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview.closure@vstack-alignment-leading-spacing-22#closure#closure()#callsite#VStack(alignment: .leading, spacing: 22)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：switch model.step {；case .welcome: welcome；case .login: login
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：ScrollView；源码定位 L232–L245。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-scrollview-closure-vstack-alignment-leading-spacing-22-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview.closure@vstack-alignment-leading-spacing-22</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview.closure@vstack-alignment-leading-spacing-22#closure#closure()#callsite#VStack(alignment: .leading, spacing: 22)
完整签名：<code>closure()</code>；起止行：233–244；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview。
功能与设计目的：按 model.step 选择 welcome、login、devices 或 done，再附加 error。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L233–L244 顺序：<code>VStack(alignment: .leading, spacing: 22) {；switch model.step {；case .welcome: welcome；…；.font(Theme.medium).foregroundStyle(.red).textSelection(.enabled)；}.frame(maxWidth: .infinity, alignment: .leading)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview#closure#closure()#callsite#ScrollView</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：switch model.step {；case .welcome: welcome；case .login: login
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@scrollview#closure#closure()#callsite#ScrollView</code>。
语法位置：VStack(alignment: .leading, spacing: 22)；源码定位 L233–L244。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack
完整签名：<code>closure()</code>；起止行：247–255；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：排列手动凭据入口，以及完成后返回监测或暂缓配对的操作。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L247–L255 顺序：<code>HStack {；Button(&quot;手动输入凭据&quot;) { model.cancelLogin(); manual.toggle() }.buttonStyle(.plain).foregroundStyle(.secondary)；Spacer()；…；Button(&quot;稍后配对&quot;) { model.close() }.buttonStyle(.glass)；}.font(Theme.medium)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model#closure#closure()#callsite#Button(&quot;稍后配对&quot;) { model.</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model#closure#closure()#callsite#Button(&quot;返回监测&quot;) { model.</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model-canc#closure#closure()#callsite#Button(&quot;手动输入凭据&quot;) { model.canc</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if model.step == .done {
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：HStack；源码定位 L247–L255。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-closure-button-model-canc-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model-canc</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model-canc#closure#closure()#callsite#Button("手动输入凭据") { model.canc
完整签名：<code>closure()</code>；起止行：248–248；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack。
功能与设计目的：取消当前扫码登录并切换手动凭据表单。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：先 model.cancelLogin()，再切换 manual 展示凭据表单。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button("手动输入凭据") { model.canc；源码定位 L248–L248。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model 与 manual 状态。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-closure-button-model-closure-sig1"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model#closure#closure()#callsite#Button("返回监测") { model.
完整签名：<code>closure()</code>；起止行：251–251；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack。
功能与设计目的：配对完成后收起向导并返回监测窗口。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 model.close()，执行登录/扫描取消并通知窗口收起。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button("返回监测") { model.；源码定位 L251–L251。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-hstack-closure-button-model-closure-sig2"></a>
### <code>WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack.closure@button-model#closure#closure()#callsite#Button("稍后配对") { model.
完整签名：<code>closure()</code>；起止行：253–253；访问级别：internal；所属类型/上下文：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack。
功能与设计目的：暂不配对时收起向导。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 model.close()，执行登录/扫描取消并通知窗口收起。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button("稍后配对") { model.；源码定位 L253–L253。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-sig1"></a>
### <code>WizardView.body.closure@sheet-ispresented-manual</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual#closure#closure()#callsite#.sheet(isPresented: $manual)
完整签名：<code>closure()</code>；起止行：265–282；访问级别：internal；所属类型/上下文：WizardView.body。
功能与设计目的：在 manual 为 true 时构建手动凭据 sheet。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L265–L282 顺序：<code>.sheet(isPresented: $manual) {；VStack(alignment: .leading, spacing: 18) {；Text(&quot;已有设备凭据&quot;).font(Theme.large.weight(.bold))；…；}.buttonStyle(.glassProminent)；}.textFieldStyle(.roundedBorder).padding(28).frame(width: 430)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }；if model.step == .done { manual = false }
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body#getter#var body: some View { get }</code>。
语法位置：.sheet(isPresented: $manual)；源码定位 L265–L282。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-vstack-alignment-leading-spacing-18-closure-sig1"></a>
### <code>WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)
完整签名：<code>closure()</code>；起止行：266–281；访问级别：internal；所属类型/上下文：WizardView.body.closure@sheet-ispresented-manual。
功能与设计目的：显示手动 MAC/token 输入、状态提示和底部操作。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L266–L281 顺序：<code>VStack(alignment: .leading, spacing: 18) {；Text(&quot;已有设备凭据&quot;).font(Theme.large.weight(.bold))；Text(&quot;可使用原项目配置中的 Mac 与 TokenHex。&quot;).font(Theme.medium).foregroundStyle(.secondary)；…；}.buttonStyle(.glassProminent)；}.textFieldStyle(.roundedBorder).padding(28).frame(width: 430)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual#closure#closure()#callsite#.sheet(isPresented: $manual)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }；if model.step == .done { manual = false }
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@sheet-ispresented-manual；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual#closure#closure()#callsite#.sheet(isPresented: $manual)</code>。
语法位置：VStack(alignment: .leading, spacing: 18)；源码定位 L266–L281。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig1"></a>
### <code>WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack
完整签名：<code>closure()</code>；起止行：273–280；访问级别：internal；所属类型/上下文：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18。
功能与设计目的：将手动凭据表单的取消与提交按钮横向排列。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L273–L280 顺序：<code>HStack {；Button(&quot;取消&quot;) { manual = false }；Spacer()；…；if model.step == .done { manual = false }；}.buttonStyle(.glassProminent)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button#closure#closure()#callsite#Button(&quot;保存并连接&quot;) {</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button-ma#closure#closure()#callsite#Button(&quot;取消&quot;) { ma</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if model.step == .done { manual = false }
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>。
语法位置：HStack；源码定位 L273–L280。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-button-ma-closure-sig1"></a>
### <code>WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button-ma</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button-ma#closure#closure()#callsite#Button("取消") { ma
完整签名：<code>closure()</code>；起止行：274–274；访问级别：internal；所属类型/上下文：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack。
功能与设计目的：关闭手动凭据 sheet，不提交输入。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：将 manual 设为 false；不调用凭据提交。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button("取消") { ma；源码定位 L274–L274。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model 与 manual 状态。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-button-closure-sig1"></a>
### <code>WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@button#closure#closure()#callsite#Button("保存并连接") {
完整签名：<code>closure()</code>；起止行：276–279；访问级别：internal；所属类型/上下文：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack。
功能与设计目的：提交手动凭据；仅在模型进入 done 后关闭 sheet。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 model.submitManual()；仅在 step == .done 时关闭 sheet。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：if model.step == .done { manual = false }
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.body.closure@sheet-ispresented-manual.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button("保存并连接") {；源码定位 L276–L279。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model 与 manual 状态。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-welcome-getter-sig1"></a>
### <code>WizardView.welcome</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome#getter#private var welcome: some View { get }
完整签名：<code>private var welcome: some View { get }</code>；起止行：285–299；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：组合附近设备区、三步配对说明和二维码登录按钮。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L285–L299 顺序：<code>private var welcome: some View {；VStack(alignment: .leading, spacing: 20) {；nearby；…；.buttonStyle(.glassProminent).controlSize(.large).disabled(model.busy)；.accessibilityLabel(&quot;使用米家扫码配对&quot;)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:)#method#private func step(_ number: String, _ title: String, detail: String) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定三步说明加附近设备视图；设备行数随 BLE 发现数增长，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-sig1"></a>
### <code>WizardView.welcome.closure@vstack-alignment-leading-spacing-20</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)
完整签名：<code>closure()</code>；起止行：286–298；访问级别：private；所属类型/上下文：WizardView.welcome。
功能与设计目的：构建欢迎页，包含附近设备、三步说明和扫码入口。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L286–L298 顺序：<code>VStack(alignment: .leading, spacing: 20) {；nearby；VStack(alignment: .leading, spacing: 16) {；…；.buttonStyle(.glassProminent).controlSize(.large).disabled(model.busy)；.accessibilityLabel(&quot;使用米家扫码配对&quot;)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome#getter#private var welcome: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@button-model-beginlogin-label#closure#closure()#callsite#Button { model.beginLogin() } label:</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.welcome；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome#getter#private var welcome: some View { get }</code>。
语法位置：VStack(alignment: .leading, spacing: 20)；源码定位 L286–L298。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-vstack-alignment-leading-spacing-16-closure-sig1"></a>
### <code>WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@vstack-alignment-leading-spacing-16</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)
完整签名：<code>closure()</code>；起止行：288–292；访问级别：private；所属类型/上下文：WizardView.welcome.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：按顺序呈现绑定米家、取得凭据、开始监测三步说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L288–L292 顺序：<code>VStack(alignment: .leading, spacing: 16) {；step(&quot;1&quot;, &quot;充电器已绑定米家&quot;, detail: &quot;使用绑定这台充电器的米家账号扫码。&quot;)；step(&quot;2&quot;, &quot;取得配对凭据&quot;, detail: &quot;在手机上确认登录，再选择你的充电器。&quot;)；step(&quot;3&quot;, &quot;开始本地监测&quot;, detail: &quot;完成认证后读取四路功率、电压与电流。&quot;)；}.padding(.vertical, 4)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.welcome.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：VStack(alignment: .leading, spacing: 16)；源码定位 L288–L292。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-button-closure-sig1"></a>
### <code>WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@button#closure#closure()#callsite#Button
完整签名：<code>closure()</code>；起止行：293–293；访问级别：internal；所属类型/上下文：WizardView。
功能与设计目的：用户激活扫码按钮时调用 model.beginLogin()。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：用户激活 action 后调用 model.beginLogin()，由模型创建登录 Task。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.welcome.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：Button；源码定位 L293–L293。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-button-model-beginlogin-label-closure-sig1"></a>
### <code>WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@button-model-beginlogin-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20.closure@button-model-beginlogin-label#closure#closure()#callsite#Button { model.beginLogin() } label:
完整签名：<code>closure()</code>；起止行：293–295；访问级别：private；所属类型/上下文：WizardView.welcome.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：显示扫码配对文字和二维码图标，并填满按钮宽度。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：用户激活 action 后调用 model.beginLogin()，由模型创建登录 Task。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建扫码按钮 label 时调用。；位置见语法字段。
状态与副作用：只构造 Label，不启动登录。
并发及生命周期：同步 ViewBuilder；不发起异步工作或修改模型状态。
边界条件：源码范围无独立条件分支。
算法及性能：固定小型视图构造；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.welcome.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：Button { model.beginLogin() } label:；源码定位 L293–L295。
触发条件：SwiftUI 构建扫码按钮 label 时调用。
捕获值：固定文字和 SF Symbol；无业务状态捕获。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-getter-sig1"></a>
### <code>WizardView.nearby</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby#getter#private var nearby: some View { get }
完整签名：<code>private var nearby: some View { get }</code>；起止行：301–328；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：显示扫描/错误/空状态或附近设备广播，并提供重扫。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L301–L328 顺序：<code>private var nearby: some View {；VStack(alignment: .leading, spacing: 13) {；HStack {；…；.font(Theme.small).foregroundStyle(.secondary)；}.padding(18).background(Theme.card, in: RoundedRectangle(cornerRadius: 16))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if model.scanning { ProgressView().controlSize(.small) }；if chargers.isEmpty {
算法及性能：集合项或视图行遍历随项数线性增长；耗时与分配未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)
完整签名：<code>closure()</code>；起止行：302–327；访问级别：private；所属类型/上下文：WizardView.nearby。
功能与设计目的：呈现附近设备扫描状态、错误、空列表或已发现设备。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L302–L327 顺序：<code>VStack(alignment: .leading, spacing: 13) {；HStack {；Text(&quot;附近设备&quot;).font(Theme.medium.weight(.semibold))；…；.font(Theme.small).foregroundStyle(.secondary)；}.padding(18).background(Theme.card, in: RoundedRectangle(cornerRadius: 16))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby#getter#private var nearby: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers#closure#closure(device)#callsite#ForEach(chargers)</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if model.scanning { ProgressView().controlSize(.small) }；if chargers.isEmpty {
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby#getter#private var nearby: some View { get }</code>。
语法位置：VStack(alignment: .leading, spacing: 13)；源码定位 L302–L327。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-hstack-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack
完整签名：<code>closure()</code>；起止行：303–309；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13。
功能与设计目的：显示附近设备标题、扫描 spinner 与重新扫描按钮。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L303–L309 顺序：<code>HStack {；Text(&quot;附近设备&quot;).font(Theme.medium.weight(.semibold))；Spacer()；…；Button { model.rescan() } label: { Image(systemName: &quot;arrow.clockwise&quot;) }；.buttonStyle(.borderless).help(&quot;重新扫描蓝牙&quot;).disabled(model.scanning)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button#closure#closure()#callsite#Button</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button-model-rescan-label#closure#closure()#callsite#Button { model.rescan() } label:</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if model.scanning { ProgressView().controlSize(.small) }
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)</code>。
语法位置：HStack；源码定位 L303–L309。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-hstack-closure-button-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button#closure#closure()#callsite#Button
完整签名：<code>closure()</code>；起止行：307–307；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack。
功能与设计目的：用户激活重新扫描按钮时调用 model.rescan()。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：用户激活 action 后调用 model.rescan()，由模型启动六秒扫描。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button；源码定位 L307–L307。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-hstack-closure-button-model-rescan-label-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button-model-rescan-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack.closure@button-model-rescan-label#closure#closure()#callsite#Button { model.rescan() } label:
完整签名：<code>closure()</code>；起止行：307–307；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack。
功能与设计目的：为重新扫描按钮生成 arrow.clockwise 图标。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L307–L307 顺序：<code>Button { model.rescan() } label: { Image(systemName: &quot;arrow.clockwise&quot;) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：Button { model.rescan() } label:；源码定位 L307–L307。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-foreach-chargers-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers#closure#closure(device)#callsite#ForEach(chargers)
完整签名：<code>closure(device)</code>；起止行：314–325；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13。
功能与设计目的：逐项呈现酷态科附近 BLE 设备；该行仅展示信息。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L314–L325 顺序：<code>ForEach(chargers) { device in；HStack(spacing: 12) {；Image(systemName: &quot;powerplug.portrait.fill&quot;).font(Theme.large).foregroundStyle(.teal)；…；Label(&quot;\(device.rssi) dBm&quot;, systemImage: &quot;antenna.radiowaves.left.and.right&quot;)；.font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13#closure#closure()#callsite#VStack(alignment: .leading, spacing: 13)</code>。
语法位置：ForEach(chargers)；源码定位 L314–L325。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 device；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-foreach-chargers-closure-hstack-spacing-12-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：<code>closure()</code>；起止行：315–324；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers。
功能与设计目的：排列插头图标、广播设备名称、MAC 地址及信号信息。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L315–L324 顺序：<code>HStack(spacing: 12) {；Image(systemName: &quot;powerplug.portrait.fill&quot;).font(Theme.large).foregroundStyle(.teal)；VStack(alignment: .leading, spacing: 5) {；…；Label(&quot;\(device.rssi) dBm&quot;, systemImage: &quot;antenna.radiowaves.left.and.right&quot;)；.font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers#closure#closure(device)#callsite#ForEach(chargers)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers#closure#closure(device)#callsite#ForEach(chargers)</code>。
语法位置：HStack(spacing: 12)；源码定位 L315–L324。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-foreach-chargers-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### <code>WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)
完整签名：<code>closure()</code>；起止行：317–320；访问级别：private；所属类型/上下文：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12。
功能与设计目的：显示广播名称，空名称回退到 CUKTECH 10 Ultra，并展示 MAC。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L317–L320 顺序：<code>VStack(alignment: .leading, spacing: 5) {；Text(device.name.isEmpty ? &quot;CUKTECH 10 Ultra&quot; : device.name).font(Theme.medium.weight(.medium))；Text(device.macString).font(Theme.small.monospacedDigit()).foregroundStyle(.secondary).textSelection(.enabled)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@foreach-chargers.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>。
语法位置：VStack(alignment: .leading, spacing: 5)；源码定位 L317–L320。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-login-getter-sig1"></a>
### <code>WizardView.login</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login#getter#private var login: some View { get }
完整签名：<code>private var login: some View { get }</code>；起止行：330–358；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：按二维码是否过期显示二维码、等待/错误状态及重新生成按钮。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L330–L358 顺序：<code>private var login: some View {；TimelineView(.periodic(from: .now, by: 1)) { context in；let expired = model.qrExpiresAt.map { $0 &lt;= context.date } ?? false；…；.buttonStyle(.glassProminent).disabled(model.busy)；}.frame(maxWidth: .infinity).padding(.vertical, 14)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let expired = model.qrExpiresAt.map { $0 &lt;= context.date } ?? false；if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
算法及性能：集合项或视图行遍历随项数线性增长；耗时与分配未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-sig1"></a>
### <code>WizardView.login.closure@timelineview-periodic-from-now-by-1</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))
完整签名：<code>closure(context)</code>；起止行：331–357；访问级别：private；所属类型/上下文：WizardView.login。
功能与设计目的：每秒更新二维码有效期，并切换有效码与过期提示。
输入参数：context
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L331–L357 顺序：<code>TimelineView(.periodic(from: .now, by: 1)) { context in；let expired = model.qrExpiresAt.map { $0 &lt;= context.date } ?? false；VStack(spacing: 14) {；…；.buttonStyle(.glassProminent).disabled(model.busy)；}.frame(maxWidth: .infinity).padding(.vertical, 14)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login#getter#private var login: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@let-expired-model-qrexpiresat-map#closure#closure($0)#callsite#let expired = model.qrExpiresAt.map</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)</code>；框架动态调用：TimelineView 每秒提供一次周期 context 并重建内容。；位置见语法字段。
状态与副作用：读取二维码和登录状态并构建视图，不写模型。
并发及生命周期：同步 SwiftUI ViewBuilder；不创建任务。
边界条件：if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
算法及性能：每秒重算二维码区域；帧呈现和 CPU 未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.login；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login#getter#private var login: some View { get }</code>。
语法位置：TimelineView(.periodic(from: .now, by: 1))；源码定位 L331–L357。
触发条件：TimelineView 每秒提供一次周期 context 并重建内容。
捕获值：读取 model、context 及该闭包内的 expired/image 状态。
输入输出与状态变化：输入 context；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-let-expired-model-qrexpiresat-map-closure-sig1"></a>
### <code>WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@let-expired-model-qrexpiresat-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@let-expired-model-qrexpiresat-map#closure#closure($0)#callsite#let expired = model.qrExpiresAt.map
完整签名：<code>closure($0)</code>；起止行：332–332；访问级别：private；所属类型/上下文：WizardView.login.closure@timelineview-periodic-from-now-by-1。
功能与设计目的：比较 qrExpiresAt 与当前 Timeline 日期，计算 expired。
输入参数：$0: Date，qrExpiresAt 中的到期时间。
返回值与错误：Bool；到期时间不晚于 context.date 时为 true。
实现流程：源码 L332–L332 顺序：<code>let expired = model.qrExpiresAt.map { $0 &lt;= context.date } ?? false</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：TimelineView 周期闭包重算状态时，qrExpiresAt 非 nil 才调用 map。；位置见语法字段。
状态与副作用：返回 expired 布尔值，无外部状态变化。
并发及生命周期：同步日期比较，不创建任务或改变状态。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 日期比较；父 TimelineView 周期为 1 秒。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.login.closure@timelineview-periodic-from-now-by-1；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))</code>。
语法位置：let expired = model.qrExpiresAt.map；源码定位 L332–L332。
触发条件：TimelineView 周期闭包重算状态时，qrExpiresAt 非 nil 才调用 map。
捕获值：读取 context.date。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-sig1"></a>
### <code>WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)
完整签名：<code>closure()</code>；起止行：333–356；访问级别：private；所属类型/上下文：WizardView.login.closure@timelineview-periodic-from-now-by-1。
功能与设计目的：有效时显示二维码；否则显示过期占位和重新生成入口。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L333–L356 顺序：<code>VStack(spacing: 14) {；if let image = model.qrImage, !expired {；Image(nsImage: image).resizable().interpolation(.none)；…；Button(&quot;重新生成二维码&quot;) { model.beginLogin() }；.buttonStyle(.glassProminent).disabled(model.busy)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@button-model-beginl#closure#closure()#callsite#Button(&quot;重新生成二维码&quot;) { model.beginL</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@vstack-spacing-12#closure#closure()#callsite#VStack(spacing: 12)</code>；框架动态调用：TimelineView 每秒提供一次周期 context 并重建内容。；位置见语法字段。
状态与副作用：读取二维码和登录状态并构建视图，不写模型。
并发及生命周期：同步 SwiftUI ViewBuilder；不创建任务。
边界条件：if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
算法及性能：每秒重算二维码区域；帧呈现和 CPU 未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.login.closure@timelineview-periodic-from-now-by-1；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1#closure#closure(context)#callsite#TimelineView(.periodic(from: .now, by: 1))</code>。
语法位置：VStack(spacing: 14)；源码定位 L333–L356。
触发条件：TimelineView 每秒提供一次周期 context 并重建内容。
捕获值：读取 model、context 及该闭包内的 expired/image 状态。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-vstack-spacing-12-closure-sig1"></a>
### <code>WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@vstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@vstack-spacing-12#closure#closure()#callsite#VStack(spacing: 12)
完整签名：<code>closure()</code>；起止行：340–343；访问级别：private；所属类型/上下文：WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14。
功能与设计目的：二维码缺失或过期时显示图标、过期标题和重试提示。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L340–L343 顺序：<code>VStack(spacing: 12) {；Image(systemName: &quot;qrcode&quot;).resizable().scaledToFit().frame(width: 44, height: 44)；Text(expired ? &quot;二维码已过期&quot; : &quot;请重新生成二维码&quot;).font(Theme.medium)；}.foregroundStyle(.secondary).frame(width: 208, height: 208)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：TimelineView 每秒提供一次周期 context 并重建内容。；位置见语法字段。
状态与副作用：读取二维码和登录状态并构建视图，不写模型。
并发及生命周期：同步 SwiftUI ViewBuilder；不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：每秒重算二维码区域；帧呈现和 CPU 未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)</code>。
语法位置：VStack(spacing: 12)；源码定位 L340–L343。
触发条件：TimelineView 每秒提供一次周期 context 并重建内容。
捕获值：读取 model、context 及该闭包内的 expired/image 状态。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-button-model-beginl-closure-sig1"></a>
### <code>WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@button-model-beginl</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14.closure@button-model-beginl#closure#closure()#callsite#Button("重新生成二维码") { model.beginL
完整签名：<code>closure()</code>；起止行：354–354；访问级别：private；所属类型/上下文：WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14。
功能与设计目的：用户重试时重新申请米家二维码。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 model.beginLogin() 重新申请二维码。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.login.closure@timelineview-periodic-from-now-by-1.closure@vstack-spacing-14#closure#closure()#callsite#VStack(spacing: 14)</code>。
语法位置：Button("重新生成二维码") { model.beginL；源码定位 L354–L354。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-getter-sig1"></a>
### <code>WizardView.devices</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices#getter#private var devices: some View { get }
完整签名：<code>private var devices: some View { get }</code>；起止行：360–383；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：展示米家账号酷态科设备；无 token 时禁用选择，保留附近扫描列表。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L360–L383 顺序：<code>private var devices: some View {；VStack(alignment: .leading, spacing: 14) {；Text(&quot;选择你的充电器&quot;).font(Theme.medium.weight(.semibold))；…；Button(&quot;更换账号扫码&quot;) { model.beginLogin() }.buttonStyle(.glass)；nearby</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if model.devices.filter(\.isCuktech).isEmpty {
算法及性能：集合项或视图行遍历随项数线性增长；耗时与分配未实测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)
完整签名：<code>closure()</code>；起止行：361–382；访问级别：private；所属类型/上下文：WizardView.devices。
功能与设计目的：列出账号返回的酷态科设备，并显示无匹配设备时的换账号入口。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L361–L382 顺序：<code>VStack(alignment: .leading, spacing: 14) {；Text(&quot;选择你的充电器&quot;).font(Theme.medium.weight(.semibold))；ForEach(model.devices.filter(\.isCuktech), id: \.did) { device in；…；Button(&quot;更换账号扫码&quot;) { model.beginLogin() }.buttonStyle(.glass)；nearby</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices#getter#private var devices: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@button-model-begi#closure#closure()#callsite#Button(&quot;更换账号扫码&quot;) { model.begi</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did#closure#closure(device)#callsite#ForEach(model.devices.filter(\.isCuktech), id: \.did)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：if model.devices.filter(\.isCuktech).isEmpty {
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices#getter#private var devices: some View { get }</code>。
语法位置：VStack(alignment: .leading, spacing: 14)；源码定位 L361–L382。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did#closure#closure(device)#callsite#ForEach(model.devices.filter(\.isCuktech), id: \.did)
完整签名：<code>closure(device)</code>；起止行：363–376；访问级别：private；所属类型/上下文：WizardView.devices.closure@vstack-alignment-leading-spacing-14。
功能与设计目的：筛选 model.devices 中的酷态科设备，并以 did 作为稳定行标识。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L363–L376 顺序：<code>ForEach(model.devices.filter(\.isCuktech), id: \.did) { device in；Button { model.pick(device) } label: {；HStack(spacing: 12) {；…；}.buttonStyle(.plain).background(Theme.card, in: RoundedRectangle(cornerRadius: 14))；.disabled(!device.hasToken)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label#closure#closure()#callsite#Button { model.pick(device) } label:</code>；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>。
语法位置：ForEach(model.devices.filter(\.isCuktech), id: \.did)；源码定位 L363–L376。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 device；返回 Bool；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button#closure#closure()#callsite#Button
完整签名：<code>closure()</code>；起止行：364–364；访问级别：internal；所属类型/上下文：WizardView。
功能与设计目的：用户选中账号设备时调用 model.pick(device) 校验并保存配对信息。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：调用 model.pick(device)，校验账号设备 token 与规范化 MAC 后进入保存流程。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did#closure#closure(device)#callsite#ForEach(model.devices.filter(\.isCuktech), id: \.did)</code>。
语法位置：Button#occurrence#2；源码定位 L364–L364。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-model-pick-device-label-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label#closure#closure()#callsite#Button { model.pick(device) } label:
完整签名：<code>closure()</code>；起止行：364–374；访问级别：private；所属类型/上下文：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did。
功能与设计目的：构建设备按钮内容，显示设备名称、MAC/型号及图标。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：调用 model.pick(device)，校验账号设备 token 与规范化 MAC 后进入保存流程。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did#closure#closure(device)#callsite#ForEach(model.devices.filter(\.isCuktech), id: \.did)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did#closure#closure(device)#callsite#ForEach(model.devices.filter(\.isCuktech), id: \.did)</code>。
语法位置：Button { model.pick(device) } label:；源码定位 L364–L374。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-model-pick-device-label-closure-hstack-spacing-12-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：<code>closure()</code>；起止行：365–373；访问级别：private；所属类型/上下文：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label。
功能与设计目的：排列设备图标与设备身份文字。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L365–L373 顺序：<code>HStack(spacing: 12) {；Image(systemName: &quot;powerplug.portrait&quot;).font(Theme.large).foregroundStyle(.teal)；VStack(alignment: .leading, spacing: 5) {；…；Image(systemName: &quot;chevron.right&quot;).foregroundStyle(.secondary)；}.padding(18).contentShape(Rectangle())</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label#closure#closure()#callsite#Button { model.pick(device) } label:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label#closure#closure()#callsite#Button { model.pick(device) } label:</code>。
语法位置：HStack(spacing: 12)；源码定位 L365–L373。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-model-pick-device-label-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)
完整签名：<code>closure()</code>；起止行：367–370；访问级别：private；所属类型/上下文：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12。
功能与设计目的：显示设备名称及 MAC；MAC 为空时以型号替代。
输入参数：device：当前行元素，附近列表类型为 BleFoundDevice，账号列表类型为 MiDevice。
返回值与错误：返回该设备的一行 SwiftUI View。
实现流程：源码 L367–L370 顺序：<code>VStack(alignment: .leading, spacing: 5) {；Text(device.name).font(Theme.medium.weight(.semibold))；Text(device.mac.isEmpty ? device.model : device.mac).font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 按 ForEach 当前元素生成或更新对应行。；位置见语法字段。
状态与副作用：读取设备字段并构造行视图。
并发及生命周期：同步 SwiftUI 行视图构造，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：行构造随匹配设备数线性增长；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did.closure@button-model-pick-device-label.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>。
语法位置：VStack(alignment: .leading, spacing: 5)；源码定位 L367–L370。
触发条件：SwiftUI 按 ForEach 当前元素生成或更新对应行。
捕获值：当前行元素 device；设备选择由独立 Button action 触发。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-button-model-begi-closure-sig1"></a>
### <code>WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@button-model-begi</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@button-model-begi#closure#closure()#callsite#Button("更换账号扫码") { model.begi
完整签名：<code>closure()</code>；起止行：379–379；访问级别：private；所属类型/上下文：WizardView.devices.closure@vstack-alignment-leading-spacing-14。
功能与设计目的：用户选择更换账号时重新启动扫码登录。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：调用 model.beginLogin() 重新启动扫码登录。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在用户激活对应按钮时调用 action。；位置见语法字段。
状态与副作用：调用按钮对应的 WizardModel 方法，或更新 manual 状态。
并发及生命周期：同步 UI action；源码未标记 async；耗时工作由 WizardModel 异步任务执行。
边界条件：源码范围无独立条件分支。
算法及性能：常数级事件分派；后续登录或扫描耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.devices.closure@vstack-alignment-leading-spacing-14；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.devices.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>。
语法位置：Button("更换账号扫码") { model.begi；源码定位 L379–L379。
触发条件：SwiftUI 在用户激活对应按钮时调用 action。
捕获值：读取 model。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-done-getter-sig1"></a>
### <code>WizardView.done</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.done#getter#private var done: some View { get }
完整签名：<code>private var done: some View { get }</code>；起止行：385–392；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：显示已保存的完成状态与后续蓝牙连接提示。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L385–L392 顺序：<code>private var done: some View {；VStack(spacing: 18) {；Image(systemName: &quot;checkmark.circle.fill&quot;).resizable().scaledToFit().frame(width: 60, height: 60).foregroundStyle(.teal)；…；.font(Theme.medium).foregroundStyle(.secondary).multilineTextAlignment(.center)；}.frame(maxWidth: .infinity).padding(.vertical, 65)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.done.closure@vstack-spacing-18#closure#closure()#callsite#VStack(spacing: 18)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定图标和文字视图构造，O(1)；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-done-closure-vstack-spacing-18-closure-sig1"></a>
### <code>WizardView.done.closure@vstack-spacing-18</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.done.closure@vstack-spacing-18#closure#closure()#callsite#VStack(spacing: 18)
完整签名：<code>closure()</code>；起止行：386–391；访问级别：private；所属类型/上下文：WizardView.done。
功能与设计目的：显示配对已保存及蓝牙连接即将建立的完成状态。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L386–L391 顺序：<code>VStack(spacing: 18) {；Image(systemName: &quot;checkmark.circle.fill&quot;).resizable().scaledToFit().frame(width: 60, height: 60).foregroundStyle(.teal)；Text(&quot;配对信息已保存&quot;).font(Theme.large.weight(.bold))；…；.font(Theme.medium).foregroundStyle(.secondary).multilineTextAlignment(.center)；}.frame(maxWidth: .infinity).padding(.vertical, 65)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.done#getter#private var done: some View { get }</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.done；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.done#getter#private var done: some View { get }</code>。
语法位置：VStack(spacing: 18)；源码定位 L386–L391。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-step-detail-method-sig1"></a>
### <code>WizardView.step(_:_:detail:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:)#method#private func step(_ number: String, _ title: String, detail: String) -> some View
完整签名：<code>private func step(_ number: String, _ title: String, detail: String) -&gt; some View</code>；起止行：394–403；访问级别：private；所属类型/上下文：WizardView。
功能与设计目的：根据 number/title/detail 构造一条向导步骤说明。
输入参数：_ number: String, _ title: String, detail: String
返回值与错误：some View；不抛错。
实现流程：源码 L394–L403 顺序：<code>private func step(_ number: String, _ title: String, detail: String) -&gt; some View {；HStack(alignment: .top, spacing: 14) {；Text(number).font(Theme.medium.weight(.semibold)).foregroundStyle(.teal)；…；Text(title).font(Theme.medium.weight(.semibold))；Text(detail).font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.welcome#getter#private var welcome: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14#closure#closure()#callsite#HStack(alignment: .top, spacing: 14)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定单行编号、标题、说明构造，O(1)；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardview-step-detail-closure-hstack-alignment-top-spacing-14-closure-sig1"></a>
### <code>WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14#closure#closure()#callsite#HStack(alignment: .top, spacing: 14)
完整签名：<code>closure()</code>；起止行：395–402；访问级别：private；所属类型/上下文：WizardView.step(_:_:detail:)。
功能与设计目的：构建单条步骤卡片，呈现编号、标题和说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L395–L402 顺序：<code>HStack(alignment: .top, spacing: 14) {；Text(number).font(Theme.medium.weight(.semibold)).foregroundStyle(.teal)；.frame(width: 28, height: 28).glassEffect(.regular, in: Circle())；…；Text(title).font(Theme.medium.weight(.semibold))；Text(detail).font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:)#method#private func step(_ number: String, _ title: String, detail: String) -&gt; some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.step(_:_:detail:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:)#method#private func step(_ number: String, _ title: String, detail: String) -&gt; some View</code>。
语法位置：HStack(alignment: .top, spacing: 14)；源码定位 L395–L402。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardview-step-detail-closure-hstack-alignment-top-spacing-14-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14.closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：<code>closure()</code>；起止行：398–401；访问级别：private；所属类型/上下文：WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14。
功能与设计目的：纵向排列步骤标题与说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L398–L401 顺序：<code>VStack(alignment: .leading, spacing: 4) {；Text(title).font(Theme.medium.weight(.semibold))；Text(detail).font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14#closure#closure()#callsite#HStack(alignment: .top, spacing: 14)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。；位置见语法字段。
状态与副作用：读取 UI 状态并组合子视图，不直接写模型。
并发及生命周期：同步视图构造；源码未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：构造当前子视图；无本轮运行量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14#closure#closure()#callsite#HStack(alignment: .top, spacing: 14)</code>。
语法位置：VStack(alignment: .leading, spacing: 4)；源码定位 L398–L401。
触发条件：SwiftUI 在父 body、计算属性或 sheet 呈现时调用对应 ViewBuilder。
捕获值：读取父视图可见的 model/manual 或函数局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardcontroller-show-target-ondone-method-sig1"></a>
### <code>WizardController.show(target:onDone:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.show(target:onDone:)#method#static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)
完整签名：<code>static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；起止行：413–415；访问级别：internal；所属类型/上下文：WizardController。
功能与设计目的：取得共享控制器并交给实例呈现目标设备及完成回调。
输入参数：target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void
返回值与错误：Void)；throws 错误由调用者处理。
实现流程：源码 L413–L415 顺序：<code>static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void) {；shared.present(target: target, onDone: onDone)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:)#method#private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定窗口复用/创建和状态赋值；首次窗口创建成本未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardcontroller-closeall-method-sig1"></a>
### <code>WizardController.closeAll()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.closeAll()#method#static func closeAll()
完整签名：<code>static func closeAll()</code>；起止行：417–419；访问级别：internal；所属类型/上下文：WizardController。
功能与设计目的：关闭并释放当前配对向导窗口引用。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L417–L419 顺序：<code>static func closeAll() {；shared.model.close()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.shutdown()#method#@MainActor func shutdown() async</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：关闭窗口并清除引用，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardcontroller-present-target-ondone-method-sig1"></a>
### <code>WizardController.present(target:onDone:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:)#method#private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)
完整签名：<code>private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；起止行：421–446；访问级别：private；所属类型/上下文：WizardController。
功能与设计目的：复用或创建窗口，更新模型目标/回调后显示向导。
输入参数：target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void
返回值与错误：Void)；throws 错误由调用者处理。
实现流程：可见且目标变化时 close、prepare、scan；目标相同只替换 onDone；置前并激活后返回。无可见窗口时 prepare/scan、安装弱引用 onClose，创建或复用 NSWindow、替换 rootView、居中并激活。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.show(target:onDone:)#method#static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.makeWindow()#method#private func makeWindow() -&gt; NSWindow</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:).closure@m-onclose#closure#closure()#callsite#m.onClose =</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let win = window, win.isVisible {；model.onDone = onDone；let m = model
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let win = window, win.isVisible {；if model.target?.id != target?.id {
算法及性能：固定状态更新和窗口呈现调用，O(1)；不遍历业务集合。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardcontroller-present-target-ondone-closure-m-onclose-closure-sig1"></a>
### <code>WizardController.present(target:onDone:).closure@m-onclose</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:).closure@m-onclose#closure#closure()#callsite#m.onClose =
完整签名：<code>closure()</code>；起止行：438–438；访问级别：private；所属类型/上下文：WizardController.present(target:onDone:)。
功能与设计目的：模型关闭向导时以弱引用收起当前 NSWindow。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：onClose 触发后以弱 self 访问 window；控制器存在时调用 orderOut(nil)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:)#method#private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：WizardModel.close() 调用 onClose 时触发。；位置见语法字段。
状态与副作用：控制器仍存活时调用 window.orderOut(nil) 收起窗口。
并发及生命周期：同步窗口回调；弱捕获避免控制器与闭包互相强持有。
边界条件：源码范围无独立条件分支。
算法及性能：一次可选读取和窗口状态调用；未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：WizardController.present(target:onDone:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:)#method#private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>。
语法位置：m.onClose =；源码定位 L438–L438。
触发条件：WizardModel.close() 调用 onClose 时触发。
捕获值：[weak self] 捕获 WizardController。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-wizardwindow-wizardcontroller-makewindow-method-sig1"></a>
### <code>WizardController.makeWindow()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.makeWindow()#method#private func makeWindow() -> NSWindow
完整签名：<code>private func makeWindow() -&gt; NSWindow</code>；起止行：448–461；访问级别：private；所属类型/上下文：WizardController。
功能与设计目的：创建并配置配对向导 NSWindow 与 SwiftUI 内容。
输入参数：无显式参数；读取实例状态。
返回值与错误：NSWindow；不抛错。
实现流程：源码 L448–L461 顺序：<code>private func makeWindow() -&gt; NSWindow {；let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 580),；styleMask: [.titled, .closable, .fullSizeContentView],；…；win.collectionBehavior = [.moveToActiveSpace]；return win</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.present(target:onDone:)#method#private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 580),；win.title = &quot;\(BuildInfo.appName) · 连接充电器&quot;；win.delegate = self
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：创建固定数量窗口/hosting对象，O(1)；呈现成本未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-wizardwindow-wizardcontroller-windowwillclose-method-sig1"></a>
### <code>WizardController.windowWillClose(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.windowWillClose(_:)#method#func windowWillClose(_ notification: Notification)
完整签名：<code>func windowWillClose(_ notification: Notification)</code>；起止行：463–463；访问级别：internal；所属类型/上下文：WizardController。
功能与设计目的：窗口关闭时通知模型取消登录/扫描，并清除控制器窗口引用。
输入参数：_ notification: Notification
返回值与错误：Void；不抛错。
实现流程：源码 L463–L463 顺序：<code>func windowWillClose(_ notification: Notification) { model.close() }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：取消任务、调用模型并清引用，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
