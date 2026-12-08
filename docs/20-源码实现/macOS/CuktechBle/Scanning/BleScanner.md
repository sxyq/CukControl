# BleScanner.swift

source_revision: 5ce95d67116dd8ab943c62da124c6caaa9387a89



源码：src/macos/Sources/CuktechBle/Scanning/BleScanner.swift。

## 类型与存储属性

`BleFoundDevice` 是 `Sendable`、`Identifiable`、`Equatable` 值类型。公开只读字段为 `mac: [UInt8]`（广播地址）、`name: String`（本地名/外设名）、`rssi: Int`（信号强度）、`productId: UInt16`（产品号）；`macString`、`id`、`productIdHex`、`isCuktechCharger` 是计算属性。

`BleScanner` 是 `NSObject`、`@unchecked Sendable` 非 actor 引用类型。存储字段如下：

| 字段 | 访问级别/类型 | 实际用途与释放时机 |
| --- | --- | --- |
| `serviceUUID` | `private static let CBUUID` | 固定扫描 FE95 服务。 |
| `queue`、`lock` | `private let DispatchQueue`、`NSLock` | 串行承载 CoreBluetooth delegate；保护共享状态。 |
| `central` | `private var CBCentralManager!` | 当前 Scanner 持有的系统中心管理器。 |
| `managerState` | `private var CBManagerState` | 最近一次 central 状态回调值。 |
| `devices` | `private var [String: BleFoundDevice]` | 以 MAC 字符串去重保存扫描结果；每次 scan 开始时清空。 |
| `continuation` | `private var CheckedContinuation<[BleFoundDevice], Error>?` | 唯一等待中的 scan 调用；finish 后取出并恢复。 |
| `finished` | `private var Bool` | 阻止同一轮扫描重复完成。 |
| `updateHandler` | `private var (@Sendable ([BleFoundDevice]) -> Void)?` | 每次发现后回调列表；finish 时清除。 |

## 按 CSV 行记录的实现体

CSV 的 symbol_id 和 doc_anchor 原样复制；行段与签名取同一行。关系仅记录本源码可确定的调用，未确认项写未知。

<a id="sym-blescanner-blefounddevice-macstring-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.macString#getter#public var macString: String { get }
完整签名：public var macString: String { get }
起止行/访问级别：L14-L16 / public
功能与设计目的：按 MAC 字节 map 为两位大写十六进制，以冒号连接；输出字符串。
输入参数：无显式参数。
返回值与错误：返回String；不抛错。
实现流程：按 MAC 字节 map 为两位大写十六进制，以冒号连接；输出字符串。
调用关系：直接调用者：未知；本文件未发现可确认的直接调用点。
状态与副作用：读取mac，不写状态。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：无长度校验；输入由构造方提供。
算法及性能：六字节转换O(6)，输出空间O(6)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blefounddevice-macstring-closure-mac-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.macString.closure@mac-map#closure#closure($0)#callsite#mac.map
完整签名：closure($0)
起止行/访问级别：L15-L15 / closure（父实现体访问级别：public）
功能与设计目的：将当前MAC byte格式化为两位大写十六进制，作为冒号分隔地址的一段。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.macString#getter#public var macString: String { get }`；语法位置/触发条件：mac.map对当前MAC byte触发；捕获值：mac数组元素$0；输入输出与状态变化：输入UInt8；输出String；不改状态。
返回值与错误：输入UInt8，输出String；不抛错。
实现流程：map 对当前 MAC byte 调用格式化表达式。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.macString#getter#public var macString: String { get }`；触发来源：mac.map对当前MAC byte触发。
状态与副作用：读取当前mac byte，无状态写入。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：每次调用处理一个MAC byte。
算法及性能：单byte格式化O(1)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blefounddevice-id-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.id#getter#public var id: String { get }
完整签名：public var id: String { get }
起止行/访问级别：L18-L18 / public
功能与设计目的：转发 macString，作为 Identifiable ID 和 devices 字典键。
输入参数：无显式参数。
返回值与错误：返回String；不抛错。
实现流程：转发 macString，作为 Identifiable ID 和 devices 字典键。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.macString#getter#public var macString: String { get }`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：读取macString，无状态写入。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：标识由macString决定。
算法及性能：经macString格式化，O(6)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blefounddevice-productidhex-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.productIdHex#getter#public var productIdHex: String { get }
完整签名：public var productIdHex: String { get }
起止行/访问级别：L20-L20 / public
功能与设计目的：以 0x%04X 格式格式化 UInt16 产品号。
输入参数：无显式参数。
返回值与错误：返回String；不抛错。
实现流程：以 0x%04X 格式格式化 UInt16 产品号。
调用关系：直接调用者：未知；本文件未发现可确认的直接调用点。
状态与副作用：读取productId，无状态写入。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：固定四位十六进制表示。
算法及性能：固定宽度格式化O(1)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blefounddevice-iscuktechcharger-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.isCuktechCharger#getter#public var isCuktechCharger: Bool { get }
完整签名：public var isCuktechCharger: Bool { get }
起止行/访问级别：L23-L23 / public
功能与设计目的：比较 productId 与 XiaomiClient.targetProductID；扫描不调用此 getter。
输入参数：无显式参数。
返回值与错误：返回Bool；不抛错。
实现流程：比较 productId 与 XiaomiClient.targetProductID；扫描不调用此 getter。
调用关系：直接调用者：未知；本文件未发现可确认的直接调用点。
状态与副作用：读取productId与产品常量，无状态写入。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：只判断目标产品号0x660E；不据此过滤扫描。
算法及性能：O(1)比较。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blefounddevice-init-mac-name-rssi-productid-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.init(mac:name:rssi:productId:)#initializer#public init(mac: [UInt8], name: String, rssi: Int, productId: UInt16)
完整签名：public init(mac: [UInt8], name: String, rssi: Int, productId: UInt16)
起止行/访问级别：L25-L30 / public
功能与设计目的：按源码顺序赋值 mac、name、rssi、productId。
输入参数：mac: [UInt8], name: String, rssi: Int, productId: UInt16
返回值与错误：初始化值类型；不抛错。
实现流程：按源码顺序赋值 mac、name、rssi、productId。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)#method#public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：初始化mac/name/rssi/productId四个值字段。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：初始化器不验证MAC长度或字段范围。
算法及性能：四字段赋值O(1)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-init-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.init()#initializer#public override init()
完整签名：public override init()
起止行/访问级别：L48-L52 / public
功能与设计目的：super.init 后创建 CBCentralManager(delegate:self, queue:queue, ShowPowerAlert=true)。
输入参数：无显式参数。
返回值与错误：初始化Scanner；不抛错。
实现流程：super.init 后创建 CBCentralManager(delegate:self, queue:queue, ShowPowerAlert=true)。
调用关系：直接调用者：`src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：创建并持有CBCentralManager。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：需要系统提供CoreBluetooth及后续蓝牙授权。
算法及性能：每实例一个manager和串行queue。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]
完整签名：public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]
起止行/访问级别：L56-L103 / public
功能与设计目的：扫描FE95广播并按MAC去重，扫描期实时回调设备列表，结束后按RSSI降序返回。
输入参数：timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil
返回值与错误：async返回[BleFoundDevice]；蓝牙不可用抛CBLinkError，取消抛CancellationError。
实现流程：等待poweredOn；检查取消；清空缓存并安装updateHandler；开始允许重复广播的FE95扫描；用checked continuation等待；超时或取消调用finish；返回排序快照。
调用关系：直接调用者：`src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.startScan()#method#func startScan()`。直接被调者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.waitUntilPoweredOn()#method#private func waitUntilPoweredOn() async throws`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.finish(error:)#method#private func finish(error: Error? = nil)`。
状态与副作用：清空devices、重置finished并安装continuation/updateHandler；开始和停止扫描；完成后释放等待者。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：蓝牙ready最多5秒；timeout由参数给出；单槽continuation且timeout闭包无扫描代次。
算法及性能：n项排序O(n log n)，存储O(n)；持续时间由timeout决定。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-try-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@try-lock-withlock#closure#closure()#callsite#try lock.withLock
完整签名：closure()
起止行/访问级别：L61-L66 / closure（父实现体访问级别：public）
功能与设计目的：在锁内清除设备缓存并安装本轮更新回调。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；语法位置/触发条件：scan通过蓝牙就绪检查后初始化状态；捕获值：self与onUpdate；输入输出与状态变化：Task.checkCancellation后返回Void；重置devices/finished/updateHandler。
返回值与错误：返回Void；Task取消可抛CancellationError。
实现流程：在 NSLock.withLock 中重置本轮扫描字段并检查 Task 取消。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；触发来源：scan通过蓝牙就绪检查后初始化状态。
状态与副作用：清devices并写finished=false/updateHandler。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：取消时检查Task.isCancelled并传播CancellationError。
算法及性能：状态重置O(n)于清空字典。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler#closure#closure()#callsite#let result = try await withTaskCancellationHandler
完整签名：closure()
起止行/访问级别：L71-L98 / closure（父实现体访问级别：public）
功能与设计目的：等待扫描continuation并注册任务取消时的完成路径。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；语法位置/触发条件：扫描等待体开始后执行，cancel时调用onCancel；捕获值：self与timeout；输入输出与状态变化：返回设备数组；continuation错误和取消向外传播。
返回值与错误：返回设备数组；透传continuation错误和取消。
实现流程：运行 checked continuation 等待体；返回值由 continuation 提供。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；触发来源：扫描等待体开始后执行，cancel时调用onCancel。
状态与副作用：等待continuation并绑定取消结束动作。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：completion由finish一次性恢复；调用方取消后再检查Task状态。
算法及性能：一个continuation与一个timeout任务。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation
完整签名：closure(cont)
起止行/访问级别：L72-L97 / closure（父实现体访问级别：internal）
功能与设计目的：保存continuation，读取状态并选择立即恢复或安排timeout。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler#closure#closure()#callsite#let result = try await withTaskCancellationHandler`；语法位置/触发条件：cancellation handler执行operation时调用；捕获值：self、timeout、checked continuation cont；输入输出与状态变化：输入cont；返回Void；保存continuation或恢复设备快照/蓝牙状态错误。
返回值与错误：返回Void；通过continuation恢复结果或错误。
实现流程：运行 checked continuation 等待体；返回值由 continuation 提供。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler#closure#closure()#callsite#let result = try await withTaskCancellationHandler`；触发来源：cancellation handler执行operation时调用。
状态与副作用：可能保存/清理continuation、停止扫描并恢复结果。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：仅managerState为poweredOn且未finished时安装continuation。
算法及性能：快照排序O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-queue-asyncafter-deadline-now-timeout-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation.closure@queue-asyncafter-deadline-now-timeout#closure#closure()#callsite#queue.asyncAfter(deadline: .now() + timeout)
完整签名：closure()
起止行/访问级别：L94-L96 / closure（父实现体访问级别：internal）
功能与设计目的：timeout到期后调用finish结束扫描。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation`；语法位置/触发条件：串行queue上的timeout deadline到期时调用；捕获值：weak self；输入输出与状态变化：返回Void；调用finish停止扫描并恢复continuation。
返回值与错误：返回Void；调用finish。
实现流程：运行 checked continuation 等待体；返回值由 continuation 提供。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation`；触发来源：串行queue上的timeout deadline到期时调用。
状态与副作用：timeout时finish并恢复当前等待者。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：旧timeout无generation token，可能结束后续扫描。
算法及性能：finish排序当前n项，O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-oncancel-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:).closure@oncancel#closure#closure()#callsite#} onCancel:
完整签名：closure()
起止行/访问级别：L98-L100 / closure（父实现体访问级别：public）
功能与设计目的：任务取消时调用finish结束扫描。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；语法位置/触发条件：Swift任务取消处理器触发onCancel；捕获值：self；输入输出与状态变化：返回Void；调用finish停止扫描。
返回值与错误：返回Void；调用finish。
实现流程：Task 取消时调用 finish。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`；触发来源：Swift任务取消处理器触发onCancel。
状态与副作用：取消时finish并恢复等待者。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：finish对finished状态幂等。
算法及性能：finish排序当前n项，O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-stop-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.stop()#method#public func stop()
完整签名：public func stop()
起止行/访问级别：L106-L108 / public
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：无显式参数。
返回值与错误：无返回值；不抛错。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.stopScan()#method#private func stopScan()`。直接被调者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.finish(error:)#method#private func finish(error: Error? = nil)`。
状态与副作用：调用finish停止扫描并完成等待者。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：无活跃continuation时finish直接返回。
算法及性能：finish排序当前n项，O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-waituntilpoweredon-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.waitUntilPoweredOn()#method#private func waitUntilPoweredOn() async throws
完整签名：private func waitUntilPoweredOn() async throws
起止行/访问级别：L112-L133 / private
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：无显式参数。
返回值与错误：async throws Void；状态错误抛CBLinkError，Task.sleep取消抛CancellationError。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`。直接被调者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.readState()#method#private func readState() -> CBManagerState`。
状态与副作用：只读取managerState和CoreBluetooth.authorization。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：poweredOff/unauthorized/unsupported立即抛错；unknown/resetting等至5秒期限。
算法及性能：最多约50次状态读取，100ms步进。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-readstate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.readState()#method#private func readState() -> CBManagerState
完整签名：private func readState() -> CBManagerState
起止行/访问级别：L135-L138 / private
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：无显式参数。
返回值与错误：返回CBManagerState；不抛错。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.waitUntilPoweredOn()#method#private func waitUntilPoweredOn() async throws`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：只读managerState，并在返回前解锁。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：读取最近一次central delegate状态。
算法及性能：O(1)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-readstate-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.readState().$defer#nested_function#lock.lock(); defer
完整签名：lock.lock(); defer
起止行/访问级别：L136-L136 / nested_function（父实现体访问级别：private）
功能与设计目的：确保readState离开NSLock临界区时解锁。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.readState()#method#private func readState() -> CBManagerState`；语法位置/触发条件：managerState读取后、readState作用域退出时；捕获值：NSLock lock；输入输出与状态变化：无输入/输出；执行unlock释放锁。
返回值与错误：无返回值；释放NSLock。
实现流程：defer 动作：在函数返回时释放 NSLock。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.readState()#method#private func readState() -> CBManagerState`；触发来源：managerState读取后、readState作用域退出时。
状态与副作用：释放NSLock。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：在readState临界区退出时执行。
算法及性能：O(1)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-sorteddevices-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]
完整签名：private func sortedDevices() -> [BleFoundDevice]
起止行/访问级别：L140-L142 / private
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：无显式参数。
返回值与错误：返回[BleFoundDevice]；不抛错。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scan(timeout:onUpdate:)#method#public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.finish(error:)#method#private func finish(error: Error? = nil)`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：读取devices字典值并新建排序数组。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：同RSSI设备次序未规定。
算法及性能：n项排序O(n log n)，空间O(n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-sorteddevices-closure-devices-values-sorted-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices().closure@devices-values-sorted#closure#closure($0, $1)#callsite#devices.values.sorted
完整签名：closure($0, $1)
起止行/访问级别：L141-L141 / closure（父实现体访问级别：private）
功能与设计目的：比较两个RSSI值，决定排序先后。

输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]`；语法位置/触发条件：sorted调用比较器时逐对触发；捕获值：输入两台BleFoundDevice：$0/$1；输入输出与状态变化：返回Bool；比较RSSI大小。
返回值与错误：返回Bool；不抛错。
实现流程：比较两条 RSSI，较强者在前。
调用关系：父实现体及直接调用者Symbol_ID：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]`；触发来源：sorted调用比较器时逐对触发。
状态与副作用：比较RSSI，不改状态。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：相同RSSI返回false；不定义稳定顺序。
算法及性能：O(1)比较；排序整体O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-finish-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.finish(error:)#method#private func finish(error: Error? = nil)
完整签名：private func finish(error: Error? = nil)
起止行/访问级别：L144-L156 / private
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：error: Error? = nil
返回值与错误：无返回值；传入错误经continuation交给scan。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.stop()#method#public func stop()`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)`。直接被调者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]`。
状态与副作用：写finished、清continuation/updateHandler、停止扫描并恢复值或错误。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：finished为true时忽略后续调用。
算法及性能：按设备数n排序O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-scanerror-for-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scanError(for:)#method#private static func scanError(for state: CBManagerState) -> CBLinkError
完整签名：private static func scanError(for state: CBManagerState) -> CBLinkError
起止行/访问级别：L158-L165 / private
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：for state: CBManagerState
返回值与错误：返回CBLinkError；不抛错。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.waitUntilPoweredOn()#method#private func waitUntilPoweredOn() async throws`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)`。直接被调者：当前源码中未找到直接调用点。
状态与副作用：只根据state构造错误值。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：poweredOn以外状态由default映射通用变化错误。
算法及性能：O(1)状态映射。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanagerdidupdatestate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)
完整签名：public func centralManagerDidUpdateState(_ central: CBCentralManager)
起止行/访问级别：L169-L177 / public
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：_ central: CBCentralManager
返回值与错误：无返回值；必要时结束扫描。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：框架动态调用：CoreBluetooth CBCentralManagerDelegate。直接被调者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.scanError(for:)#method#private static func scanError(for state: CBManagerState) -> CBLinkError`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.finish(error:)#method#private func finish(error: Error? = nil)`。
状态与副作用：写managerState；必要时finish并通知等待者。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：无活跃扫描时只写managerState。
算法及性能：O(1)状态更新，不含系统回调调度。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

<a id="sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)#method#public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)
完整签名：public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)
起止行/访问级别：L179-L197 / public
功能与设计目的：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
输入参数：_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber
返回值与错误：无返回值；广告不含有效FE95时忽略。
实现流程：源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
调用关系：直接调用者：框架动态调用：CoreBluetooth CBCentralManagerDelegate。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.parse(serviceData:)#method#public static func parse(serviceData: Data) -> MiBeaconAdvertisement?`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.init(mac:name:rssi:productId:)#initializer#public init(mac: [UInt8], name: String, rssi: Int, productId: UInt16)`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.id#getter#public var id: String { get }`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.sortedDevices()#method#private func sortedDevices() -> [BleFoundDevice]`。
状态与副作用：按MAC写devices；复制handler/列表快照并在解锁后回调。
并发及生命周期：CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
边界条件：只读FE95 serviceData；不按产品号筛设备；缺name时保存空串。
算法及性能：解析payload O(m)，更新字典平均O(1)，列表排序O(n log n)。
需求及验证证据：R-02/R-03；现存 MiBeaconAdvertisementTests 只覆盖共享广播解析，不覆盖 BleScanner 的扫描状态、列表更新、取消或超时；未找到扫描测试；未执行测试。

