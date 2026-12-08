# `CBMibleLink.swift`

源码：`src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift`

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
## 当前索引条目

## 类型
- [CBLinkError](CBLinkError/README.md)
- [CBMibleLink](CBMibleLink/README.md)
- [MiBeaconAdvertisement](MiBeaconAdvertisement/README.md)
