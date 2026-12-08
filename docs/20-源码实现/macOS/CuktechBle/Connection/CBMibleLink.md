# CBMibleLink.swift

source_revision: 5ce95d67116dd8ab943c62da124c6caaa9387a89



源码：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift。条件编译：canImport(CoreBluetooth)。

## 生命周期与协议关系

CBMibleLink 维护一个 CBCentralManager 与一个 active peripheral。connect 先清理残留连接并递增 connectionGeneration，等待蓝牙状态；按 preferredIdentifier 接管系统现存连接，未命中时扫描 FE95 并由 MiBeacon payload MAC 匹配目标。finishConnect 依次 connect、discover FE95 service、discover characteristics。UUID 0004 用于固件读取，MibleChannel 五个 UUID 映射为协议通道。

DeviceSession.connectOnce 在 GATT 就绪后调用 readFirmware，再创建 MibleSession。MibleSession.authenticate 依序订阅 cmdRecv/cmdSend/deviceInfo/authData，再执行认证交换并订阅 authCtrl；认证通过后建立/排空命令通道。CBMibleLink.onNotification 将当前代次活跃特征值同步转交 MibleSession.handleNotification。DeviceSession.stop/dropConnection 清理 notification callback 并调用 shutdown；重连保留同一个 Link 与 CBCentralManager。

串行 delegate queue 只约束系统 callback；public async 方法不统一 dispatch 到该 queue。NSLock 保护状态。connectionGeneration 与 peripheral/characteristic 对象身份一同过滤迟到回调。connect 超时：蓝牙就绪 30s、连接 15s、services 10s、characteristics 10s、旧连接清理 3s；订阅/取消订阅 5s；带响应写每 chunk 4s，无响应写每 chunk 睡 20ms。

## 类型与存储属性

### MiBeaconAdvertisement

| 属性 | 访问级别/类型 | 实际用途 |
| --- | --- | --- |
| `mac` | `public let [UInt8]` | 保存反转后的六字节设备地址。 |
| `productId` | `public let UInt16` | 保存广播中的小端产品号。 |
| `frameCounter` | `public let UInt8` | 保存广播帧计数。 |
| `macString` | `public` 计算属性 | 格式化 `mac`；实现体见索引条目。 |

### CBLinkError

六个 case 分别携带 `String`：`bluetoothUnavailable`、`deviceNotFound`、`timeout`、`connectFailed`、`characteristicMissing`、`writeFailed`。`description` 按 case 前缀化为中文错误文本，具体 getter 见索引条目。

### CBMibleLink

| 属性/字段 | 访问级别/类型 | 实际用途与生命周期 |
| --- | --- | --- |
| `serviceUUID` | `private static let CBUUID` | 固定 FE95 服务 UUID。 |
| `notificationHandler`、`disconnectHandler`、`logHandler`、`peripheralIdentifiedHandler` | `private var`，各为可选闭包 | 保存通知、断连、日志和已识别外设回调；由对应公开计算属性在 NSLock 下读写。 |
| `onNotification`、`onDisconnect`、`onLog`、`onPeripheralIdentified` | `public` 计算属性 | 公开回调入口；getter/setter 与内部闭包均逐项索引。 |
| `preferred` / `preferredIdentifier` | `private var UUID?` / `public` 计算属性 | 保存上次识别的 peripheral UUID；连接成功后由上层记住，重连时尝试接管系统已连接外设。 |
| `lock`、`queue` | `private let NSLock`、`DispatchQueue` | 保护共享字段；串行 queue 仅承载 CoreBluetooth delegate 回调。 |
| `central` | `private var CBCentralManager!` | 此 link 实例唯一的 central manager，跨重连复用。 |
| `peripheral`、`service`、`chars` | `CBPeripheral?`、`CBService?`、`[MibleChannel: CBCharacteristic]` | 当前连接对象、FE95 服务及协议通道特征；断连/代次切换时清理。 |
| `centralState`、`found`、`connected` | `CBManagerState`、`CBPeripheral?`、`Bool` | 蓝牙状态、广播命中对象和连接状态。 |
| `connectionGeneration`、`pendingConnectGeneration`、`connectFailure` | `UInt64`、`UInt64?`、`String?` | 区分新旧连接请求，记录等待中的连接代次和连接失败原因。 |
| `servicesDiscovered`、`pendingServicesGeneration` | `Bool`、`UInt64?` | 标记当前代次服务发现完成及其待处理代次。 |
| `charsDiscovered`、`pendingCharacteristicsGeneration` | `Bool`、`UInt64?` | 标记当前代次特征发现完成及其待处理代次。 |
| `notifyState`、`notifyErrors`、`activeNotify`、`pendingNotify` | 通道 keyed 字典 | 分别保存通知状态/错误、当前有效订阅和等待中的订阅回调；断连或代次变更时清理。 |
| `writeDone`、`writeErrors`、`pendingWriteGeneration`、`pendingWriteCharacteristic` | 计数、错误数组、可选代次/特征 | 配对带响应写回调与当前分块写请求；写回完成或失败后清除 pending 标识。 |
| `targetMAC` | `[UInt8]` | 保存当前 connect 请求的目标地址，供 FE95 广播匹配。 |
| `firmwareChar`、`firmwareValue`、`firmwareDone`、`firmwareGeneration` | 可选特征、可选字节数组、Bool、可选代次 | 管理 UUID 0004 固件读取及其异步完成标志；代次变更时清理。 |

回调 setter、显式实现体、闭包和源码中的 `defer` 行均按当前 CSV 的 `Symbol_ID` 与 `doc_anchor` 独立记录。

## 当前索引条目

<a id="sym-cbmiblelink-mibeaconadvertisement-macstring-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.macString#getter#public var macString: String { get }
完整签名：public var macString: String { get }
起止行/访问级别：L14-L16 / public
功能与设计目的：遍历 MAC 字节，转成 %02X 后冒号连接。
输入参数：无显式参数。
返回值与错误：返回String；不抛错。
实现流程：遍历 MAC 字节，转成 %02X 后冒号连接。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-02/R-03；现存MiBeaconAdvertisementTests.testParsesBarePayload、testParsesPayloadWithServiceUUIDPrefix、testRejectsWhenMacBitIsClear、testRejectsTruncatedPayload验证裸/带前缀数据、MAC位及短数据；本轮未执行测试。

<a id="sym-cbmiblelink-mibeaconadvertisement-macstring-closure-mac-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.macString.closure@mac-map#closure#closure($0)#callsite#mac.map
完整签名：closure($0)
起止行/访问级别：L15-L15 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.macString#getter#public var macString: String { get }；语法位置：MiBeaconAdvertisement.macString.closure@mac-map；触发条件由调用点决定；输入：$0；状态变化：将输入元素映射为格式化值。
功能与设计目的：将输入元素映射为格式化值。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.macString#getter#public var macString: String { get }`；调用点语义：`mac-map`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：String。
返回值与错误：闭包返回String；错误按父方法传播。
实现流程：将输入元素映射为格式化值。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.macString#getter#public var macString: String { get }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-02/R-03；现存MiBeaconAdvertisementTests.testParsesBarePayload、testParsesPayloadWithServiceUUIDPrefix、testRejectsWhenMacBitIsClear、testRejectsTruncatedPayload验证裸/带前缀数据、MAC位及短数据；本轮未执行测试。

<a id="sym-cbmiblelink-mibeaconadvertisement-parse-servicedata-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.parse(serviceData:)#method#public static func parse(serviceData: Data) -> MiBeaconAdvertisement?
完整签名：public static func parse(serviceData: Data) -> MiBeaconAdvertisement?
起止行/访问级别：L21-L36 / public
功能与设计目的：解析FE95服务数据；兼容可选95 FE前缀，要求至少11字节及帧控制bit4，按小端取productId/counter并反转MAC。
输入参数：serviceData: Data
返回值与错误：MiBeaconAdvertisement?；长度或MAC标志不符返回nil；不抛错。
实现流程：解析FE95服务数据；兼容可选95 FE前缀，要求至少11字节及帧控制bit4，按小端取productId/counter并反转MAC。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：if b.count >= 2 && b[0] == 0x95 && b[1] == 0xFE {；guard b.count >= 11 else { return nil }；guard (frameCtrl >> 4) & 1 == 1 else { return nil }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-02/R-03；现存MiBeaconAdvertisementTests.testParsesBarePayload、testParsesPayloadWithServiceUUIDPrefix、testRejectsWhenMacBitIsClear、testRejectsTruncatedPayload验证裸/带前缀数据、MAC位及短数据；本轮未执行测试。

<a id="sym-cbmiblelink-cblinkerror-description-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBLinkError.description#getter#public var description: String { get }
完整签名：public var description: String { get }
起止行/访问级别：L47-L56 / public
功能与设计目的：按 CBLinkError case 返回中文错误文本。
输入参数：无显式参数。
返回值与错误：返回String；不抛错。
实现流程：按 CBLinkError case 返回中文错误文本。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.humanize(_:)#method#private func humanize(_ error: Error) -> String`；按错误动态类型读取description。直接被调者：无索引实现体。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：case .bluetoothUnavailable(let s): return "蓝牙不可用：\(s)"；case .deviceNotFound(let s): return "没扫到设备：\(s)"；case .timeout(let s): return "超时：\(s)"。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onnotification-closure-get-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification.closure@get-lock-withlock#closure#closure()#callsite#get { lock.withLock
完整签名：closure()
起止行/访问级别：L73-L73 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onNotification.closure@get-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#getter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }`；调用点语义：`get-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：((MibleChannel, [UInt8]) -> Void)?。
返回值与错误：闭包返回((MibleChannel, [UInt8]) -> Void)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#getter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：notificationHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onnotification-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#getter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }
完整签名：public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }
起止行/访问级别：L73-L73 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(MibleChannel, [UInt8]) -> Void
返回值与错误：返回((MibleChannel, [UInt8]) -> Void)?；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)`。直接被调者：该访问器读写对应的存储handler/UUID字段。该getter返回当前notificationHandler供delegate调用。
状态与副作用：只读字段：notificationHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onnotification-closure-set-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification.closure@set-lock-withlock#closure#closure()#callsite#set { lock.withLock
完整签名：closure()
起止行/访问级别：L74-L74 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onNotification.closure@set-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#setter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }`；调用点语义：`set-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#setter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：notificationHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onnotification-setter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onNotification#setter#public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }
完整签名：public var onNotification: ((MibleChannel, [UInt8]) -> Void)? { get set }
起止行/访问级别：L74-L74 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(MibleChannel, [UInt8]) -> Void
返回值与错误：无返回值；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()`。直接被调者：该访问器读写对应的存储handler/UUID字段。写入或清除notificationHandler。
状态与副作用：写入/清理字段：notificationHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-ondisconnect-closure-get-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect.closure@get-lock-withlock#closure#closure()#callsite#get { lock.withLock
完整签名：closure()
起止行/访问级别：L77-L77 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onDisconnect.closure@get-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#getter#public var onDisconnect: ((String) -> Void)? { get set }`；调用点语义：`get-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：((String) -> Void)?。
返回值与错误：闭包返回((String) -> Void)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#getter#public var onDisconnect: ((String) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：disconnectHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-ondisconnect-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#getter#public var onDisconnect: ((String) -> Void)? { get set }
完整签名：public var onDisconnect: ((String) -> Void)? { get set }
起止行/访问级别：L77-L77 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(String) -> Void
返回值与错误：返回((String) -> Void)?；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:)#method#public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)`。直接被调者：该访问器读写对应的存储handler/UUID字段。返回当前断连handler。
状态与副作用：只读字段：disconnectHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-ondisconnect-closure-set-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect.closure@set-lock-withlock#closure#closure()#callsite#set { lock.withLock
完整签名：closure()
起止行/访问级别：L78-L78 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onDisconnect.closure@set-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#setter#public var onDisconnect: ((String) -> Void)? { get set }`；调用点语义：`set-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#setter#public var onDisconnect: ((String) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：disconnectHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-ondisconnect-setter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onDisconnect#setter#public var onDisconnect: ((String) -> Void)? { get set }
完整签名：public var onDisconnect: ((String) -> Void)? { get set }
起止行/访问级别：L78-L78 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(String) -> Void
返回值与错误：无返回值；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()`。直接被调者：该访问器读写对应的存储handler/UUID字段。安装或清除disconnectHandler。
状态与副作用：写入/清理字段：disconnectHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onlog-closure-get-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog.closure@get-lock-withlock#closure#closure()#callsite#get { lock.withLock
完整签名：closure()
起止行/访问级别：L81-L81 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onLog.closure@get-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#getter#public var onLog: ((String) -> Void)? { get set }`；调用点语义：`get-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：((String) -> Void)?。
返回值与错误：闭包返回((String) -> Void)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#getter#public var onLog: ((String) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：logHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onlog-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#getter#public var onLog: ((String) -> Void)? { get set }
完整签名：public var onLog: ((String) -> Void)? { get set }
起止行/访问级别：L81-L81 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(String) -> Void
返回值与错误：返回((String) -> Void)?；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.log(_:)#method#private func log(_ s: String)`。直接被调者：该访问器读写对应的存储handler/UUID字段。返回当前logHandler。
状态与副作用：只读字段：logHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onlog-closure-set-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog.closure@set-lock-withlock#closure#closure()#callsite#set { lock.withLock
完整签名：closure()
起止行/访问级别：L82-L82 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onLog.closure@set-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#setter#public var onLog: ((String) -> Void)? { get set }`；调用点语义：`set-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#setter#public var onLog: ((String) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：logHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onlog-setter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onLog#setter#public var onLog: ((String) -> Void)? { get set }
完整签名：public var onLog: ((String) -> Void)? { get set }
起止行/访问级别：L82-L82 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(String) -> Void
返回值与错误：无返回值；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()`。直接被调者：该访问器读写对应的存储handler/UUID字段。安装或清除logHandler。
状态与副作用：写入/清理字段：logHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onperipheralidentified-closure-get-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified.closure@get-lock-withlock#closure#closure()#callsite#get { lock.withLock
完整签名：closure()
起止行/访问级别：L86-L86 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onPeripheralIdentified.closure@get-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#getter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }`；调用点语义：`get-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：((UUID) -> Void)?。
返回值与错误：闭包返回((UUID) -> Void)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#getter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：peripheralIdentifiedHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onperipheralidentified-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#getter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }
完整签名：public var onPeripheralIdentified: ((UUID) -> Void)? { get set }
起止行/访问级别：L86-L86 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(UUID) -> Void
返回值与错误：返回((UUID) -> Void)?；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：该访问器读写对应的存储handler/UUID字段。返回peripheral识别handler。
状态与副作用：只读字段：peripheralIdentifiedHandler, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onperipheralidentified-closure-set-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified.closure@set-lock-withlock#closure#closure()#callsite#set { lock.withLock
完整签名：closure()
起止行/访问级别：L87-L87 / closure（父访问级别：public）
父实现体/捕获关系：未知；语法位置：CBMibleLink.onPeripheralIdentified.closure@set-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#setter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }`；调用点语义：`set-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#setter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheralIdentifiedHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-onperipheralidentified-setter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.onPeripheralIdentified#setter#public var onPeripheralIdentified: ((UUID) -> Void)? { get set }
完整签名：public var onPeripheralIdentified: ((UUID) -> Void)? { get set }
起止行/访问级别：L87-L87 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：(UUID) -> Void
返回值与错误：无返回值；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：当前源码和已核调用方中未找到赋值调用点。直接被调者：该访问器读写对应的存储handler/UUID字段。当前源码调用方中未找到对该setter的赋值。
状态与副作用：写入/清理字段：peripheralIdentifiedHandler。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-preferredidentifier-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.preferredIdentifier#getter#public var preferredIdentifier: UUID? { get set }
完整签名：public var preferredIdentifier: UUID? { get set }
起止行/访问级别：L93-L93 / public
功能与设计目的：在NSLock内读取preferred UUID并defer释放锁。
输入参数：无显式参数。
返回值与错误：UUID?；不抛错。
实现流程：在NSLock内读取preferred UUID并defer释放锁。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：该访问器读写对应的存储handler/UUID字段。读取已知外设UUID。
状态与副作用：只读字段：preferred, lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-preferredidentifier-setter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.preferredIdentifier#setter#public var preferredIdentifier: UUID? { get set }
完整签名：public var preferredIdentifier: UUID? { get set }
起止行/访问级别：L94-L94 / public
功能与设计目的：由 accessor 在 NSLock 下读/写对应 backing field。
输入参数：无显式参数。
返回值与错误：无返回值；不抛错。
实现流程：由 accessor 在 NSLock 下读/写对应 backing field。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`。直接被调者：该访问器读写对应的存储handler/UUID字段。更新已知外设UUID。
状态与副作用：写入/清理字段：preferred。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-init-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.init()#initializer#public override init()
完整签名：public override init()
起止行/访问级别：L133-L136 / public
功能与设计目的：创建 delegate=self、串行 BLE queue、显示蓝牙提示的 CBCentralManager。
输入参数：无显式参数。
返回值与错误：初始化对象；不抛错。
实现流程：创建 delegate=self、串行 BLE queue、显示蓝牙提示的 CBCentralManager。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleFoundDevice.init(mac:name:rssi:productId:)#initializer#public init(mac: [UInt8], name: String, rssi: Int, productId: UInt16)`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.init()#initializer#public override init()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.init(mac:token:knownPeripheral:)#initializer#public init(mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil)`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.linkOrCreate()#method#private func linkOrCreate() -> CBMibleLink`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.init(link:token:)#initializer#public init(link: MibleLink, token: [UInt8]) throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：central。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws
完整签名：public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws
起止行/访问级别：L141-L205 / public
功能与设计目的：校验 MAC 六字节；清旧连接并增加 generation；等蓝牙状态 30s；优先接管已知 identifier；否则扫描 FE95 并匹配广播 MAC；命中后 stopScan 并完成 connect/service/characteristic 发现。超时后再试已连接外设。
输入参数：mac: [UInt8], scanTimeout: TimeInterval = 20
返回值与错误：throws CBLinkError（bluetoothUnavailable/deviceNotFound/connectFailed/timeout/characteristicMissing）或CancellationError。
实现流程：校验 MAC 六字节；清旧连接并增加 generation；等蓝牙状态 30s；优先接管已知 identifier；否则扫描 FE95 并匹配广播 MAC；命中后 stopScan 并完成 connect/service/characteristic 发现。超时后再试已连接外设。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected()#method#private func adoptableConnected() -> CBPeripheral?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFound()#method#private func readFound() -> CBPeripheral?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState()#method#private func readState() -> CBManagerState`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。
状态与副作用：写入/清理字段：chars, found, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyErrors, activeNotify, targetMAC；CoreBluetooth调用：scanForPeripherals, stopScan。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard mac.count == 6 else { throw CBLinkError.deviceNotFound("MAC 格式不对") }；guard state == .poweredOn else {；if let p = adoptableConnected() {。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-let-generation-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@let-generation-lock-withlock#closure#closure()#callsite#let generation = lock.withLock
完整签名：closure()
起止行/访问级别：L146-L155 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@let-generation-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`let-generation-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：UInt64。
返回值与错误：闭包返回UInt64；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：chars, found, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyErrors, activeNotify, targetMAC。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-30-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-30-generation-generation#closure#closure()#callsite#try await waitUntil(30, generation: generation)
完整签名：closure()
起止行/访问级别：L161-L164 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-30-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`try-await-waituntil-30-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState()#method#private func readState() -> CBManagerState`。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L183-L183 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：Self.serviceUUID；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, central；CoreBluetooth调用：scanForPeripherals。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-scantimeout-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-scantimeout-generation-generation#closure#closure()#callsite#try await waitUntil(scanTimeout, generation: generation)
完整签名：closure()
起止行/访问级别：L185-L185 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-scantimeout-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`try-await-waituntil-scantimeout-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFound()#method#private func readFound() -> CBPeripheral?`。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig2"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock#closure#closure()#callsite#lock.withLock#occurrence#2
完整签名：closure()
起止行/访问级别：L187-L187 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, central；CoreBluetooth调用：stopScan。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig3"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock#closure#closure()#callsite#lock.withLock#occurrence#3
完整签名：closure()
起止行/访问级别：L190-L190 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, central；CoreBluetooth调用：stopScan。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig4"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock#closure#closure()#callsite#lock.withLock#occurrence#4
完整签名：closure()
起止行/访问级别：L199-L199 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws；语法位置：CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, central；CoreBluetooth调用：stopScan。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws
完整签名：private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws
起止行/访问级别：L209-L264 / private
功能与设计目的：generation 与 peripheral 身份确认后设置 delegate；未连接时等 15s；发现 FE95 service 等 10s、发现 characteristics 再等 10s；缺服务抛 characteristicMissing；记录特征并更新 preferred identifier。
输入参数：_ p: CBPeripheral, generation: UInt64
返回值与错误：throws connectFailed/timeout/characteristicMissing或CancellationError。
实现流程：generation 与 peripheral 身份确认后设置 delegate；未连接时等 15s；发现 FE95 service 等 10s、发现 characteristics 再等 10s；缺服务抛 characteristicMissing；记录特征并更新 preferred identifier。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectFailure()#method#private func readConnectFailure() -> String?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readService()#method#private func readService() -> CBService?`。
状态与副作用：写入/清理字段：peripheral, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration；CoreBluetooth调用：connect, discoverCharacteristics, discoverServices；回调：onPeripheralIdentified。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard connectionGeneration == generation else { throw CancellationError() }；if !already { central.connect(p, options: nil) }；if !already {。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-let-already-try-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@let-already-try-lock-withlock#closure#closure()#callsite#let already = try lock.withLock
完整签名：closure()
起止行/访问级别：L210-L225 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@let-already-try-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`let-already-try-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration；CoreBluetooth调用：connect。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation else { throw CancellationError() }；if !already { central.connect(p, options: nil) }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-15-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-15-generation-generation#closure#closure()#callsite#try await waitUntil(15, generation: generation)
完整签名：closure()
起止行/访问级别：L229-L232 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-15-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`try-await-waituntil-15-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectFailure()#method#private func readConnectFailure() -> String?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnected()#method#private func readConnected() -> Bool`。
状态与副作用：只读字段：peripheral。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L243-L246 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：Self.serviceUUID；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：pendingServicesGeneration；CoreBluetooth调用：discoverServices。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation#closure#closure()#callsite#try await waitUntil(10, generation: generation)
完整签名：closure()
起止行/访问级别：L247-L247 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`try-await-waituntil-10-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readServicesDiscovered()#method#private func readServicesDiscovered() -> Bool`。
状态与副作用：只读字段：peripheral。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-lock-withlock-closure-sig2"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@lock-withlock#closure#closure()#callsite#lock.withLock#occurrence#2
完整签名：closure()
起止行/访问级别：L251-L254 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：pendingCharacteristicsGeneration；CoreBluetooth调用：discoverCharacteristics。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig2"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation#closure#closure()#callsite#try await waitUntil(10, generation: generation)#occurrence#2
完整签名：closure()
起止行/访问级别：L255-L255 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws；语法位置：CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`；调用点语义：`try-await-waituntil-10-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharsDiscovered()#method#private func readCharsDiscovered() -> Bool`。
状态与副作用：只读字段：peripheral。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-dropstaleconnection-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async
完整签名：private func dropStaleConnection() async
起止行/访问级别：L269-L303 / private
功能与设计目的：generation 加一并清空旧外设/GATT/通知/写状态；若旧外设仍连接则 cancel 并等最多 3s，超时记日志后继续。
输入参数：无显式参数。
返回值与错误：无返回值；不抛Swift错误。
实现流程：generation 加一并清空旧外设/GATT/通知/写状态；若旧外设仍连接则 cancel 并等最多 3s，超时记日志后继续。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；CoreBluetooth调用：cancelPeripheralConnection。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let old = old, old.state != .disconnected else { return }。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-let-old-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection().closure@let-old-lock-withlock#closure#closure()#callsite#let old = lock.withLock
完整签名：closure()
起止行/访问级别：L270-L292 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async；语法位置：CBMibleLink.dropStaleConnection().closure@let-old-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async`；调用点语义：`let-old-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：CBPeripheral?。
返回值与错误：闭包返回CBPeripheral?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-try-await-waituntil-3-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection().closure@try-await-waituntil-3#closure#closure()#callsite#try await waitUntil(3)
完整签名：closure()
起止行/访问级别：L298-L298 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async；语法位置：CBMibleLink.dropStaleConnection().closure@try-await-waituntil-3；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async`；调用点语义：`try-await-waituntil-3`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.dropStaleConnection()#method#private func dropStaleConnection() async`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-adoptableconnected-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected()#method#private func adoptableConnected() -> CBPeripheral?
完整签名：private func adoptableConnected() -> CBPeripheral?
起止行/访问级别：L306-L310 / private
功能与设计目的：按 preferredIdentifier 从系统已连接 FE95 外设中取首个匹配对象。
输入参数：无显式参数。
返回值与错误：不抛Swift错误；返回CBPeripheral?。
实现流程：按 preferredIdentifier 从系统已连接 FE95 外设中取首个匹配对象。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：central；CoreBluetooth调用：retrieveConnectedPeripherals。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let wanted = preferredIdentifier else { return nil }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-adoptableconnected-closure-first-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected().closure@first#closure#closure($0)#callsite#.first
完整签名：closure($0)
起止行/访问级别：L309-L309 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected()#method#private func adoptableConnected() -> CBPeripheral?；语法位置：CBMibleLink.adoptableConnected().closure@first；触发条件由调用点决定；输入：$0；状态变化：按 identifier 或 UUID predicate 选出首个匹配对象。
功能与设计目的：按 identifier 或 UUID predicate 选出首个匹配对象。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected()#method#private func adoptableConnected() -> CBPeripheral?`；调用点语义：`first`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：按 identifier 或 UUID predicate 选出首个匹配对象。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.adoptableConnected()#method#private func adoptableConnected() -> CBPeripheral?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-shutdown-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.shutdown()#method#public func shutdown()
完整签名：public func shutdown()
起止行/访问级别：L314-L317 / public
功能与设计目的：poweredOn 时 stopScan，继而调用 disconnect；不等待系统断连完成。
输入参数：无显式参数。
返回值与错误：无返回值；不抛Swift错误。
实现流程：poweredOn 时 stopScan，继而调用 disconnect；不等待系统断连完成。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.dropConnection()#method#private func dropConnection()`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.teardownLink()#method#private func teardownLink()`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect()#method#public func disconnect()`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState()#method#private func readState() -> CBManagerState`。
状态与副作用：只读字段：central；CoreBluetooth调用：stopScan。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：if readState() == .poweredOn { central.stopScan() }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-disconnect-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect()#method#public func disconnect()
完整签名：public func disconnect()
起止行/访问级别：L319-L342 / public
功能与设计目的：generation 加一，清本地 peripheral/GATT/操作状态，再异步请求系统取消外设连接。
输入参数：无显式参数。
返回值与错误：无返回值；不抛Swift错误。
实现流程：generation 加一，清本地 peripheral/GATT/操作状态，再异步请求系统取消外设连接。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.shutdown()#method#public func shutdown()`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, pendingServicesGeneration, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；CoreBluetooth调用：cancelPeripheralConnection。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：if let p = p { central.cancelPeripheralConnection(p) }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-disconnect-closure-let-p-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect().closure@let-p-lock-withlock#closure#closure()#callsite#let p = lock.withLock
完整签名：closure()
起止行/访问级别：L320-L340 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect()#method#public func disconnect()；语法位置：CBMibleLink.disconnect().closure@let-p-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect()#method#public func disconnect()`；调用点语义：`let-p-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：CBPeripheral?。
返回值与错误：闭包返回CBPeripheral?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.disconnect()#method#public func disconnect()`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, pendingServicesGeneration, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-isconnected-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isConnected#getter#public var isConnected: Bool { get }
完整签名：public var isConnected: Bool { get }
起止行/访问级别：L344-L344 / public
功能与设计目的：转发 readConnected 的锁保护状态。
输入参数：无显式参数。
返回值与错误：返回Bool；不抛错。
实现流程：转发 readConnected 的锁保护状态。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.start()#method#public func start() async`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshPortSwitch(from:)#method#private func refreshPortSwitch(from session: MibleSession) async`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setPortSwitch(_:enabled:deadline:)#method#private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`、`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`。直接被调者：读取locked connected字段。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?
完整签名：public func readFirmware(timeout: TimeInterval = 4) async throws -> String?
起止行/访问级别：L347-L381 / public
功能与设计目的：绑定当前 peripheral/generation/0004 characteristic，发起 readValue 并等待；超时/不可读返回 nil，过滤 NUL 与非 ASCII 可打印字节后返回固件字符串。
输入参数：timeout: TimeInterval = 4
返回值与错误：取消抛CancellationError；读取超时返回nil；可选固件字符串。
实现流程：绑定当前 peripheral/generation/0004 characteristic，发起 readValue 并等待；超时/不可读返回 nil，过滤 NUL 与非 ASCII 可打印字节后返回固件字符串。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.connectOnce()#method#private func connectOnce() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmwareDone()#method#private func readFirmwareDone() -> Bool`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。
状态与副作用：写入/清理字段：peripheral, connectionGeneration, firmwareChar, firmwareValue, firmwareDone, firmwareGeneration；CoreBluetooth调用：readValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let (p, generation, ch) = lock.withLock({ () -> (CBPeripheral, UInt64, CBCharacteristic?)? in；guard let peripheral else { return nil }；guard let ch = ch else { return nil }。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-guard-let-p-generation-ch-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:).closure@guard-let-p-generation-ch-lock-withlock#closure#closure()#callsite#guard let (p, generation, ch) = lock.withLock(
完整签名：closure()
起止行/访问级别：L348-L355 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?；语法位置：CBMibleLink.readFirmware(timeout:).closure@guard-let-p-generation-ch-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`；调用点语义：`guard-let-p-generation-ch-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：(CBPeripheral, UInt64, CBCharacteristic?)?。
返回值与错误：闭包返回(CBPeripheral, UInt64, CBCharacteristic?)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：firmwareValue, firmwareDone, firmwareGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard let (p, generation, ch) = lock.withLock({ () -> (CBPeripheral, UInt64, CBCharacteristic?)? in；guard let peripheral else { return nil }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-let-started-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:).closure@let-started-lock-withlock#closure#closure()#callsite#let started = lock.withLock
完整签名：closure()
起止行/访问级别：L358-L363 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?；语法位置：CBMibleLink.readFirmware(timeout:).closure@let-started-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`；调用点语义：`let-started-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connectionGeneration, firmwareChar；CoreBluetooth调用：readValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, self.peripheral === p,。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-try-await-waituntil-timeout-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:).closure@try-await-waituntil-timeout-generation-generation#closure#closure()#callsite#try await waitUntil(timeout, generation: generation)
完整签名：closure()
起止行/访问级别：L366-L366 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?；语法位置：CBMibleLink.readFirmware(timeout:).closure@try-await-waituntil-timeout-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`；调用点语义：`try-await-waituntil-timeout-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmwareDone()#method#private func readFirmwareDone() -> Bool`。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-let-raw-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:).closure@let-raw-lock-withlock#closure#closure()#callsite#let raw = lock.withLock
完整签名：closure()
起止行/访问级别：L373-L373 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?；语法位置：CBMibleLink.readFirmware(timeout:).closure@let-raw-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`；调用点语义：`let-raw-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：[UInt8]?。
返回值与错误：闭包返回[UInt8]?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:)#method#public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, firmwareValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfirmwaredone-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmwareDone()#method#private func readFirmwareDone() -> Bool
完整签名：private func readFirmwareDone() -> Bool
起止行/访问级别：L383-L383 / private
功能与设计目的：在NSLock内读取firmwareDone并释放锁。
输入参数：无显式参数。
返回值与错误：Bool；不抛错。
实现流程：在NSLock内读取firmwareDone并释放锁。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmware(timeout:).closure@try-await-waituntil-timeout-generation-generation#closure#closure()#callsite#try await waitUntil(timeout, generation: generation)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, firmwareDone。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-subscribe-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws
完整签名：public func subscribe(_ channel: MibleChannel) async throws
起止行/访问级别：L387-L413 / public
功能与设计目的：确认 characteristic/连接；若支持 notify/indicate，设置 pending 并 setNotifyValue(true)，等 5s；错误或未生效抛错。
输入参数：_ channel: MibleChannel
返回值与错误：throws characteristicMissing/connectFailed/timeout/writeFailed或CancellationError。
实现流程：确认 characteristic/连接；若支持 notify/indicate，设置 pending 并 setNotifyValue(true)，等 5s；错误或未生效抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let (p, ch, generation) = linkTarget(channel) else {；if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }；if ch.properties.contains(.notify) || ch.properties.contains(.indicate) {。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-subscribe-closure-let-started-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:).closure@let-started-lock-withlock#closure#closure()#callsite#let started = lock.withLock
完整签名：closure()
起止行/访问级别：L394-L401 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws；语法位置：CBMibleLink.subscribe(_:).closure@let-started-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws`；调用点语义：`let-started-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：channel；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-subscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:).closure@try-await-waituntil-5-generation-generation#closure#closure()#callsite#try await waitUntil(5, generation: generation)
完整签名：closure()
起止行/访问级别：L404-L404 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws；语法位置：CBMibleLink.subscribe(_:).closure@try-await-waituntil-5-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws`；调用点语义：`try-await-waituntil-5-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.subscribe(_:)#method#public func subscribe(_ channel: MibleChannel) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws
完整签名：public func unsubscribe(_ channel: MibleChannel) async throws
起止行/访问级别：L415-L436 / public
功能与设计目的：无当前 target 时返回；否则关闭 notify、等最多 5s并校验回调状态。
输入参数：_ channel: MibleChannel
返回值与错误：无通道时正常返回；等待失败抛timeout/writeFailed或CancellationError。
实现流程：无当前 target 时返回；否则关闭 notify、等最多 5s并校验回调状态。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let (p, ch, generation) = linkTarget(channel) else { return }；guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }；guard started else { throw CancellationError() }。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-unsubscribe-closure-let-started-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:).closure@let-started-lock-withlock#closure#closure()#callsite#let started = lock.withLock
完整签名：closure()
起止行/访问级别：L417-L425 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws；语法位置：CBMibleLink.unsubscribe(_:).closure@let-started-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws`；调用点语义：`let-started-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：channel；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-unsubscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:).closure@try-await-waituntil-5-generation-generation#closure#closure()#callsite#try await waitUntil(5, generation: generation)
完整签名：closure()
起止行/访问级别：L428-L428 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws；语法位置：CBMibleLink.unsubscribe(_:).closure@try-await-waituntil-5-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws`；调用点语义：`try-await-waituntil-5-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.unsubscribe(_:)#method#public func unsubscribe(_ channel: MibleChannel) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws
完整签名：public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws
起止行/访问级别：L438-L501 / public
功能与设计目的：按 characteristic properties 选择带响应/无响应；按 maximumWriteValueLength 分块，带响应每块等4s，无响应每块 sleep 20ms；代次失效时取消或抛错。
输入参数：_ channel: MibleChannel, _ data: [UInt8]
返回值与错误：throws characteristicMissing/connectFailed/timeout/writeFailed或CancellationError。
实现流程：按 characteristic properties 选择带响应/无响应；按 maximumWriteValueLength 分块，带响应每块等4s，无响应每块 sleep 20ms；代次失效时取消或抛错。
调用关系：直接调用者：`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.handleNotification(_:_:)#method#public func handleNotification(_ channel: MibleChannel, _ data: [UInt8])`、`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。
状态与副作用：写入/清理字段：peripheral, chars, connected, connectionGeneration, writeDone, writeErrors, pendingWriteGeneration, pendingWriteCharacteristic；CoreBluetooth调用：cancelPeripheralConnection, maximumWriteValueLength, writeValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let (p, ch, generation) = linkTarget(channel) else {；if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }；while offset < data.count {。
算法及性能：按最大写入长度切分；O(n) 字节复制/发送，块数为ceil(data.count/limit)。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-closure-let-started-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@let-started-lock-withlock#closure#closure()#callsite#let started = lock.withLock
完整签名：closure()
起止行/访问级别：L450-L458 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws；语法位置：CBMibleLink.write(_:_:).closure@let-started-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`；调用点语义：`let-started-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：channel；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, writeDone, writeErrors, pendingWriteGeneration, pendingWriteCharacteristic；CoreBluetooth调用：writeValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-closure-try-await-waituntil-4-generation-generation-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@try-await-waituntil-4-generation-generation#closure#closure()#callsite#try await waitUntil(4, generation: generation)
完整签名：closure()
起止行/访问级别：L462-L462 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws；语法位置：CBMibleLink.write(_:_:).closure@try-await-waituntil-4-generation-generation；触发条件由调用点决定；输入：无显式参数。；状态变化：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
功能与设计目的：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`；调用点语义：`try-await-waituntil-4-generation-generation`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：作为 waitUntil 条件闭包轮询完成标志/当前代次；每 20ms 判断。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readWriteDone()#method#private func readWriteDone() -> Int`。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L464-L469 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws；语法位置：CBMibleLink.write(_:_:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：pendingWriteGeneration, pendingWriteCharacteristic。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：if pendingWriteGeneration == generation && pendingWriteCharacteristic === ch {。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-closure-let-shoulddisconnect-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@let-shoulddisconnect-lock-withlock#closure#closure()#callsite#let shouldDisconnect = lock.withLock
完整签名：closure()
起止行/访问级别：L472-L480 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws；语法位置：CBMibleLink.write(_:_:).closure@let-shoulddisconnect-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`；调用点语义：`let-shoulddisconnect-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：connected, connectionGeneration, pendingWriteGeneration, pendingWriteCharacteristic。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation && pendingWriteGeneration == generation。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-write-closure-let-errs-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@let-errs-lock-withlock#closure#closure()#callsite#let errs = lock.withLock
完整签名：closure()
起止行/访问级别：L485-L492 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws；语法位置：CBMibleLink.write(_:_:).closure@let-errs-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`；调用点语义：`let-errs-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：String；闭包结果：[String]。
返回值与错误：闭包返回[String]；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:)#method#public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：pendingWriteGeneration, pendingWriteCharacteristic。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：if pendingWriteGeneration == generation && pendingWriteCharacteristic === ch {。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readstate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState()#method#private func readState() -> CBManagerState
完整签名：private func readState() -> CBManagerState
起止行/访问级别：L505-L505 / private
功能与设计目的：在NSLock内读取centralState并释放锁。
输入参数：无显式参数。
返回值与错误：CBManagerState；不抛错。
实现流程：在NSLock内读取centralState并释放锁。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-30-generation-generation#closure#closure()#callsite#try await waitUntil(30, generation: generation)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.shutdown()#method#public func shutdown()`、`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#BleScanner.waitUntilPoweredOn()#method#private func waitUntilPoweredOn() async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, centralState。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isCurrent(_:peripheral:)#method#private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool
完整签名：private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool
起止行/访问级别：L506-L509 / private
功能与设计目的：锁内比较 generation，并可选比较 peripheral 对象身份。
输入参数：_ generation: UInt64, peripheral: CBPeripheral? = nil
返回值与错误：不抛Swift错误；返回Bool。
实现流程：锁内比较 generation，并可选比较 peripheral 对象身份。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connectionGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isCurrent(_:peripheral:).$defer#nested_function#lock.lock(); defer
完整签名：lock.lock(); defer
起止行/访问级别：L507-L507 / nested_function（父访问级别：private）
父实现体：CBMibleLink.isCurrent(_:peripheral:)；语法位置为 defer；离开作用域时执行。
功能与设计目的：isCurrent完成代次/外设身份判断后由defer释放NSLock。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isCurrent(_:peripheral:)#method#private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool`；调用点语义：`$defer`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：无返回值；unlock在作用域退出时执行。
实现流程：isCurrent完成代次/外设身份判断后由defer释放NSLock。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isCurrent(_:peripheral:)#method#private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readfound-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFound()#method#private func readFound() -> CBPeripheral?
完整签名：private func readFound() -> CBPeripheral?
起止行/访问级别：L510-L510 / private
功能与设计目的：在NSLock内读取found peripheral。
输入参数：无显式参数。
返回值与错误：CBPeripheral?；不抛错。
实现流程：在NSLock内读取found peripheral。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:)#method#public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-scantimeout-generation-generation#closure#closure()#callsite#try await waitUntil(scanTimeout, generation: generation)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, found。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readconnected-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnected()#method#private func readConnected() -> Bool
完整签名：private func readConnected() -> Bool
起止行/访问级别：L511-L511 / private
功能与设计目的：在NSLock内读取connected标志。
输入参数：无显式参数。
返回值与错误：Bool；不抛错。
实现流程：在NSLock内读取connected标志。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-15-generation-generation#closure#closure()#callsite#try await waitUntil(15, generation: generation)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.isConnected#getter#public var isConnected: Bool { get }`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, connected。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readservicesdiscovered-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readServicesDiscovered()#method#private func readServicesDiscovered() -> Bool
完整签名：private func readServicesDiscovered() -> Bool
起止行/访问级别：L512-L512 / private
功能与设计目的：在NSLock内读取servicesDiscovered。
输入参数：无显式参数。
返回值与错误：Bool；不抛错。
实现流程：在NSLock内读取servicesDiscovered。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation#closure#closure()#callsite#try await waitUntil(10, generation: generation)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, servicesDiscovered。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readcharsdiscovered-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharsDiscovered()#method#private func readCharsDiscovered() -> Bool
完整签名：private func readCharsDiscovered() -> Bool
起止行/访问级别：L513-L513 / private
功能与设计目的：在NSLock内读取charsDiscovered。
输入参数：无显式参数。
返回值与错误：Bool；不抛错。
实现流程：在NSLock内读取charsDiscovered。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation#closure#closure()#callsite#try await waitUntil(10, generation: generation)#occurrence#2`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, charsDiscovered。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readservice-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readService()#method#private func readService() -> CBService?
完整签名：private func readService() -> CBService?
起止行/访问级别：L514-L514 / private
功能与设计目的：在NSLock内读取已发现的FE95 service。
输入参数：无显式参数。
返回值与错误：CBService?；不抛错。
实现流程：在NSLock内读取已发现的FE95 service。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, service。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readnotify-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotify(_:)#method#private func readNotify(_ ch: MibleChannel) -> Bool
完整签名：private func readNotify(_ ch: MibleChannel) -> Bool
起止行/访问级别：L515-L515 / private
功能与设计目的：在NSLock内读取notifyState，缺项默认false。
输入参数：_ ch: MibleChannel
返回值与错误：Bool；不抛错。
实现流程：在NSLock内读取notifyState，缺项默认false。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, notifyState。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readnotifypending-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyPending(_:)#method#private func readNotifyPending(_ ch: MibleChannel) -> Bool
完整签名：private func readNotifyPending(_ ch: MibleChannel) -> Bool
起止行/访问级别：L516-L516 / private
功能与设计目的：在NSLock内判断pendingNotify是否包含channel。
输入参数：_ ch: MibleChannel
返回值与错误：Bool；不抛错。
实现流程：在NSLock内判断pendingNotify是否包含channel。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, pendingNotify。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readnotifyerror-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyError(_:)#method#private func readNotifyError(_ ch: MibleChannel) -> String?
完整签名：private func readNotifyError(_ ch: MibleChannel) -> String?
起止行/访问级别：L517-L517 / private
功能与设计目的：在NSLock内取出并删除channel对应的notifyErrors。
输入参数：_ ch: MibleChannel
返回值与错误：String?；不抛错；读取同时清除错误记录。
实现流程：在NSLock内取出并删除channel对应的notifyErrors。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：notifyErrors。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readwritedone-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readWriteDone()#method#private func readWriteDone() -> Int
完整签名：private func readWriteDone() -> Int
起止行/访问级别：L518-L518 / private
功能与设计目的：在NSLock内读取writeDone计数。
输入参数：无显式参数。
返回值与错误：Int；不抛错。
实现流程：在NSLock内读取writeDone计数。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.write(_:_:).closure@try-await-waituntil-4-generation-generation#closure#closure()#callsite#try await waitUntil(4, generation: generation)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, writeDone。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-characteristic-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.characteristic(_:)#method#private func characteristic(_ ch: MibleChannel) -> CBCharacteristic?
完整签名：private func characteristic(_ ch: MibleChannel) -> CBCharacteristic?
起止行/访问级别：L519-L521 / private
功能与设计目的：锁内按 MibleChannel 查询 characteristic。
输入参数：_ ch: MibleChannel
返回值与错误：不抛Swift错误；返回CBCharacteristic?。
实现流程：锁内按 MibleChannel 查询 characteristic。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-characteristic-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.characteristic(_:).$defer#nested_function#lock.lock(); defer
完整签名：lock.lock(); defer
起止行/访问级别：L520-L520 / nested_function（父访问级别：private）
父实现体：CBMibleLink.characteristic(_:)；语法位置为 defer；离开作用域时执行。
功能与设计目的：characteristic按通道读取chars后由defer释放NSLock。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.characteristic(_:)#method#private func characteristic(_ ch: MibleChannel) -> CBCharacteristic?`；调用点语义：`$defer`；触发条件：父实现体执行该调用点；捕获值：ch；闭包结果：CBCharacteristic?。
返回值与错误：无返回值；unlock在作用域退出时执行。
实现流程：characteristic按通道读取chars后由defer释放NSLock。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.characteristic(_:)#method#private func characteristic(_ ch: MibleChannel) -> CBCharacteristic?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-linktarget-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?
完整签名：private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?
起止行/访问级别：L522-L527 / private
功能与设计目的：锁内确认 connected/peripheral/channel characteristic，并返回当前 generation。
输入参数：_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64
返回值与错误：不抛Swift错误；返回(CBPeripheral, CBCharacteristic, UInt64)?。
实现流程：锁内确认 connected/peripheral/channel characteristic，并返回当前 generation。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, peripheral, chars, connected, connectionGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard connected, let peripheral, let characteristic = chars[channel] else { return nil }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-linktarget-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L523-L526 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?；语法位置：CBMibleLink.linkTarget(_:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：channel；闭包结果：(CBPeripheral, CBCharacteristic, UInt64)?。
返回值与错误：闭包返回(CBPeripheral, CBCharacteristic, UInt64)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.linkTarget(_:)#method#private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, peripheral, chars, connected, connectionGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connected, let peripheral, let characteristic = chars[channel] else { return nil }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)
完整签名：private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)
起止行/访问级别：L528-L540 / private
功能与设计目的：仅在generation、peripheral、characteristic仍匹配时清pendingNotify/notifyState/activeNotify；此前活跃或等待时请求关闭通知。
输入参数：_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic
返回值与错误：无返回值；不抛错。
实现流程：仅在generation、peripheral、characteristic仍匹配时清pendingNotify/notifyState/activeNotify；此前活跃或等待时请求关闭通知。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard connectionGeneration == generation, self.peripheral === peripheral,；if wasActive { peripheral.setNotifyValue(false, for: characteristic) }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L530-L539 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)；语法位置：CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：channel；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)#method#private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, chars, connectionGeneration, notifyState, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, self.peripheral === peripheral,；if wasActive { peripheral.setNotifyValue(false, for: characteristic) }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readcharnames-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String
完整签名：private func readCharNames() -> String
起止行/访问级别：L541-L544 / private
功能与设计目的：读取 chars，按 channel rawValue 排序并映射友好名称。
输入参数：无显式参数。
返回值与错误：不抛Swift错误；返回String。
实现流程：读取 chars，按 channel rawValue 排序并映射友好名称。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：对k项排序，O(k log k)时间及O(k)结果空间。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readcharnames-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames().$defer#nested_function#lock.lock(); defer
完整签名：lock.lock(); defer
起止行/访问级别：L542-L542 / nested_function（父访问级别：private）
父实现体：CBMibleLink.readCharNames()；语法位置为 defer；离开作用域时执行。
功能与设计目的：在NSLock内按rawValue排序通道并拼接可读名称。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`；调用点语义：`$defer`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：String；不抛错。
实现流程：在NSLock内按rawValue排序通道并拼接可读名称。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames().closure@return-chars-keys-sorted#closure#closure($0, $1)#callsite#return chars.keys.sorted
完整签名：closure($0, $1)
起止行/访问级别：L543-L543 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String；语法位置：CBMibleLink.readCharNames().closure@return-chars-keys-sorted；触发条件由调用点决定；输入：$0, $1；状态变化：按 rawValue 比较键并排序。
功能与设计目的：按 rawValue 比较键并排序。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`；调用点语义：`return-chars-keys-sorted`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：按 rawValue 比较键并排序。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：对k项排序，O(k log k)时间及O(k)结果空间。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-0-rawvalue-1-rawvalue-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames().closure@return-chars-keys-sorted-0-rawvalue-1-rawvalue-map#closure#closure($0)#callsite#return chars.keys.sorted { $0.rawValue < $1.rawValue }.map < $1.rawValue }.map < $1.rawValue }.map
完整签名：closure($0)
起止行/访问级别：L543-L543 / closure（父访问级别：private）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String；语法位置：CBMibleLink.readCharNames().closure@return-chars-keys-sorted-0-rawvalue-1-rawvalue-map；触发条件由调用点决定；输入：$0；状态变化：按 rawValue 比较键并排序。
功能与设计目的：按 rawValue 比较键并排序。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`；调用点语义：`return-chars-keys-sorted-0-rawvalue-1-rawvalue-map`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：按 rawValue 比较键并排序。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharNames()#method#private func readCharNames() -> String`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：对k项排序，O(k log k)时间及O(k)结果空间。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws
完整签名：private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws
起止行/访问级别：L546-L556 / private
功能与设计目的：以 systemUptime 截止，每 20ms 查 task cancellation、generation 与条件；到期抛 timeout。
输入参数：_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool
返回值与错误：条件未满足抛timeout；Task取消或代次变化抛CancellationError。
实现流程：以 systemUptime 截止，每 20ms 查 task cancellation、generation 与条件；到期抛 timeout。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectionGeneration()#method#private func readConnectionGeneration() -> UInt64`。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：while ProcessInfo.processInfo.systemUptime < deadline {；if let generation, readConnectionGeneration() != generation { throw CancellationError() }；if cond() { return }。
算法及性能：轮询间隔20ms；检查次数约为timeout/0.02，另有底层系统回调耗时。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readconnectiongeneration-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectionGeneration()#method#private func readConnectionGeneration() -> UInt64
完整签名：private func readConnectionGeneration() -> UInt64
起止行/访问级别：L558-L558 / private
功能与设计目的：在NSLock内读取connectionGeneration。
输入参数：无显式参数。
返回值与错误：UInt64；不抛错。
实现流程：在NSLock内读取connectionGeneration。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.waitUntil(_:generation:_:)#method#private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, connectionGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-readconnectfailure-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectFailure()#method#private func readConnectFailure() -> String?
完整签名：private func readConnectFailure() -> String?
起止行/访问级别：L559-L559 / private
功能与设计目的：在NSLock内读取connectFailure。
输入参数：无显式参数。
返回值与错误：String?；不抛错。
实现流程：在NSLock内读取connectFailure。
调用关系：直接调用者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:)#method#private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-15-generation-generation#closure#closure()#callsite#try await waitUntil(15, generation: generation)`。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, connectFailure。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-log-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.log(_:)#method#private func log(_ s: String)
完整签名：private func log(_ s: String)
起止行/访问级别：L561-L561 / private
功能与设计目的：将文本转发给 onLog。
输入参数：_ s: String
返回值与错误：无返回值；不抛Swift错误。
实现流程：将文本转发给 onLog。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写；回调：onLog。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-name-of-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.name(of:)#method#private func name(of ch: MibleChannel) -> String
完整签名：private func name(of ch: MibleChannel) -> String
起止行/访问级别：L563-L571 / private
功能与设计目的：将五个 MibleChannel 映射到固定特征名。
输入参数：of ch: MibleChannel
返回值与错误：不抛Swift错误；返回String。
实现流程：将五个 MibleChannel 映射到固定特征名。
调用关系：直接调用者：当前源码与已核调用方中未找到直接调用点。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：case .deviceInfo: return "DeviceInfo(0x001c)"；case .authCtrl: return "AuthCtrl(0x0010)"；case .authData: return "AuthData(0x0019)"。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanagerdidupdatestate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)
完整签名：public func centralManagerDidUpdateState(_ central: CBCentralManager)
起止行/访问级别：L576-L605 / public
功能与设计目的：记录central状态；poweredOn丢失时递增代次并清理连接/GATT/通知/写入/固件待处理状态；已连接时调用断连回调。
输入参数：_ central: CBCentralManager
返回值与错误：无返回值；不抛Swift错误。
实现流程：记录central状态；poweredOn丢失时递增代次并清理连接/GATT/通知/写入/固件待处理状态；已连接时调用断连回调。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.log(_:)#method#private func log(_ s: String)`。
状态与副作用：写入/清理字段：service, chars, centralState, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；回调：onDisconnect。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：if lostBluetooth {；if disconnected { onDisconnect?("蓝牙状态已改变") }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanagerdidupdatestate-closure-let-disconnected-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:).closure@let-disconnected-lock-withlock#closure#closure()#callsite#let disconnected = lock.withLock
完整签名：closure()
起止行/访问级别：L577-L602 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)；语法位置：CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:).closure@let-disconnected-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)#method#public func centralManagerDidUpdateState(_ central: CBCentralManager)`；调用点语义：`let-disconnected-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：service, chars, centralState, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：if lostBluetooth {。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)#method#public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)
完整签名：public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)
起止行/访问级别：L607-L630 / public
功能与设计目的：遍历 serviceData payload 并解析；匹配 targetMAC 时保存 peripheral，命中后记 product/RSSI。
输入参数：_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber
返回值与错误：无返回值；不抛Swift错误。
实现流程：遍历 serviceData payload 并解析；匹配 targetMAC 时保存 peripheral，命中后记 product/RSSI。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.log(_:)#method#private func log(_ s: String)`、`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#MiBeaconAdvertisement.parse(serviceData:)#method#public static func parse(serviceData: Data) -> MiBeaconAdvertisement?`。
状态与副作用：写入/清理字段：found。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let sd = advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] else { return }；if let parsed = MiBeaconAdvertisement.parse(serviceData: data) { adv = parsed; break }；guard let a = adv else { return }。
算法及性能：按源码循环逐项处理，时间随循环项数线性增长；单项状态读写O(1)。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didconnect-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:)#method#public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral)
完整签名：public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral)
起止行/访问级别：L632-L643 / public
功能与设计目的：仅接受当前 peripheral 且 generation pending 的成功连接，清 pending 并置 connected。
输入参数：_ central: CBCentralManager, didConnect peripheral: CBPeripheral
返回值与错误：无返回值；不抛Swift错误。
实现流程：仅接受当前 peripheral 且 generation pending 的成功连接，清 pending 并置 connected。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard self.peripheral === peripheral, peripheral.state == .connected,；guard accepted else { return }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didconnect-closure-let-accepted-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock
完整签名：closure()
起止行/访问级别：L633-L640 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:)#method#public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral)；语法位置：CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:).closure@let-accepted-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:)#method#public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral)`；调用点语义：`let-accepted-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, peripheral.state == .connected,。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didfailtoconnect-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:)#method#public func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?)
完整签名：public func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?)
起止行/访问级别：L645-L657 / public
功能与设计目的：仅接受当前连接代次的失败回调；保存 NSError domain/code 并清 connected。
输入参数：_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：仅接受当前连接代次的失败回调；保存 NSError domain/code 并清 connected。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard self.peripheral === peripheral, peripheral.state != .connected,；guard accepted else { return }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didfailtoconnect-error-closure-let-accepted-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock
完整签名：closure()
起止行/访问级别：L647-L654 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:)#method#public func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?)；语法位置：CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:).closure@let-accepted-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:)#method#public func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?)`；调用点语义：`let-accepted-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, peripheral.state != .connected,。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddisconnectperipheral-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:)#method#public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)
完整签名：public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)
起止行/访问级别：L659-L688 / public
功能与设计目的：校验断开状态和当前 peripheral；generation 加一并清 GATT/notify/write/fw，记录原因并回调上层。
输入参数：_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：校验断开状态和当前 peripheral；generation 加一并清 GATT/notify/write/fw，记录原因并回调上层。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；回调：onDisconnect。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard peripheral.state == .disconnected else { return }；guard self.peripheral === peripheral, pendingConnectGeneration != connectionGeneration else { return false }；guard accepted else { return }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddisconnectperipheral-error-closure-let-accepted-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock
完整签名：closure()
起止行/访问级别：L662-L683 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:)#method#public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)；语法位置：CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:).closure@let-accepted-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:)#method#public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)`；调用点语义：`let-accepted-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, pendingConnectGeneration != connectionGeneration else { return false }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?)
完整签名：public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?)
起止行/访问级别：L692-L703 / public
功能与设计目的：只接受当前 peripheral/代次；清 pending，选 FE95 service 并标记完成；error 仅写日志。
输入参数：_ peripheral: CBPeripheral, didDiscoverServices error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：只接受当前 peripheral/代次；清 pending，选 FE95 service 并标记完成；error 仅写日志。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, servicesDiscovered, pendingServicesGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard self.peripheral === peripheral, connected,；guard accepted else { return }；if let e = error { log("didDiscoverServices error \(Self.errorSummary(e))") }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-closure-let-accepted-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock
完整签名：closure()
起止行/访问级别：L693-L700 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?)`；调用点语义：`let-accepted-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, servicesDiscovered, pendingServicesGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, connected,。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-closure-let-accepted-lock-withlock-closure-service-peripheral-services-first-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock.closure@service-peripheral-services-first#closure#closure($0)#callsite#service = peripheral.services?.first
完整签名：closure($0)
起止行/访问级别：L697-L697 / closure（父访问级别：internal）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock.closure@service-peripheral-services-first；触发条件由调用点决定；输入：$0；状态变化：按 identifier 或 UUID predicate 选出首个匹配对象。
功能与设计目的：按 identifier 或 UUID predicate 选出首个匹配对象。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock`；调用点语义：`service-peripheral-services-first`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：CBService?。
返回值与错误：闭包返回CBService?；错误按父方法传播。
实现流程：按 identifier 或 UUID predicate 选出首个匹配对象。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：service。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)
完整签名：public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)
起止行/访问级别：L705-L732 / public
功能与设计目的：先确认当前 service/代次；将 channel UUID 映射为特征，另取 UUID 0004 固件特征；二次代次校验后提交。
输入参数：_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：先确认当前 service/代次；将 channel UUID 映射为特征，另取 UUID 0004 固件特征；二次代次校验后提交。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connectionGeneration, charsDiscovered, pendingCharacteristicsGeneration, firmwareChar。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard self.peripheral === peripheral, connected, self.service === service,；guard let generation else { return }；if ch.uuid == CBUUID(string: "0004") { fw = ch }。
算法及性能：按源码循环逐项处理，时间随循环项数线性增长；单项状态读写O(1)。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-generation-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-generation-lock-withlock#closure#closure()#callsite#let generation = lock.withLock
完整签名：closure()
起止行/访问级别：L706-L711 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-generation-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)`；调用点语义：`let-generation-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：UInt64?。
返回值与错误：闭包返回UInt64?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, pendingCharacteristicsGeneration。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, connected, self.service === service,。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-accepted-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-accepted-lock-withlock#closure#closure()#callsite#let accepted = lock.withLock
完整签名：closure()
起止行/访问级别：L721-L729 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-accepted-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)`；调用点语义：`let-accepted-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：Bool。
返回值与错误：闭包返回Bool；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, service, chars, connectionGeneration, charsDiscovered, firmwareChar。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard connectionGeneration == generation, self.peripheral === peripheral, self.service === service else {。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-shortuuid-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.shortUUID(_:)#method#private func shortUUID(_ ch: MibleChannel) -> String
完整签名：private func shortUUID(_ ch: MibleChannel) -> String
起止行/访问级别：L734-L737 / private
功能与设计目的：把 MibleChannel.rawValue 格式化为四位大写十六进制 UUID。
输入参数：_ ch: MibleChannel
返回值与错误：不抛Swift错误；返回String。
实现流程：把 MibleChannel.rawValue 格式化为四位大写十六进制 UUID。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatenotificationstatefor-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificationStateFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?)
完整签名：public func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?)
起止行/访问级别：L739-L757 / public
功能与设计目的：仅处理当前 pending channel/characteristic/generation；写 notifyState/errors/activeNotify 并清 pending；错误时记日志。
输入参数：_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：仅处理当前 pending channel/characteristic/generation；写 notifyState/errors/activeNotify 并清 pending；错误时记日志。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, notifyState, notifyErrors, activeNotify, pendingNotify。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard let ch = channel(of: characteristic) else { return }；guard self.peripheral === peripheral,；if error == nil && characteristic.isNotifying {。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)
完整签名：public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)
起止行/访问级别：L759-L780 / public
功能与设计目的：忽略错误/无值；先确认当前连接；固件 characteristic 写 firmwareValue/done；其他值只在 activeNotify 代次与对象匹配时转发。
输入参数：_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：忽略错误/无值；先确认当前连接；固件 characteristic 写 firmwareValue/done；其他值只在 activeNotify 代次与对象匹配时转发。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connectionGeneration, firmwareValue, firmwareDone；回调：onNotification。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard error == nil, let data = characteristic.value else { return }；guard self.peripheral === peripheral, connected else { return nil }；guard let (generation, fw, fwGeneration) = values else { return }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-let-values-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-values-lock-withlock#closure#closure()#callsite#let values = lock.withLock
完整签名：closure()
起止行/访问级别：L763-L766 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-values-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)`；调用点语义：`let-values-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：(UInt64, CBCharacteristic?, UInt64?)?。
返回值与错误：闭包返回(UInt64, CBCharacteristic?, UInt64?)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, connected else { return nil }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@lock-withlock#closure#closure()#callsite#lock.withLock
完整签名：closure()
起止行/访问级别：L769-L773 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)`；调用点语义：`lock-withlock`；触发条件：父实现体执行该调用点；捕获值：UInt8；闭包结果：Void。
返回值与错误：闭包返回Void；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, connectionGeneration, firmwareValue, firmwareDone。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：父实现体条件：guard self.peripheral === peripheral, connectionGeneration == generation else { return }。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-let-active-lock-withlock-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-active-lock-withlock#closure#closure()#callsite#let active = lock.withLock
完整签名：closure()
起止行/访问级别：L777-L777 / closure（父访问级别：public）
父实现体/捕获关系：src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)；语法位置：CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-active-lock-withlock；触发条件由调用点决定；输入：无显式参数。；状态变化：在 NSLock 临界区读取或更新父实现体中的状态字段。
功能与设计目的：在 NSLock 临界区读取或更新父实现体中的状态字段。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)`；调用点语义：`let-active-lock-withlock`；触发条件：父实现体执行该调用点；捕获值：ch；闭包结果：(UInt64, CBCharacteristic)?。
返回值与错误：闭包返回(UInt64, CBCharacteristic)?；错误按父方法传播。
实现流程：在 NSLock 临界区读取或更新父实现体中的状态字段。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, activeNotify。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didwritevaluefor-error-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.peripheral(_:didWriteValueFor:error:)#method#public func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?)
完整签名：public func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?)
起止行/访问级别：L782-L791 / public
功能与设计目的：仅接受当前外设/代次/特征写回调；计数并保存错误摘要。
输入参数：_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?
返回值与错误：无返回值；不抛Swift错误。
实现流程：仅接受当前外设/代次/特征写回调；计数并保存错误摘要。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：写入/清理字段：peripheral, writeDone, writeErrors, pendingWriteGeneration, pendingWriteCharacteristic。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：源码分支：guard self.peripheral === peripheral,；if let e = error { writeErrors.append(Self.errorSummary(e)) }。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.errorSummary(_:)#method#private static func errorSummary(_ error: Error) -> String
完整签名：private static func errorSummary(_ error: Error) -> String
起止行/访问级别：L793-L796 / private
功能与设计目的：把 NSError 转为 domain 与 code。
输入参数：_ error: Error
返回值与错误：不抛Swift错误；返回String。
实现流程：把 NSError 转为 domain 与 code。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：无共享状态读写。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：单次字段读写/比较O(1)；异步系统等待时间见本文件生命周期说明。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.channel(of:)#method#private func channel(of characteristic: CBCharacteristic) -> MibleChannel?
完整签名：private func channel(of characteristic: CBCharacteristic) -> MibleChannel?
起止行/访问级别：L798-L802 / private
功能与设计目的：锁内按 CBCharacteristic 对象身份在 chars 中查 MibleChannel。
输入参数：of characteristic: CBCharacteristic
返回值与错误：不抛Swift错误；返回MibleChannel?。
实现流程：锁内按 CBCharacteristic 对象身份在 chars 中查 MibleChannel。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock, chars。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：无额外条件分支；按签名参数和当前字段执行。
算法及性能：按源码循环逐项处理，时间随循环项数线性增长；单项状态读写O(1)。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.channel(of:).$defer#nested_function#lock.lock(); defer
完整签名：lock.lock(); defer
起止行/访问级别：L799-L799 / nested_function（父访问级别：private）
父实现体：CBMibleLink: CBPeripheralDelegate.channel(of:)；语法位置为 defer；离开作用域时执行。
功能与设计目的：channel(of:)按特征对象身份查找对应MibleChannel，并由defer释放NSLock。
输入参数：父实现体Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink: CBPeripheralDelegate.channel(of:)#method#private func channel(of characteristic: CBCharacteristic) -> MibleChannel?`；调用点语义：`$defer`；触发条件：父实现体执行该调用点；捕获值：无显式捕获列表；读取闭包源码行段中的局部值/实例字段；闭包结果：MibleChannel?。
返回值与错误：MibleChannel?；不抛错；未匹配返回nil。
实现流程：channel(of:)按特征对象身份查找对应MibleChannel，并由defer释放NSLock。
调用关系：框架动态调用：CoreBluetooth delegate。直接被调者：当前索引实现体中未找到；直接CoreBluetooth/Foundation API按实现流程记录。。
状态与副作用：只读字段：lock。
并发及生命周期：CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
边界条件：由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
算法及性能：单次同步状态/回调操作O(1)；成本由父调用中的系统等待决定。
需求及验证证据：R-03；未找到本实现的GATT/连接生命周期测试；CuktechBle现存测试只覆盖MiBeacon解析；本轮未执行测试。

## 状态读取锁释放实现体

<a id="sym-cbmiblelink-cbmiblelink-preferredidentifier-defer-nested-function-sig1"></a>
### `CBMibleLink.preferredIdentifier.$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.preferredIdentifier.$defer#nested_function#get`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:93`：`get { lock.lock(); defer { lock.unlock() }; return preferred }`  
**父实现体：** `CBMibleLink.preferredIdentifier`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.preferredIdentifier#setter#public var preferredIdentifier: UUID? { get set }`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** preferredIdentifier getter读取preferred后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readfirmwaredone-defer-nested-function-sig1"></a>
### `CBMibleLink.readFirmwareDone().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmwareDone().$defer#nested_function#private func readFirmwareDone() -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:383`：`private func readFirmwareDone() -> Bool { lock.lock(); defer { lock.unlock() }; return firmwareDone }`  
**父实现体：** `CBMibleLink.readFirmwareDone()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFirmwareDone()#method#private func readFirmwareDone() -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readFirmwareDone读取firmwareDone后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readstate-defer-nested-function-sig1"></a>
### `CBMibleLink.readState().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState().$defer#nested_function#private func readState() -> CBManagerState`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:505`：`private func readState() -> CBManagerState { lock.lock(); defer { lock.unlock() }; return centralState }`  
**父实现体：** `CBMibleLink.readState()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readState()#method#private func readState() -> CBManagerState`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readState读取centralState后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readfound-defer-nested-function-sig1"></a>
### `CBMibleLink.readFound().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFound().$defer#nested_function#private func readFound() -> CBPeripheral?`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:510`：`private func readFound() -> CBPeripheral? { lock.lock(); defer { lock.unlock() }; return found }`  
**父实现体：** `CBMibleLink.readFound()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readFound()#method#private func readFound() -> CBPeripheral?`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readFound读取found后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readconnected-defer-nested-function-sig1"></a>
### `CBMibleLink.readConnected().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnected().$defer#nested_function#private func readConnected() -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:511`：`private func readConnected() -> Bool { lock.lock(); defer { lock.unlock() }; return connected }`  
**父实现体：** `CBMibleLink.readConnected()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnected()#method#private func readConnected() -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readConnected读取connected后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readservicesdiscovered-defer-nested-function-sig1"></a>
### `CBMibleLink.readServicesDiscovered().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readServicesDiscovered().$defer#nested_function#private func readServicesDiscovered() -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:512`：`private func readServicesDiscovered() -> Bool { lock.lock(); defer { lock.unlock() }; return servicesDiscovered }`  
**父实现体：** `CBMibleLink.readServicesDiscovered()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readServicesDiscovered()#method#private func readServicesDiscovered() -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readServicesDiscovered读取servicesDiscovered后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readcharsdiscovered-defer-nested-function-sig1"></a>
### `CBMibleLink.readCharsDiscovered().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharsDiscovered().$defer#nested_function#private func readCharsDiscovered() -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:513`：`private func readCharsDiscovered() -> Bool { lock.lock(); defer { lock.unlock() }; return charsDiscovered }`  
**父实现体：** `CBMibleLink.readCharsDiscovered()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readCharsDiscovered()#method#private func readCharsDiscovered() -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readCharsDiscovered读取charsDiscovered后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readservice-defer-nested-function-sig1"></a>
### `CBMibleLink.readService().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readService().$defer#nested_function#private func readService() -> CBService?`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:514`：`private func readService() -> CBService? { lock.lock(); defer { lock.unlock() }; return service }`  
**父实现体：** `CBMibleLink.readService()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readService()#method#private func readService() -> CBService?`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readService读取service后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readnotify-defer-nested-function-sig1"></a>
### `CBMibleLink.readNotify(_:).$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotify(_:).$defer#nested_function#private func readNotify(_ ch: MibleChannel) -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:515`：`private func readNotify(_ ch: MibleChannel) -> Bool { lock.lock(); defer { lock.unlock() }; return notifyState[ch] ?? false }`  
**父实现体：** `CBMibleLink.readNotify(_:)`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotify(_:)#method#private func readNotify(_ ch: MibleChannel) -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readNotify读取notifyState[ch]或false后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readnotifypending-defer-nested-function-sig1"></a>
### `CBMibleLink.readNotifyPending(_:).$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyPending(_:).$defer#nested_function#private func readNotifyPending(_ ch: MibleChannel) -> Bool`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:516`：`private func readNotifyPending(_ ch: MibleChannel) -> Bool { lock.lock(); defer { lock.unlock() }; return pendingNotify[ch] != nil }`  
**父实现体：** `CBMibleLink.readNotifyPending(_:)`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyPending(_:)#method#private func readNotifyPending(_ ch: MibleChannel) -> Bool`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readNotifyPending检查pendingNotify[ch]后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readnotifyerror-defer-nested-function-sig1"></a>
### `CBMibleLink.readNotifyError(_:).$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyError(_:).$defer#nested_function#private func readNotifyError(_ ch: MibleChannel) -> String?`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:517`：`private func readNotifyError(_ ch: MibleChannel) -> String? { lock.lock(); defer { lock.unlock() }; return notifyErrors.removeValue(forKey: ch) }`  
**父实现体：** `CBMibleLink.readNotifyError(_:)`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readNotifyError(_:)#method#private func readNotifyError(_ ch: MibleChannel) -> String?`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readNotifyError移除并返回notifyErrors[ch]后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readwritedone-defer-nested-function-sig1"></a>
### `CBMibleLink.readWriteDone().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readWriteDone().$defer#nested_function#private func readWriteDone() -> Int`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:518`：`private func readWriteDone() -> Int { lock.lock(); defer { lock.unlock() }; return writeDone }`  
**父实现体：** `CBMibleLink.readWriteDone()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readWriteDone()#method#private func readWriteDone() -> Int`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readWriteDone读取writeDone后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readconnectiongeneration-defer-nested-function-sig1"></a>
### `CBMibleLink.readConnectionGeneration().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectionGeneration().$defer#nested_function#private func readConnectionGeneration() -> UInt64`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:558`：`private func readConnectionGeneration() -> UInt64 { lock.lock(); defer { lock.unlock() }; return connectionGeneration }`  
**父实现体：** `CBMibleLink.readConnectionGeneration()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectionGeneration()#method#private func readConnectionGeneration() -> UInt64`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readConnectionGeneration读取connectionGeneration后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。

<a id="sym-cbmiblelink-cbmiblelink-readconnectfailure-defer-nested-function-sig1"></a>
### `CBMibleLink.readConnectFailure().$defer`（defer 执行体）

**Symbol_ID：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectFailure().$defer#nested_function#private func readConnectFailure() -> String?`  
**实现类型：** 索引分类为 `nested_function`；Swift 语义为父 getter/method 中的 defer 执行体。  
**源码：** `src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift:559`：`private func readConnectFailure() -> String? { lock.lock(); defer { lock.unlock() }; return connectFailure }`  
**父实现体：** `CBMibleLink.readConnectFailure()`；父 Symbol_ID：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#CBMibleLink.readConnectFailure()#method#private func readConnectFailure() -> String?`  
**输入与输出：** 无参数、无返回值、不抛错。  
**功能与实现：** readConnectFailure读取connectFailure后释放锁。该执行体仅调用 `lock.unlock()`；受保护字段的处理由父实现体完成。  
**触发条件：** 父实现体执行到 defer 后登记；父作用域退出时运行，包括带返回值的 return 路径。  
**调用关系：** 由父实现体隐式执行，不是外部入口。  
**副作用：** 释放 `lock`；不另行读取或写入业务状态。  
**并发及生命周期：** 与父实现体的 `lock.lock()` 配对，在同一同步作用域执行；没有独立 Task、取消或超时。  
**算法及性能：** 一次锁释放，O(1)；未单独量测。  
**需求及验证：** R-03；当前静态源码说明，本轮未进行 BLE 运行或真机验证。
