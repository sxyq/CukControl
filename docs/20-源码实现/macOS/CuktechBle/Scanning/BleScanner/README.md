# `BleScanner.swift`

源码：`src/macos/Sources/CuktechBle/Scanning/BleScanner.swift`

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

## 类型
- [BleScanner](BleScanner/README.md)
- [BleFoundDevice](BleFoundDevice/README.md)
