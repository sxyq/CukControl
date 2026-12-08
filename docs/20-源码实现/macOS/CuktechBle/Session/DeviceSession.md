# `DeviceSession.swift` 实现说明

源码路径：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift`  
source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`


## 类型与存储属性

`DeviceSession` 是 actor。字段访问均在 actor 隔离域中完成。

| 属性/字段 | 访问级别/类型 | 实际用途与生命周期 |
| --- | --- | --- |
| `snapshot` | `public private(set) DeviceSnapshot` | 当前连接、端口和设备状态；轮询/push/控制/断连路径更新。 |
| `deviceSettings` | `public private(set) DeviceSettings` | 最近一次设置读取或写入后的缓存。 |
| `onSnapshot`、`onLog`、`onPeripheralIdentified` | `public` 可选闭包 | 分别通知快照、日志和已识别 peripheral UUID；由上层安装，可设为 nil。 |
| `mac`、`token` | `private let [UInt8]` | 会话目标地址和认证凭据，构造后不变。 |
| `knownPeripheral` | `private var UUID?` | 连接后记住的系统外设 UUID，重连时交给 link。 |
| `pollInterval` | `public var TimeInterval` | 主循环轮询间隔；setter 将输入限制在0.5–10秒。 |
| `link`、`mible` | `private var CBMibleLink?`、`MibleSession?` | 复用的BLE传输层与当前认证协议会话；正常重连只清mible，stop时清两者并shutdown。 |
| `running`、`failures` | `private var Bool`、`Int` | 控制主循环以及重连退避次数；成功认证后清零失败数。 |
| `capturePort`、`captureTask` | `public private(set) Int?`、`private Task<Void, Never>?` | 当前采集详情端口和唯一采集任务；任务结束时清空。 |
| `transactionBusy`、`urgentControlCount`、`controlRevision` | `private var Bool`、`Int`、`Int` | 分别表示命令锁占用、用户控制计数和刷新结果版本。 |
| `urgentWaiters`、`backgroundWaiters` | `[TransactionWaiter]` | 保存等待命令锁的高优先级与后台 continuation。 |
| `TransactionWaiter.id`、`.continuation` | `let UUID`、`let CheckedContinuation<Void, Error>` | 以UUID取消排队项，并在取锁/取消时恢复等待任务。 |

## 实现体条目

以下身份、锚点、签名与行段逐项取自当前 CSV 及指定源码。

<a id="sym-devicesession-devicesession-init-mac-token-knownperipheral-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.init(mac:token:knownPeripheral:)#initializer#public init(mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil)

### `DeviceSession.init(mac:token:knownPeripheral:)`

完整签名：`public init(mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil)`

起止行：L41-L45；访问级别：public。

功能与设计目的：保存目标MAC、认证token及可选外设UUID。

输入参数：mac为目标地址字节；token为认证凭据；knownPeripheral为系统外设标识。

返回值与错误：初始化actor；不抛错。

实现流程：依次保存三个参数，其他字段采用声明初值。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：未找到直接源码调用点。

状态与副作用：凭据由actor持有至释放。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：MAC长度在连接层验证，不在初始化器检查。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-isrunning-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.isRunning()#method#public func isRunning() -> Bool

### `DeviceSession.isRunning()`

完整签名：`public func isRunning() -> Bool`

起止行：L47-L47；访问级别：public。

功能与设计目的：读取会话主循环运行标志。

输入参数：无参数。

返回值与错误：返回Bool；不抛错。

实现流程：返回running。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：只读状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：running不表示链路已连接。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setpollinterval-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPollInterval(_:)#method#public func setPollInterval(_ v: TimeInterval)

### `DeviceSession.setPollInterval(_:)`

完整签名：`public func setPollInterval(_ v: TimeInterval)`

起止行：L50-L50；访问级别：public。

功能与设计目的：把轮询间隔限制到0.5–10秒后保存。

输入参数：v为秒数。

返回值与错误：无返回值。

实现流程：min(10,max(0.5,v))后赋给pollInterval。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：未找到直接源码调用点。

状态与副作用：影响后续sleep时长。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：非有限输入无专门分支。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setloghandler-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setLogHandler(_:)#method#public func setLogHandler(_ handler: ((String) -> Void)?)

### `DeviceSession.setLogHandler(_:)`

完整签名：`public func setLogHandler(_ handler: ((String) -> Void)?)`

起止行：L51-L51；访问级别：public。

功能与设计目的：安装或清除日志回调。

输入参数：handler为可选字符串回调。

返回值与错误：无返回值。

实现流程：直接赋值onLog。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：未找到直接源码调用点。

状态与副作用：替换回调引用。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：nil表示清除。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setsnapshothandler-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSnapshotHandler(_:)#method#public func setSnapshotHandler(_ handler: ((DeviceSnapshot) -> Void)?)

### `DeviceSession.setSnapshotHandler(_:)`

完整签名：`public func setSnapshotHandler(_ handler: ((DeviceSnapshot) -> Void)?)`

起止行：L52-L52；访问级别：public。

功能与设计目的：安装或清除快照回调。

输入参数：handler为可选DeviceSnapshot回调。

返回值与错误：无返回值。

实现流程：直接赋值onSnapshot。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：未找到直接源码调用点。

状态与副作用：替换回调引用。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：nil表示清除。

算法及性能：O(1)。

需求及验证证据：R-05；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setperipheralhandler-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPeripheralHandler(_:)#method#public func setPeripheralHandler(_ handler: ((UUID) -> Void)?)

### `DeviceSession.setPeripheralHandler(_:)`

完整签名：`public func setPeripheralHandler(_ handler: ((UUID) -> Void)?)`

起止行：L53-L53；访问级别：public。

功能与设计目的：安装或清除外设UUID回调。

输入参数：handler为可选UUID回调。

返回值与错误：无返回值。

实现流程：直接赋值onPeripheralIdentified。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：未找到直接源码调用点。

状态与副作用：替换回调引用。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：UUID变化时才触发。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-start-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async

### `DeviceSession.start()`

完整签名：`public func start() async`

起止行：L55-L95；访问级别：public。

功能与设计目的：运行连接、认证、轮询和自动重连循环。

输入参数：无参数。

返回值与错误：async无返回值；循环错误内部捕获并转状态/日志，不向调用方抛出。

实现流程：防重复/取消；设running、清failures；循环connectOnce；成功后清failures；连接中按pollInterval刷新；断开拆连接并等0.8秒；异常时拆连接、递增失败数、humanize/publish/log、算退避并sleep；结束记录日志。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.publish(status:connected:error:)#method#private func publish(status: String, connected: Bool, error: String?)`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.humanize(_:)#method#private func humanize(_ error: Error) -> String`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.backoffSeconds(_:error:)#method#private func backoffSeconds(_ failures: Int, error: Error) -> TimeInterval`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.log(_:)#method#private func log(_ s: String)`。

状态与副作用：维护running/failures/snapshot；stop后退出。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：认证退避5/10/20/40/80秒；其他错误2/4/8秒；正常断连0.8秒。

算法及性能：连接、认证、轮询顺序执行；等待成本由BLE/设备响应决定。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-stop-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.stop()#method#public func stop() async

### `DeviceSession.stop()`

完整签名：`public func stop() async`

起止行：L97-L104；访问级别：public。

功能与设计目的：停止会话，等待采集任务结束并彻底释放link。

输入参数：无参数。

返回值与错误：async无返回值。

实现流程：设running=false；取消captureTask并await其value；清任务字段；teardownLink。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()`。

状态与副作用：清理协议会话、回调、central及连接。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：等待采集任务结束后才拆link。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reconnectnow-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reconnectNow()#method#public func reconnectNow()

### `DeviceSession.reconnectNow()`

完整签名：`public func reconnectNow()`

起止行：L108-L111；访问级别：public。

功能与设计目的：让主循环尽快进入重连，不创建新central。

输入参数：无参数。

返回值与错误：无返回值。

实现流程：dropConnection后publish连接中状态。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.publish(status:connected:error:)#method#private func publish(status: String, connected: Bool, error: String?)`。

状态与副作用：清mible及通知handler，保留link对象。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：实际connect由start循环执行。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-teardownlink-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()

### `DeviceSession.teardownLink()`

完整签名：`private func teardownLink()`

起止行：L116-L125；访问级别：private。

功能与设计目的：停止并丢弃CBMibleLink及MibleSession。

输入参数：无参数。

返回值与错误：无返回值。

实现流程：暂存旧link；link/mible设nil；清旧link的四个handler；调用shutdown。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.stop()#method#public func stop() async`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.shutdown()#method#public func shutdown()`。

状态与副作用：解除handler并取消外设连接/扫描。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：整体停止路径使用；重连用dropConnection。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-dropconnection-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()

### `DeviceSession.dropConnection()`

完整签名：`private func dropConnection()`

起止行：L128-L132；访问级别：private。

功能与设计目的：清MibleSession并关闭连接，但保留CBMibleLink供重用。

输入参数：无参数。

返回值与错误：无返回值。

实现流程：mible=nil；清link.onNotification；link.shutdown。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reconnectNow()#method#public func reconnectNow()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.shutdown()#method#public func shutdown()`。

状态与副作用：清当前协议通知回调；保留link与其log/disconnect handler。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：新连接继续复用同一个central。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-linkorcreate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink

### `DeviceSession.linkOrCreate()`

完整签名：`private func linkOrCreate() -> CBMibleLink`

起止行：L135-L149；访问级别：private。

功能与设计目的：返回现有link或创建并安装一次日志/断连闭包。

输入参数：无参数。

返回值与错误：返回CBMibleLink。

实现流程：已有link则同步preferredIdentifier并返回；否则创建、绑定onLog/onDisconnect、写入preferredIdentifier。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.init()#initializer#public override init()`。

状态与副作用：闭包弱捕获self/link，避免引用环。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：每个session只持有一个可复用link。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-linkorcreate-closure-l-onlog-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog#closure#closure(s)#callsite#l.onLog =

### `DeviceSession.linkOrCreate().closure@l-onlog`

完整签名：`closure(s)`

起止行：L141-L143；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：接收CBMibleLink日志并投递actor。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`；语法位置：`l-onlog`；触发条件：CoreBluetooth日志传入时调用；捕获值：weak self、weak l、参数s；输入输出和状态变化：输入s:String；返回Void；异步转发日志。

返回值与错误：输入s；创建Task调handleLinkLog，不直接改状态。

实现流程：接收CBMibleLink日志并投递actor。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`。直接被调者：未找到直接源码调用点。

状态与副作用：输入s；创建Task调handleLinkLog，不直接改状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-linkorcreate-closure-l-onlog-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog.closure@task#closure#closure()#callsite#Task

### `DeviceSession.linkOrCreate().closure@l-onlog.closure@task`

完整签名：`closure()`

起止行：L142-L142；访问级别：closure（父作用域访问级别：internal）。

功能与设计目的：在actor上await handleLinkLog(l,s)。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog#closure#closure(s)#callsite#l.onLog =`；语法位置：`task`；触发条件：外层回调创建Task后运行；捕获值：外层捕获的weak self/l、参数s；输入输出和状态变化：输入为空；返回Void；调用actor helper。

返回值与错误：无显式输入输出；可能调用onLog。

实现流程：在actor上await handleLinkLog(l,s)。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog#closure#closure(s)#callsite#l.onLog =`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog#closure#closure(s)#callsite#l.onLog =`。直接被调者：未找到直接源码调用点。

状态与副作用：无显式输入输出；可能调用onLog。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-linkorcreate-closure-l-ondisconnect-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect#closure#closure(why)#callsite#l.onDisconnect =

### `DeviceSession.linkOrCreate().closure@l-ondisconnect`

完整签名：`closure(why)`

起止行：L144-L146；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：接收断连原因并投递actor。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`；语法位置：`l-ondisconnect`；触发条件：外设断连回调触发时调用；捕获值：weak self、weak l、参数why；输入输出和状态变化：输入why:String；返回Void；投递断连处理。

返回值与错误：输入why；创建Task，不直接改状态。

实现流程：接收断连原因并投递actor。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`。直接被调者：未找到直接源码调用点。

状态与副作用：输入why；创建Task，不直接改状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-linkorcreate-closure-l-ondisconnect-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect.closure@task#closure#closure()#callsite#Task

### `DeviceSession.linkOrCreate().closure@l-ondisconnect.closure@task`

完整签名：`closure()`

起止行：L145-L145；访问级别：closure（父作用域访问级别：internal）。

功能与设计目的：在actor上await handleDisconnect(l,why)。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect#closure#closure(why)#callsite#l.onDisconnect =`；语法位置：`task`；触发条件：外层回调创建Task后运行；捕获值：外层捕获的weak self/l、参数why；输入输出和状态变化：输入为空；返回Void；调用actor helper。

返回值与错误：过滤旧link并发布断开状态。

实现流程：在actor上await handleDisconnect(l,why)。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect#closure#closure(why)#callsite#l.onDisconnect =`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect#closure#closure(why)#callsite#l.onDisconnect =`。直接被调者：未找到直接源码调用点。

状态与副作用：过滤旧link并发布断开状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-rememberperipheral-from-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.rememberPeripheral(_:from:)#method#private func rememberPeripheral(_ id: UUID, from source: CBMibleLink?)

### `DeviceSession.rememberPeripheral(_:from:)`

完整签名：`private func rememberPeripheral(_ id: UUID, from source: CBMibleLink?)`

起止行：L152-L158；访问级别：private。

功能与设计目的：只记录当前link识别到的新UUID并通知上层。

输入参数：id为外设UUID；source为回调来源link。

返回值与错误：无返回值。

实现流程：过滤nil、旧link和同UUID；写knownPeripheral、记日志并调用回调。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.log(_:)#method#private func log(_ s: String)`。

状态与副作用：可能由上层保存配置。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：旧link迟到回调不更新。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-connectonce-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws

### `DeviceSession.connectOnce()`

完整签名：`private func connectOnce() async throws`

起止行：L160-L200；访问级别：private。

功能与设计目的：连接GATT、尽力读取固件并完成MibleSession认证。

输入参数：使用actor中的mac/token/knownPeripheral。

返回值与错误：async throws；连接/认证错误向start传播；取消、停止、link/session变化时CancellationError。

实现流程：拆旧连接并发布连接中；获取link；connect；检查取消/running/对象身份；try?读取固件；构造MibleSession并安装trace/push/notification回调；发布认证中；authenticate；复核取消/session；保存外设UUID、耗时及已连接快照。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.init(link:token:)#initializer#public init(link: MibleLink, token: [UInt8]) throws`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.rememberPeripheral(_:from:)#method#private func rememberPeripheral(_ id: UUID, from source: CBMibleLink?)`。

状态与副作用：替换mible、安装回调并更新snapshot；固件读取失败只留下nil。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：每个await后检查Task取消、running及link/session对象身份。

算法及性能：连接/GATT/认证串行；固件读取错误被try?忽略。

需求及验证证据：R-03；间接证据：现存 MibleSessionTests.testFullAuthAndGet、testWrongTokenFailsAtDeviceHmac 覆盖协议认证；没有 DeviceSession.connectOnce 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-connectonce-closure-session-trace-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce().closure@session-trace#closure#closure(t)#callsite#session.trace =

### `DeviceSession.connectOnce().closure@session-trace`

完整签名：`closure(t)`

起止行：L177-L177；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：把协议trace转成actor日志任务。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；语法位置：`session-trace`；触发条件：MibleSession输出trace时调用；捕获值：weak self、参数t；输入输出和状态变化：输入t:String；返回Void；创建日志Task。

返回值与错误：输入t:String；创建Task调log。

实现流程：把协议trace转成actor日志任务。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：输入t:String；创建Task调log。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-connectonce-closure-session-trace-closure-session-trace-weak-self-t-in-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce().closure@session-trace.closure@session-trace-weak-self-t-in-task#closure#closure()#callsite#session.trace = { [weak self] t in Task

### `DeviceSession.connectOnce().closure@session-trace.closure@session-trace-weak-self-t-in-task`

完整签名：`closure()`

起止行：L177-L177；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：在Task中await self.log(t)。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；语法位置：`session-trace-weak-self-t-in-task`；触发条件：外层trace closure创建Task后运行；捕获值：外层弱self、参数t；输入输出和状态变化：输入为空；返回Void；await log。

返回值与错误：无返回值；可能触发上层日志handler。

实现流程：在Task中await self.log(t)。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；可能触发上层日志handler。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-connectonce-closure-session-onpush-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce().closure@session-onpush#closure#closure(message)#callsite#session.onPush =

### `DeviceSession.connectOnce().closure@session-onpush`

完整签名：`closure(message)`

起止行：L178-L181；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：将协议push交给handlePush。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；语法位置：`session-onpush`；触发条件：MibleSession交付push时调用；捕获值：weak self、weak session、参数message；输入输出和状态变化：输入MiotMessage；返回Void；await handlePush。

返回值与错误：session nil返回；否则await handlePush。

实现流程：将协议push交给handlePush。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：session nil返回；否则await handlePush。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-connectonce-closure-l-onnotification-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce().closure@l-onnotification#closure#closure(ch, data)#callsite#l.onNotification =

### `DeviceSession.connectOnce().closure@l-onnotification`

完整签名：`closure(ch, data)`

起止行：L182-L182；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：将channel/data通知传给MibleSession。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；语法位置：`l-onnotification`；触发条件：活跃BLE特征通知到达时调用；捕获值：当前session、参数ch/data；输入输出和状态变化：输入MibleChannel和[UInt8]；返回Void；同步转发notification。

返回值与错误：调用handleNotification，不直接修改DeviceSession状态。

实现流程：将channel/data通知传给MibleSession。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：调用handleNotification，不直接修改DeviceSession状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-handlelinklog-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handleLinkLog(_:_:)#method#private func handleLinkLog(_ source: CBMibleLink?, _ msg: String)

### `DeviceSession.handleLinkLog(_:_:)`

完整签名：`private func handleLinkLog(_ source: CBMibleLink?, _ msg: String)`

起止行：L202-L205；访问级别：private。

功能与设计目的：过滤旧link日志并转交上层。

输入参数：source为link；msg为日志文本。

返回值与错误：无返回值。

实现流程：source非nil且等于当前link时调用log。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-onlog.closure@task#closure#closure()#callsite#Task`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.log(_:)#method#private func log(_ s: String)`。

状态与副作用：可能触发onLog。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：旧link日志忽略。

算法及性能：本地状态操作 O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-handlepush-from-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)

### `DeviceSession.handlePush(_:from:)`

完整签名：`private func handlePush(_ message: MiotMessage, from session: MibleSession)`

起止行：L207-L225；访问级别：private。

功能与设计目的：处理端口push快照，或触发PIID16开关回读。

输入参数：message为MIoT消息；session为来源会话。

返回值与错误：无返回值。

实现流程：过滤旧session/非push/SIID非2；PIID16空值且无urgent控制时建回读Task；否则仅处理PIID1..4、成功码及可解析PortData，更新端口/时间并通知。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce().closure@session-onpush#closure#closure(message)#callsite#session.onPush =`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async`。

状态与副作用：更新snapshot并可能创建异步任务。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：错误码、范围、数据格式或会话身份不符时忽略。

算法及性能：每条消息更新一个端口，解析随短payload长度增长。

需求及验证证据：R-05；间接证据：现存 MibleSessionTests.testPortPushIsParsedAndDeliveredWhileReading、testEmptyPortSwitchPushIsDeliveredWhileReading 覆盖协议层 push；不验证本方法快照变化；本轮未执行测试。

<a id="sym-devicesession-devicesession-handlepush-from-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:).closure@task#closure#closure()#callsite#Task

### `DeviceSession.handlePush(_:from:).closure@task`

完整签名：`closure()`

起止行：L211-L214；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：异步回读PIID16。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)`；语法位置：`task`；触发条件：命中PIID16空值push分支并且无urgent控制时创建；捕获值：weak self、weak session；输入输出和状态变化：无参数；返回Void；可能触发端口开关GET。

返回值与错误：无参数；await refreshPortSwitch。

实现流程：异步回读PIID16。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)`。直接被调者：未找到直接源码调用点。

状态与副作用：无参数；await refreshPortSwitch。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshportswitch-from-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async

### `DeviceSession.refreshPortSwitch(from:)`

完整签名：`private func refreshPortSwitch(from session: MibleSession) async`

起止行：L227-L241；访问级别：private。

功能与设计目的：空开关push后GET PIID16并更新掩码。

输入参数：session为来源MibleSession。

返回值与错误：async无返回值；取消被忽略，其他错误记日志。

实现流程：检查urgent/session/auth/connected；后台锁中再检查；GET；复核对象与响应后applyPortSwitch。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.applyPortSwitch(_:)#method#private func applyPortSwitch(_ mask: UInt32)`。

状态与副作用：成功时更新开关位与snapshot。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：urgent操作、断连、会话替换、无效响应均不更新。

算法及性能：一次GET，timeout 4秒。

需求及验证证据：R-05/R-06；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshportswitch-from-closure-guard-let-message-try-await-withtransactionlock-urgent-false-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:).closure@guard-let-message-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#guard let message = try await withTransactionLock(urgent: false,

### `DeviceSession.refreshPortSwitch(from:).closure@guard-let-message-try-await-withtransactionlock-urgent-false`

完整签名：`closure()`

起止行：L230-L234；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：后台锁内复核连接后GET PIID16。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async`；语法位置：`guard-let-message-try-await-withtransactionlock-urgent-false`；触发条件：refreshPortSwitch取得事务锁时执行；捕获值：session；输入输出和状态变化：输出MiotMessage?；对象失效时throw CancellationError。

返回值与错误：返回消息；无效时抛CancellationError。

实现流程：后台锁内复核连接后GET PIID16。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async`。直接被调者：未找到直接源码调用点。

状态与副作用：返回消息；无效时抛CancellationError。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-handledisconnect-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handleDisconnect(_:_:)#method#private func handleDisconnect(_ source: CBMibleLink?, _ why: String)

### `DeviceSession.handleDisconnect(_:_:)`

完整签名：`private func handleDisconnect(_ source: CBMibleLink?, _ why: String)`

起止行：L243-L247；访问级别：private。

功能与设计目的：处理当前link断连并发布错误状态。

输入参数：source为link；why为原因。

返回值与错误：无返回值。

实现流程：过滤nil/旧link；记录原因并publish disconnected。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate().closure@l-ondisconnect.closure@task#closure#closure()#callsite#Task`。直接被调者：未找到直接源码调用点。

状态与副作用：更新snapshot与界面回调。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：不直接重连；start循环检测断连。

算法及性能：O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshonce-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws

### `DeviceSession.refreshOnce()`

完整签名：`private func refreshOnce() async throws`

起止行：L249-L310；访问级别：private。

功能与设计目的：串行读取开关、模式及四口数据并发布快照。

输入参数：无参数；使用当前认证session。

返回值与错误：async throws；未认证或六项均无响应且无新push时抛MibleError；命令错误传播。

实现流程：记录revision与采样时间；依序GET PIID16、5、1..4；各项前检查urgent/session；解析数据；合并并发push；revision/session未变时保存快照；全部无应答且无push抛timeout。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：更新开关/模式/四口/时间并通知。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：urgent操作中止本轮；revision或session变化时丢弃结果。

算法及性能：最多6个顺序GET；timeout分别4秒、4秒及4×2.5秒。

需求及验证证据：R-05；MibleSessionTests 覆盖协议消息，不覆盖本方法的轮询/开关状态；未找到直接测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#if let m = try await withTransactionLock(urgent: false,

### `DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false`

完整签名：`closure()`

起止行：L260-L265；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内GET端口开关PIID16。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；语法位置：`if-let-m-try-await-withtransactionlock-urgent-false`；触发条件：refreshOnce读取PIID16时执行；捕获值：session；输入输出和状态变化：输出PIID16响应；对象失效时throw CancellationError。

返回值与错误：返回消息；失效抛CancellationError。

实现流程：锁内GET端口开关PIID16。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：返回消息；失效抛CancellationError。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig2"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#if let m = try await withTransactionLock(urgent: false,#occurrence#2

### `DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false`

完整签名：`closure()`

起止行：L270-L275；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内GET场景模式PIID5。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；语法位置：`if-let-m-try-await-withtransactionlock-urgent-false`；触发条件：refreshOnce读取PIID16时执行；捕获值：session；输入输出和状态变化：输出PIID16响应；对象失效时throw CancellationError。

返回值与错误：返回消息；失效抛CancellationError。

实现流程：锁内GET场景模式PIID5。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：返回消息；失效抛CancellationError。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig3"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#if let m = try await withTransactionLock(urgent: false,#occurrence#3

### `DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false`

完整签名：`closure()`

起止行：L285-L290；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内GETPIID(i+1)端口数据。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；语法位置：`if-let-m-try-await-withtransactionlock-urgent-false`；触发条件：refreshOnce读取PIID16时执行；捕获值：session；输入输出和状态变化：输出PIID16响应；对象失效时throw CancellationError。

返回值与错误：返回消息；失效抛CancellationError。

实现流程：锁内GETPIID(i+1)端口数据。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：返回消息；失效抛CancellationError。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setportenabled-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortEnabled(_:_:)#method#public func setPortEnabled(_ index: Int, _ enabled: Bool) async throws

### `DeviceSession.setPortEnabled(_:_:)`

完整签名：`public func setPortEnabled(_ index: Int, _ enabled: Bool) async throws`

起止行：L315-L317；访问级别：public。

功能与设计目的：设置单个0-based端口开关。

输入参数：index为0..3；enabled为目标状态。

返回值与错误：async throws；传递参数/连接/命令/回读错误。

实现流程：转调setPortSwitch(index,enabled,nil)。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`。

状态与副作用：读改写单一bit并确认回读。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：仅接收0..3。

算法及性能：最多1次初始GET、1次SET、4次确认GET。

需求及验证证据：R-06；MibleSessionTests 覆盖协议消息，不覆盖本方法的轮询/开关状态；未找到直接测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-closescheduledports-deadline-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.closeScheduledPorts(_:deadline:)#method#public func closeScheduledPorts(_ index: Int?, deadline: Date) async throws

### `DeviceSession.closeScheduledPorts(_:deadline:)`

完整签名：`public func closeScheduledPorts(_ index: Int?, deadline: Date) async throws`

起止行：L320-L322；访问级别：public。

功能与设计目的：定时规则关闭指定端口或所有端口。

输入参数：index可选0..3；nil全关；deadline是最晚开始写入时间。

返回值与错误：async throws；传递deadline和设备错误。

实现流程：调用setPortSwitch(index,false,deadline)。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:)#method#private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`。

状态与副作用：复用普通端口开关和snapshot更新。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：通道忙至deadline时不发命令；nil写零掩码。

算法及性能：同setPortSwitch。

需求及验证证据：R-09；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws

### `DeviceSession.setPortSwitch(_:enabled:deadline:)`

完整签名：`private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`

起止行：L324-L382；访问级别：private。

功能与设计目的：执行端口开关读改写及最多四轮设备回读。

输入参数：index可选0..3；enabled为目标位；deadline可选。

返回值与错误：async throws；非法端口、未认证、超时、设备拒绝或取消抛错误。

实现流程：验证连接及index；urgent计数/revision增加并defer；锁内GET当前掩码或生成全开/关掩码；SET PIID16；每700ms最多4次GET；应用读回值并比较最后成功与目标值。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.applyPortSwitch(_:)#method#private func applyPortSwitch(_ mask: UInt32)`。

状态与副作用：维护urgent计数/revision与snapshot。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：初始掩码无应答时不写；最后读回失败时实际状态未知。

算法及性能：最多1 GET+1 SET+4 GET；确认间隔700ms。

需求及验证证据：R-06/R-09；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setportswitch-enabled-deadline-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:).$defer#nested_function#defer

### `DeviceSession.setPortSwitch(_:enabled:deadline:).$defer`

完整签名：`defer`

起止行：L332-L332；访问级别：nested_function（父作用域访问级别：private）。

功能与设计目的：在退出时将urgentControlCount减一。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`；语法位置：defer语句；触发条件：父方法退出；捕获父actor事务状态。

返回值与错误：defer在成功、错误或取消退出时执行递减。

实现流程：defer在成功、错误或取消退出时执行递减。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：释放urgent控制计数，不调用额外函数。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：计数在控制闭包整个等待/执行期间保持增加。

算法及性能：O(1)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setportswitch-enabled-deadline-closure-try-await-withtransactionlock-urgent-true-startbefore-deadline-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:).closure@try-await-withtransactionlock-urgent-true-startbefore-deadline#closure#closure()#callsite#try await withTransactionLock(urgent: true, startBefore: deadline)

### `DeviceSession.setPortSwitch(_:enabled:deadline:).closure@try-await-withtransactionlock-urgent-true-startbefore-deadline`

完整签名：`closure()`

起止行：L334-L381；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内读改写开关、SET并最多四次GET确认。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`；语法位置：`try-await-withtransactionlock-urgent-true-startbefore-deadline`；触发条件：urgent事务获锁后执行；捕获值：session/index/enabled/deadline；输入输出和状态变化：输出Void；执行PIID16读改写，更新开关快照或抛错。

返回值与错误：无返回值；命令/取消/回读/拒绝错误向外抛。

实现流程：锁内读改写开关、SET并最多四次GET确认。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；命令/取消/回读/拒绝错误向外抛。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-applyportswitch-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.applyPortSwitch(_:)#method#private func applyPortSwitch(_ mask: UInt32)

### `DeviceSession.applyPortSwitch(_:)`

完整签名：`private func applyPortSwitch(_ mask: UInt32)`

起止行：L384-L392；访问级别：private。

功能与设计目的：更新低四位开关掩码及各口enabled状态。

输入参数：mask为设备掩码。

返回值与错误：无返回值。

实现流程：revision递增；mask&0x0F；遍历四口写enabled；调用onSnapshot。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：更新snapshot及回调。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：高四位丢弃。

算法及性能：四口固定遍历O(1)。

需求及验证证据：R-06；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setscenemode-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws

### `DeviceSession.setSceneMode(_:)`

完整签名：`public func setSceneMode(_ mode: Int) async throws`

起止行：L395-L420；访问级别：public。

功能与设计目的：设置1..4场景并读取固件实际接受值。

输入参数：mode为模式编号。

返回值与错误：async throws；非法值、未认证、命令失败、回读不符均抛错。

实现流程：验证范围/session；增加urgent/revision并defer；锁内SET PIID5、GET PIID5；更新snapshot并比较回读。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:)#method#func setScene(_ mode: Int)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：更新sceneMode并触发快照。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：mode仅1..4；会话变化取消。

算法及性能：一次SET timeout6秒与一次GET timeout4秒。

需求及验证证据：R-07；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setscenemode-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:).$defer#nested_function#defer

### `DeviceSession.setSceneMode(_:).$defer`

完整签名：`defer`

起止行：L401-L401；访问级别：nested_function（父作用域访问级别：public）。

功能与设计目的：在退出时将urgentControlCount减一。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`；语法位置：defer语句；触发条件：父方法退出；捕获父actor事务状态。

返回值与错误：defer在成功、错误或取消退出时执行递减。

实现流程：defer在成功、错误或取消退出时执行递减。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：释放urgent控制计数。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：场景事务整个执行期间计数有效。

算法及性能：O(1)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setscenemode-closure-try-await-withtransactionlock-urgent-true-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:).closure@try-await-withtransactionlock-urgent-true#closure#closure()#callsite#try await withTransactionLock(urgent: true)

### `DeviceSession.setSceneMode(_:).closure@try-await-withtransactionlock-urgent-true`

完整签名：`closure()`

起止行：L403-L419；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：锁内SET/GET场景并比较。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`；语法位置：`try-await-withtransactionlock-urgent-true`；触发条件：urgent场景事务获锁后执行；捕获值：session/mode；输入输出和状态变化：输出Void；执行PIID5写读并更新模式快照。

返回值与错误：无返回值；写/读/取消/不匹配错误传播。

实现流程：锁内SET/GET场景并比较。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setSceneMode(_:)#method#public func setSceneMode(_ mode: Int) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；写/读/取消/不匹配错误传播。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reloadsettings-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings

### `DeviceSession.reloadSettings()`

完整签名：`public func reloadSettings() async -> DeviceSettings`

起止行：L431-L478；访问级别：public。

功能与设计目的：顺序读取设置；不可读项目保持nil。

输入参数：无参数；使用当前认证session。

返回值与错误：async返回DeviceSettings；无session或事务失败时返回既有缓存。

实现流程：urgent锁中GET PIID6、19、20、15、13、21、9..12、17、18；映射成功项、拆协商值、加时间戳；session仍同一时保存并记摘要。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText#method#private func optText<T>(_ v: T?) -> String<T>(_ v: T?) -> String`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：成功时替换deviceSettings并记日志。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：单项失败转nil；session替换保留旧缓存。

算法及性能：14次顺序GET，每次timeout3秒。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true#closure#closure()#callsite#let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true)

### `DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true`

完整签名：`closure()`

起止行：L434-L466；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：锁内顺序读取设置并构造DeviceSettings。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；语法位置：`let-loaded-devicesettings-try-await-withtransactionlock-urgent-true`；触发条件：reloadSettings取得urgent锁后执行；捕获值：session；输入输出和状态变化：输出DeviceSettings；逐项读到的值写入局部结果。

返回值与错误：返回DeviceSettings；外层try?失败转nil。

实现流程：锁内顺序读取设置并构造DeviceSettings。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`。直接被调者：未找到直接源码调用点。

状态与副作用：返回DeviceSettings；外层try?失败转nil。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-get-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true.get(_:)#nested_function#func get(_ piid: UInt16) async -> UInt32?

### `DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true.get(_:)`

完整签名：`func get(_ piid: UInt16) async -> UInt32?`

起止行：L437-L443；访问级别：nested_function（父作用域访问级别：internal）。

功能与设计目的：对piid做单项GET，失败/换会话返回nil。

输入参数：父实现体：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true#closure#closure()#callsite#let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true)`。语法位置/触发条件：`let-loaded-devicesettings-try-await-withtransactionlock-urgent-true.get(_:)`；加载闭包依序调用；捕获session。 捕获值：无显式捕获列表；读取父作用域中的值。输入输出与状态变化：输入UInt16，输出UInt32?；try?使命令错误为nil。

返回值与错误：输入UInt16，输出UInt32?；try?使命令错误为nil。

实现流程：对piid做单项GET，失败/换会话返回nil。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true#closure#closure()#callsite#let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true)`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true#closure#closure()#callsite#let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true)`。直接被调者：未找到直接源码调用点。

状态与副作用：输入UInt16，输出UInt32?；try?使命令错误为nil。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reloadsettings-closure-out-protocolflags-map-stri-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@out-protocolflags-map-stri#closure#closure($0)#callsite#+ "协议位=\(out.protocolFlags.map { Stri

### `DeviceSession.reloadSettings().closure@out-protocolflags-map-stri`

完整签名：`closure($0)`

起止行：L473-L473；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：将可选协议掩码格式化成8位十六进制日志。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；语法位置：`out-protocolflags-map-stri`；触发条件：生成设置摘要日志且protocolFlags非nil时执行；捕获值：out.protocolFlags、格式化函数；输入输出和状态变化：输入UInt32；输出格式化String；无状态变化。

返回值与错误：输入UInt32，输出String；无状态变化。

实现流程：将可选协议掩码格式化成8位十六进制日志。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`。直接被调者：未找到直接源码调用点。

状态与副作用：输入UInt32，输出String；无状态变化。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-reloadsettings-closure-out-countdowns-map-optt-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@out-countdowns-map-optt#closure#closure($0)#callsite#+ "倒计时=\(out.countdowns.map { optT

### `DeviceSession.reloadSettings().closure@out-countdowns-map-optt`

完整签名：`closure($0)`

起止行：L474-L474；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：格式化倒计时字段并斜杠连接。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；语法位置：`out-countdowns-map-optt`；触发条件：生成倒计时摘要时对每项执行；捕获值：out.countdowns、self.optText；输入输出和状态变化：输入可选分钟数；输出String；无状态变化。

返回值与错误：输入可选分钟，输出String；调用optText。

实现流程：格式化倒计时字段并斜杠连接。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`。直接被调者：未找到直接源码调用点。

状态与副作用：输入可选分钟，输出String；调用optText。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-opttext-closure-private-func-opttext-t-v-t-string-v-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText.closure@private-func-opttext-t-v-t-string-v-map#closure#closure($0)#callsite#private func optText<T>(_ v: T?) -> String { v.map<T>(_ v: T?) -> String { v.map

### `DeviceSession.optText.closure@private-func-opttext-t-v-t-string-v-map`

完整签名：`closure($0)`

起止行：L480-L480；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：Optional非nil时插值为字符串。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText#method#private func optText<T>(_ v: T?) -> String<T>(_ v: T?) -> String`；语法位置：`private-func-opttext-t-v-t-string-v-map`；触发条件：optText输入非nil时由Optional.map调用；捕获值：Optional输入值；输入输出和状态变化：输入T；输出String；Optional nil时不执行。

返回值与错误：输入T，输出String；nil不执行闭包。

实现流程：Optional非nil时插值为字符串。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText#method#private func optText<T>(_ v: T?) -> String<T>(_ v: T?) -> String`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText#method#private func optText<T>(_ v: T?) -> String<T>(_ v: T?) -> String`。直接被调者：未找到直接源码调用点。

状态与副作用：输入T，输出String；nil不执行闭包。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-opttext-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.optText#method#private func optText<T>(_ v: T?) -> String<T>(_ v: T?) -> String<T>(_ v: T?) -> String

### `DeviceSession.optText`

完整签名：`private func optText<T>(_ v: T?) -> String`

起止行：L480-L480；访问级别：private。

功能与设计目的：格式化可选设置值供日志显示。

输入参数：v为任意可选泛型值。

返回值与错误：返回字符串；nil变问号。

实现流程：非nil执行插值；nil返回`?`。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings`。直接被调者：未找到直接源码调用点。

状态与副作用：只生成日志文本。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：不写设置状态。

算法及性能：O(1)加字符串化成本。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setscreentimeout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setScreenTimeout(_:)#method#public func setScreenTimeout(_ value: Int) async throws

### `DeviceSession.setScreenTimeout(_:)`

完整签名：`public func setScreenTimeout(_ value: Int) async throws`

起止行：L482-L488；访问级别：public。

功能与设计目的：设置息屏时间。

输入参数：value为ScreenTimeout有效rawValue。

返回值与错误：async throws；参数、写入或严格回读错误抛出。

实现流程：调用writeSetting(PIID 6, strict:true)；成功后写deviceSettings.screenTimeout。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：成功后更新deviceSettings.screenTimeout。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：拒绝未列出的rawValue。

算法及性能：一次SET加一次GET。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setidlescreenoff-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setIdleScreenOff(_:)#method#public func setIdleScreenOff(_ on: Bool) async throws

### `DeviceSession.setIdleScreenOff(_:)`

完整签名：`public func setIdleScreenOff(_ on: Bool) async throws`

起止行：L490-L493；访问级别：public。

功能与设计目的：设置空闲息屏。

输入参数：on为布尔目标值，转为1/0。

返回值与错误：async throws；参数、写入或严格回读错误抛出。

实现流程：调用writeSetting(PIID 19, strict:true)；成功后写deviceSettings.idleScreenOff。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：成功后更新deviceSettings.idleScreenOff。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：无单独范围判断。

算法及性能：一次SET加一次GET。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setscreenlock-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setScreenLock(_:)#method#public func setScreenLock(_ on: Bool) async throws

### `DeviceSession.setScreenLock(_:)`

完整签名：`public func setScreenLock(_ on: Bool) async throws`

起止行：L495-L498；访问级别：public。

功能与设计目的：设置方向锁。

输入参数：on为布尔目标值，转为1/0。

返回值与错误：async throws；参数、写入或严格回读错误抛出。

实现流程：调用writeSetting(PIID 20, strict:true)；成功后写deviceSettings.screenLock。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：成功后更新deviceSettings.screenLock。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：无单独范围判断。

算法及性能：一次SET加一次GET。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setusblowcurrent-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setUSBLowCurrent(_:)#method#public func setUSBLowCurrent(_ on: Bool) async throws

### `DeviceSession.setUSBLowCurrent(_:)`

完整签名：`public func setUSBLowCurrent(_ on: Bool) async throws`

起止行：L500-L503；访问级别：public。

功能与设计目的：设置USB-A小电流。

输入参数：on为布尔目标值，转为1/0。

返回值与错误：async throws；参数、写入或严格回读错误抛出。

实现流程：调用writeSetting(PIID 15, strict:true)；成功后写deviceSettings.usbALowCurrent。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：成功后更新deviceSettings.usbALowCurrent。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：无单独范围判断。

算法及性能：一次SET加一次GET。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setlanguage-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setLanguage(_:)#method#public func setLanguage(_ value: Int) async throws

### `DeviceSession.setLanguage(_:)`

完整签名：`public func setLanguage(_ value: Int) async throws`

起止行：L505-L509；访问级别：public。

功能与设计目的：设置语言。

输入参数：value为0英文或1中文。

返回值与错误：async throws；参数、写入或严格回读错误抛出。

实现流程：调用writeSetting(PIID 13, strict:true)；成功后写deviceSettings.language。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：成功后更新deviceSettings.language。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：只接受0或1。

算法及性能：一次SET加一次GET。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setprotocol-port-on-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws

### `DeviceSession.setProtocol(_:port:on:)`

完整签名：`public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`

起止行：L512-L548；访问级别：public。

功能与设计目的：对PIID21掩码单一能力位读改写并验证。

输入参数：cap为能力、port为端口号、on为目标状态。

返回值与错误：async throws；能力位缺失、未认证、读写失败、回读不符均抛错。

实现流程：取cap.bit；urgent计数加一并defer；GET基线；无基线拒绝写；改一位；SET、GET；更新protocolFlags并比较。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：更新protocolFlags及日志。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：绝不以0代替未读到的初值。

算法及性能：GET/SET/GET各一次，timeout4/6/4秒。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setprotocol-port-on-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:).$defer#nested_function#defer

### `DeviceSession.setProtocol(_:port:on:).$defer`

完整签名：`defer`

起止行：L518-L518；访问级别：nested_function（父作用域访问级别：public）。

功能与设计目的：在退出时将urgentControlCount减一。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`；语法位置：defer语句；触发条件：父方法退出；捕获父actor事务状态。

返回值与错误：defer在成功、错误或取消退出时执行递减。

实现流程：defer在成功、错误或取消退出时执行递减。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：释放urgent控制计数。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：协议读改写事务整个执行期间计数有效。

算法及性能：O(1)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setprotocol-port-on-closure-try-await-withtransactionlock-urgent-true-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:).closure@try-await-withtransactionlock-urgent-true#closure#closure()#callsite#try await withTransactionLock(urgent: true)

### `DeviceSession.setProtocol(_:port:on:).closure@try-await-withtransactionlock-urgent-true`

完整签名：`closure()`

起止行：L520-L547；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：锁内读改写PIID21单一能力位并回读。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`；语法位置：`try-await-withtransactionlock-urgent-true`；触发条件：urgent协议事务获锁后执行；捕获值：session/bit/on/port/cap；输入输出和状态变化：输出Void；读改写协议掩码并更新缓存。

返回值与错误：无返回值；命令错误和比较失败传播。

实现流程：锁内读改写PIID21单一能力位并回读。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；命令错误和比较失败传播。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-setcountdown-port-minutes-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setCountdown(port:minutes:)#method#public func setCountdown(port: Int, minutes: Int) async throws

### `DeviceSession.setCountdown(port:minutes:)`

完整签名：`public func setCountdown(port: Int, minutes: Int) async throws`

起止行：L551-L557；访问级别：public。

功能与设计目的：设置或取消端口分钟倒计时。

输入参数：port为1..4；minutes为0..1440。

返回值与错误：async throws；越界或写读错误抛出。

实现流程：校验范围；PIID=8+port写入strict=false；成功更新数组对应项。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。

状态与副作用：更新deviceSettings.countdowns。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：0取消；固件回读可能为剩余时间，不要求等于请求。

算法及性能：一次SET加一次GET。

需求及验证证据：R-09/R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws

### `DeviceSession.writeSetting(piid:value:name:strict:)`

完整签名：`private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`

起止行：L562-L585；访问级别：private。

功能与设计目的：通用设置先SET后GET，按strict选择是否比较值。

输入参数：piid属性号、value写入值、name显示名、strict严格比较开关。

返回值与错误：async throws；未认证、命令/回读失败、严格不符抛MibleError；换代/取消抛CancellationError。

实现流程：urgent计数加并defer；锁内复核会话；SET timeout6；GET timeout4；成功码/UInt值有效后记日志；strict且不等抛错。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：维护urgent计数并记录设置读写。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：strict=false仍要求有效GET，只不比较相等。

算法及性能：两个顺序命令，timeout6秒和4秒。

需求及验证证据：R-08；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-writesetting-piid-value-name-strict-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:).$defer#nested_function#defer

### `DeviceSession.writeSetting(piid:value:name:strict:).$defer`

完整签名：`defer`

起止行：L566-L566；访问级别：nested_function（父作用域访问级别：private）。

功能与设计目的：在退出时将urgentControlCount减一。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`；语法位置：defer语句；触发条件：父方法退出；捕获父actor事务状态。

返回值与错误：defer在成功、错误或取消退出时执行递减。

实现流程：defer在成功、错误或取消退出时执行递减。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：释放urgent控制计数。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：设置事务整个执行期间计数有效。

算法及性能：O(1)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-writesetting-piid-value-name-strict-closure-try-await-withtransactionlock-urgent-true-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:).closure@try-await-withtransactionlock-urgent-true#closure#closure()#callsite#try await withTransactionLock(urgent: true)

### `DeviceSession.writeSetting(piid:value:name:strict:).closure@try-await-withtransactionlock-urgent-true`

完整签名：`closure()`

起止行：L568-L584；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内SET、GET及strict比较。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`；语法位置：`try-await-withtransactionlock-urgent-true`；触发条件：urgent设置事务获锁后执行；捕获值：session/piid/value/name/strict；输入输出和状态变化：输出Void；执行SET/GET，strict时比较。

返回值与错误：无返回值；取消/命令/回读/比较错误传播。

实现流程：锁内SET、GET及strict比较。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.writeSetting(piid:value:name:strict:)#method#private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；取消/命令/回读/比较错误传播。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-startcapture-port-onupdate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool

### `DeviceSession.startCapture(port:onUpdate:)`

完整签名：`public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`

起止行：L592-L603；访问级别：public。

功能与设计目的：启动四口采集Task并提供实时/完成回调。

输入参数：port为1..4；onUpdate为Sendable累计值回调；onFinish为异步结果回调。

返回值与错误：返回Bool；资源、端口或连接条件不满足false，成功启动true。

实现流程：要求captureTask为空、端口有效、session认证且link连接；设置capturePort并创建弱self Task执行runCapture。

调用关系：直接调用者：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。

状态与副作用：持有capturePort与captureTask。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：每个actor同时仅一个采集；Task使用弱self。

算法及性能：启动为O(1)，工作异步执行。

需求及验证证据：R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-startcapture-port-onupdate-closure-capturetask-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:).closure@capturetask-task#closure#closure()#callsite#captureTask = Task

### `DeviceSession.startCapture(port:onUpdate:).closure@capturetask-task`

完整签名：`closure()`

起止行：L599-L601；访问级别：closure（父作用域访问级别：public）。

功能与设计目的：启动runCapture任务。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`；语法位置：`capturetask-task`；触发条件：startCapture验证成功并创建Task后执行；捕获值：weak self/session/port/onUpdate/onFinish；输入输出和状态变化：输出Task<Void,Never>；启动runCapture。

返回值与错误：Task<Void,Never>；self失效不调用actor。

实现流程：启动runCapture任务。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`。直接被调者：未找到直接源码调用点。

状态与副作用：Task<Void,Never>；self失效不调用actor。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-stopcapture-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.stopCapture()#method#public func stopCapture()

### `DeviceSession.stopCapture()`

完整签名：`public func stopCapture()`

起止行：L605-L609；访问级别：public。

功能与设计目的：请求取消当前采集。

输入参数：无参数。

返回值与错误：无返回值。

实现流程：无任务直接返回；否则记录日志并cancel。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：取消标记由runCapture收尾清字段。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：不等待任务完成；stop()会await。

算法及性能：O(1)。

需求及验证证据：R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async

### `DeviceSession.runCapture(session:port:onUpdate:)`

完整签名：`private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`

起止行：L611-L717；访问级别：private。

功能与设计目的：逐秒读取四口并累计结果，依静默/无负载/断连/取消结束。

输入参数：session为协议会话；port为详情端口；onUpdate/onFinish为结果回调。

返回值与错误：async无返回值；单口错误只记日志，结束原因写入结果。

实现流程：建四累加器；检查30秒无读数/负载与连接；每口锁内GET PIID1..4 timeout2；合并snapshot并累计时间/功率；触发snapshot/onUpdate；按绝对1秒时刻sleep且不补采；收尾清任务/端口、构建四结果并await onFinish。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`。

状态与副作用：更新四口快照/累计器，最终回调结果；自身不写文件。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：30秒无数据或有效负载结束；取消标stopped；连接换代终止；合并乘客不当作独立负载。

算法及性能：每轮最多四个串行GET，每个2秒timeout；本地计算O(4)，不追帧。

需求及验证证据：R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-var-accumulators-0-4-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:).closure@var-accumulators-0-4-map#closure#closure()#callsite#var accumulators = (0..<4).map<4).map<4).map

### `DeviceSession.runCapture(session:port:onUpdate:).closure@var-accumulators-0-4-map`

完整签名：`closure()`

起止行：L616-L616；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：为四口初始化CaptureAccumulator。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；语法位置：`var-accumulators-0-4-map`；触发条件：初始化0..<4累计器时逐项执行；捕获值：started；输入输出和状态变化：输出CaptureAccumulator；组成四项数组。

返回值与错误：每项输出一个accumulator。

实现流程：为四口初始化CaptureAccumulator。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。直接被调者：未找到直接源码调用点。

状态与副作用：每项输出一个accumulator。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-let-msg-try-await-withtransactionlock-urgent-false-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:).closure@let-msg-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#let msg = try await withTransactionLock(urgent: false)

### `DeviceSession.runCapture(session:port:onUpdate:).closure@let-msg-try-await-withtransactionlock-urgent-false`

完整签名：`closure()`

起止行：L648-L656；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：锁内检查session/link/cancel并GET端口PIID。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；语法位置：`let-msg-try-await-withtransactionlock-urgent-false`；触发条件：采集循环读取当前端口时执行；捕获值：session/index；输入输出和状态变化：输出当前口MiotMessage?；无效连接时throw CancellationError。

返回值与错误：返回消息；失效抛CancellationError。

实现流程：锁内检查session/link/cancel并GET端口PIID。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。直接被调者：未找到直接源码调用点。

状态与副作用：返回消息；失效抛CancellationError。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-let-results-0-4-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:).closure@let-results-0-4-map#closure#closure(index)#callsite#let results = (0..<4).map<4).map<4).map

### `DeviceSession.runCapture(session:port:onUpdate:).closure@let-results-0-4-map`

完整签名：`closure(index)`

起止行：L711-L714；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：为四个端口组装CaptureResult。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；语法位置：`let-results-0-4-map`；触发条件：采集结束构造四口结果时逐项执行；捕获值：started/ended/accumulators/reason/snapshot.firmware；输入输出和状态变化：输入index；输出CaptureResult；不另改状态。

返回值与错误：输入index，输出CaptureResult。

实现流程：为四个端口组装CaptureResult。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。直接被调者：未找到直接源码调用点。

状态与副作用：输入index，输出CaptureResult。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-log-capture-results-map-0-po-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:).closure@log-capture-results-map-0-po#closure#closure($0)#callsite#log("[capture] 四口结束：\(results.map { "\($0.po

### `DeviceSession.runCapture(session:port:onUpdate:).closure@log-capture-results-map-0-po`

完整签名：`closure($0)`

起止行：L715-L715；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：将结果转换为日志端口名/样本/Wh文本。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；语法位置：`log-capture-results-map-0-po`；触发条件：记录采集完成日志时逐项执行；捕获值：results/reason；输入输出和状态变化：输入CaptureResult；输出日志片段String。

返回值与错误：输入结果，输出String。

实现流程：将结果转换为日志端口名/样本/Wh文本。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。直接被调者：未找到直接源码调用点。

状态与副作用：输入结果，输出String。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T

### `DeviceSession.withTransactionLock`

完整签名：`private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`

起止行：L721-L756；访问级别：private。

功能与设计目的：串行化跨await的MIoT事务，urgent队列先于后台队列。

输入参数：urgent优先级；startBefore可选最晚获锁时间；body为异步throwing闭包。

返回值与错误：返回body泛型值；传播body错误、取消和deadline超时。

实现流程：可选deadline期间每25ms等锁；创建UUID；取消handler+checked continuation；空闲即占锁，否则入urgent/background；获锁后defer放行下一项；检查取消再执行body。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：维护transactionBusy及两类队列；锁覆盖整个异步body。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：取消等待项以Task投递actor；deadline先约束获锁，SET另传writeDeadline。

算法及性能：队列查找/移除O(n)，事务串行。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-closure-try-await-withtaskcancellationhandler-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler

### `DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler`

完整签名：`closure()`

起止行：L731-L747；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：把continuation等待封装到任务取消处理器。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；语法位置：`try-await-withtaskcancellationhandler`；触发条件：withTransactionLock等待事务时执行operation；捕获值：id/urgent/self；输入输出和状态变化：执行continuation operation；Task取消触发onCancel。

返回值与错误：operation等待锁；取消进入onCancel。

实现流程：把continuation等待封装到任务取消处理器。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`。直接被调者：未找到直接源码调用点。

状态与副作用：operation等待锁；取消进入onCancel。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-closure-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation

### `DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation`

完整签名：`closure(cont)`

起止行：L732-L746；访问级别：closure（父作用域访问级别：internal）。

功能与设计目的：检查取消后立即占锁或加入相应等待队列。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler`；语法位置：`try-await-withcheckedthrowingcontinuation`；触发条件：cancellation handler开始运行时安装continuation；捕获值：id/urgent/continuation/actor状态；输入输出和状态变化：输入checked continuation；输出Void或CancellationError，并更新busy/队列。

返回值与错误：恢复Void或CancellationError；更新busy/队列。

实现流程：检查取消后立即占锁或加入相应等待队列。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler`。直接被调者：未找到直接源码调用点。

状态与副作用：恢复Void或CancellationError；更新busy/队列。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-closure-oncancel-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel#closure#closure()#callsite#} onCancel:

### `DeviceSession.withTransactionLock.closure@oncancel`

完整签名：`closure()`

起止行：L747-L749；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：取消时创建actor Task移除waiter。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；语法位置：`oncancel`；触发条件：Task取消时由onCancel调用；捕获值：self/id；输入输出和状态变化：输入为空；输出Void；创建清理Task。

返回值与错误：无返回值；调cancelTransactionWaiter。

实现流程：取消时创建actor Task移除waiter。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值；调cancelTransactionWaiter。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-closure-oncancel-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel.closure@task#closure#closure()#callsite#Task

### `DeviceSession.withTransactionLock.closure@oncancel.closure@task`

完整签名：`closure()`

起止行：L748-L748；访问级别：closure（父作用域访问级别：internal）。

功能与设计目的：在actor上移除队列项并恢复continuation。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel#closure#closure()#callsite#} onCancel:`；语法位置：`task`；触发条件：onCancel创建Task后执行；捕获值：self/id；输入输出和状态变化：输入为空；输出Void；删除等待项并恢复取消。

返回值与错误：无返回值。

实现流程：在actor上移除队列项并恢复continuation。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel#closure#closure()#callsite#} onCancel:`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel#closure#closure()#callsite#} onCancel:`。直接被调者：未找到直接源码调用点。

状态与副作用：无返回值。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-withtransactionlock-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.$defer#nested_function#defer

### `DeviceSession.withTransactionLock.$defer`

完整签名：`defer`

起止行：L751-L753；访问级别：nested_function（父作用域访问级别：private）。

功能与设计目的：事务闭包结束后调用resumeNextTransactionWaiter释放串行锁。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；语法位置：defer语句；触发条件：父方法退出；捕获父actor事务状态。

返回值与错误：defer执行resumeNextTransactionWaiter()，无返回值。

实现流程：defer执行resumeNextTransactionWaiter()，无返回值。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock#method#private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`。直接被调者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.$defer#nested_function#defer`。

状态与副作用：body成功或抛错退出时均放行下一项或清除busy。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：保证事务锁不会因body错误而一直占用。

算法及性能：优先队列查首并恢复，Array移首O(n)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-canceltransactionwaiter-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)

### `DeviceSession.cancelTransactionWaiter(_:)`

完整签名：`private func cancelTransactionWaiter(_ id: UUID)`

起止行：L758-L764；访问级别：private。

功能与设计目的：从urgent或background队列移除目标UUID并恢复取消。

输入参数：id为waiter UUID。

返回值与错误：无返回值。

实现流程：先查urgent；未命中再查background；命中则移除并resume CancellationError。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.closure@oncancel.closure@task#closure#closure()#callsite#Task`。直接被调者：未找到直接源码调用点。

状态与副作用：释放等待continuation。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：仅处理尚未获锁的waiter。

算法及性能：firstIndex/remove O(n)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-canceltransactionwaiter-closure-if-let-index-urgentwaiters-firstindex-where-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:).closure@if-let-index-urgentwaiters-firstindex-where#closure#closure($0)#callsite#if let index = urgentWaiters.firstIndex(where:

### `DeviceSession.cancelTransactionWaiter(_:).closure@if-let-index-urgentwaiters-firstindex-where`

完整签名：`closure($0)`

起止行：L759-L759；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：在线性扫描urgentWaiters中匹配UUID。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`；语法位置：`if-let-index-urgentwaiters-firstindex-where`；触发条件：检查urgentWaiters时每项执行；捕获值：目标UUID id；输入输出和状态变化：输入TransactionWaiter；输出Bool。

返回值与错误：输入waiter，返回Bool。

实现流程：在线性扫描urgentWaiters中匹配UUID。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`。直接被调者：未找到直接源码调用点。

状态与副作用：输入waiter，返回Bool。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-canceltransactionwaiter-closure-else-if-let-index-backgroundwaiters-firstindex-where-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:).closure@else-if-let-index-backgroundwaiters-firstindex-where#closure#closure($0)#callsite#} else if let index = backgroundWaiters.firstIndex(where:

### `DeviceSession.cancelTransactionWaiter(_:).closure@else-if-let-index-backgroundwaiters-firstindex-where`

完整签名：`closure($0)`

起止行：L761-L761；访问级别：closure（父作用域访问级别：private）。

功能与设计目的：urgent未命中时扫描backgroundWaiters。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`；语法位置：`else-if-let-index-backgroundwaiters-firstindex-where`；触发条件：urgent未命中后检查backgroundWaiters；捕获值：目标UUID id；输入输出和状态变化：输入TransactionWaiter；输出Bool。

返回值与错误：输入waiter，返回Bool。

实现流程：urgent未命中时扫描backgroundWaiters。

调用关系：父实现体 Symbol_ID：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`；直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.cancelTransactionWaiter(_:)#method#private func cancelTransactionWaiter(_ id: UUID)`。直接被调者：未找到直接源码调用点。

状态与副作用：输入waiter，返回Bool。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：受父实现体的会话身份、任务取消和urgent队列状态约束。

算法及性能：成本由闭包内命令/回调决定；不新增持久缓存。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到覆盖此局部闭包/嵌套体的独立测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-resumenexttransactionwaiter-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.resumeNextTransactionWaiter()#method#private func resumeNextTransactionWaiter()

### `DeviceSession.resumeNextTransactionWaiter()`

完整签名：`private func resumeNextTransactionWaiter()`

起止行：L766-L776；访问级别：private。

功能与设计目的：优先恢复urgent FIFO队首，否则恢复后台队首。

输入参数：无参数。

返回值与错误：无返回值。

实现流程：urgent非空则置busy并移首恢复；否则background同样处理；都空则busy=false。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.withTransactionLock.$defer#nested_function#defer`。直接被调者：未找到直接源码调用点。

状态与副作用：更新busy并恢复一个continuation。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：urgent优先；队内FIFO。

算法及性能：Array移首O(n)。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-publish-status-connected-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.publish(status:connected:error:)#method#private func publish(status: String, connected: Bool, error: String?)

### `DeviceSession.publish(status:connected:error:)`

完整签名：`private func publish(status: String, connected: Bool, error: String?)`

起止行：L778-L791；访问级别：private。

功能与设计目的：更新连接状态快照并通知上层。

输入参数：status文本、connected连接标志、error可选文本。

返回值与错误：无返回值。

实现流程：复制snapshot并更新状态；断开时四口hasData=false/idle=true；保存并回调。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：替换snapshot并同步调用onSnapshot。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：断开会清端口数据有效标记。

算法及性能：四口固定遍历O(1)。

需求及验证证据：R-03/R-05；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-backoffseconds-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.backoffSeconds(_:error:)#method#private func backoffSeconds(_ failures: Int, error: Error) -> TimeInterval

### `DeviceSession.backoffSeconds(_:error:)`

完整签名：`private func backoffSeconds(_ failures: Int, error: Error) -> TimeInterval`

起止行：L793-L802；访问级别：private。

功能与设计目的：按认证失败与其他错误计算指数退避。

输入参数：failures为连续失败数；error为当前错误。

返回值与错误：返回TimeInterval。

实现流程：仅MibleError.authentication分类为认证；指数max(failures-1,0)，分别封顶4/2；乘基数5/2秒。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`。直接被调者：未找到直接源码调用点。

状态与副作用：不写状态。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：认证最大80秒；其他错误最大8秒。

算法及性能：O(1)。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-log-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.log(_:)#method#private func log(_ s: String)

### `DeviceSession.log(_:)`

完整签名：`private func log(_ s: String)`

起止行：L804-L804；访问级别：private。

功能与设计目的：把文本传给onLog。

输入参数：s为日志文本。

返回值与错误：无返回值。

实现流程：调用onLog?(s)。

调用关系：直接调用者：未找到直接源码调用点。直接被调者：未找到直接源码调用点。

状态与副作用：触发上层日志handler。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：handler为nil时无动作。

算法及性能：O(1)转发。

需求及验证证据：R-03/R-05/R-06/R-08/R-11；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。

<a id="sym-devicesession-devicesession-humanize-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.humanize(_:)#method#private func humanize(_ error: Error) -> String

### `DeviceSession.humanize(_:)`

完整签名：`private func humanize(_ error: Error) -> String`

起止行：L806-L810；访问级别：private。

功能与设计目的：选择链路错误、MIoT错误或localizedDescription作为显示文本。

输入参数：error为Error。

返回值与错误：返回String。

实现流程：依次尝试CBLinkError、MibleError类型转换，否则返回localizedDescription。

调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`。直接被调者：未找到直接源码调用点。

状态与副作用：只生成显示文本。

并发及生命周期：DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

边界条件：按实际动态类型分支。

算法及性能：O(1)类型判断，字符串生成随长度。

需求及验证证据：R-03；未找到直接覆盖本实现体状态变化的 DeviceSession 测试；本轮未执行测试。
