# `DeviceSession.swift`

源码：`src/macos/Sources/CuktechBle/Session/DeviceSession.swift`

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

## 类型
- [DeviceSession](DeviceSession/README.md)
