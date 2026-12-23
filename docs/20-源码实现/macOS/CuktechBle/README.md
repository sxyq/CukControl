# CuktechBle 实现索引

应用版本 0.3.1；本页导航至当前 BLE 源码，更新时间 2026-12-22。当前运行／认证记录见[工程运行记录](../../../40-开发维护/工程运行记录.md)。

## 范围与身份

本模块包含 CoreBluetooth 连接、配对设备扫描和设备会话三条实现路径。每个源文件目录链接其类型导航和函数说明；完整身份、锚点、行号与调用关系集中在[函数技术说明索引](../../../00-总览/数据表/函数技术说明索引.csv)。协议认证依赖 CuktechCore 的 `MibleSession`，界面入口来自 `WizardWindow` 与 `TrayDevices`。

## 三文件职责

| 文件 | 职责 | 主要调用关系 |
| --- | --- | --- |
| [CBMibleLink.swift](Connection/CBMibleLink/README.md) | FE95 地址解析、CoreBluetooth 连接/GATT、通知与读写 | `DeviceSession` 建立连接；`MibleSession` 驱动订阅与加密写入 |
| [BleScanner.swift](Scanning/BleScanner/README.md) | 配对界面的附近设备扫描，不负责连接或认证 | `WizardModel` 启停扫描 |
| [DeviceSession.swift](Session/DeviceSession/README.md) | 连接会话、认证、轮询、设置、控制、采集与重连 | `TrayController` 启停；`ClockSchedule` 调用定时端口关闭 |

设备快照与逐端口历史各自沿既有处理链持续更新。`TrayController.apply(_:to:)` 无可见监测面板时不发布快照给 SwiftUI；BLE 会话与历史事件接收仍运行。当前安装版的设备状态以[运行记录](../../../40-开发维护/工程运行记录.md)中的最近 BLE 日志为准。

`BleScanner` 和 `CBMibleLink` 是两条独立扫描路径：配对列表由 `BleScanner` 维护；正式会话由 `CBMibleLink.connect` 扫描指定 MAC，并可用已知 `CBPeripheral.identifier` 接管系统现存连接。`BleFoundDevice.isCuktechCharger` 只提供产品号判断，扫描本身不按该属性过滤设备。

## 状态图

```mermaid
stateDiagram-v2
    [*] --> Stopped
    Stopped --> Connecting: DeviceSession.start
    Connecting --> BluetoothReady: central poweredOn
    Connecting --> Retry: Bluetooth error / timeout
    BluetoothReady --> ReuseConnected: identifier 匹配系统已连接外设
    BluetoothReady --> Scanning: 未找到可接管外设
    Scanning --> PeripheralFound: FE95 广播中的 MAC 匹配
    Scanning --> Retry: scanTimeout 到期
    PeripheralFound --> GATT: connect 完成或回调成功
    ReuseConnected --> GATT
    GATT --> Services: 发现 FE95 服务
    Services --> Characteristics: 发现通道与固件特征
    Characteristics --> Firmware: 固件读取尽力执行
    Firmware --> Authenticating: MibleSession 初始化并订阅认证通道
    Authenticating --> Authenticated: 认证结果 0x21 或 0x11，命令通道排空
    Authenticating --> Retry: 认证/传输错误
    Authenticated --> Polling: 轮询四个端口与设备状态
    Polling --> Capturing: capturePort 非空
    Capturing --> Polling: 完成、停止或断连
    Polling --> ReconnectWait: 正常断连，等待 0.8 秒
    Polling --> Retry: 轮询抛错
    ReconnectWait --> Connecting
    Retry --> AuthBackoff: MibleError.authentication
    Retry --> ShortBackoff: 其他错误
    AuthBackoff --> Connecting: 5/10/20/40/80 秒
    ShortBackoff --> Connecting: 2/4/8 秒
    Connecting --> Stopped: running=false 或 Task 已取消
    Polling --> Stopped: stop
    Capturing --> Stopped: stop
```

`DeviceSession.start` 在成功认证后把 `failures` 归零；正常断连走固定 0.8 秒路径，异常走 `backoffSeconds`。`backoffSeconds` 只把 `MibleError.authentication` 归为认证失败。

## 连接、认证、命令与通知时序

```mermaid
sequenceDiagram
    participant UI as TrayController / WizardModel
    participant DS as DeviceSession actor
    participant BL as CBMibleLink
    participant CB as CoreBluetooth
    participant DEV as 充电器
    participant MS as MibleSession

    UI->>DS: start()
    DS->>BL: connect(mac)
    BL->>CB: poweredOn 等待；retrieveConnectedPeripherals
    alt 可接管已知外设
        CB-->>BL: 已连接 CBPeripheral
    else 需要广播扫描
        BL->>CB: scanForPeripherals(FE95)
        CB-->>BL: didDiscover 广播 serviceData
        BL->>BL: parse 0xFE95 并匹配 MAC
        BL->>CB: connect(peripheral)
        CB-->>BL: didConnect
    end
    BL->>CB: discoverServices(FE95)
    CB-->>BL: didDiscoverServices
    BL->>CB: discoverCharacteristics(nil)
    CB-->>BL: didDiscoverCharacteristics
    DS->>BL: readFirmware()（尽力读取）
    DS->>MS: init(link, token)
    DS->>MS: 绑定 trace、onPush
    DS->>BL: 绑定 onNotification
    DS->>MS: authenticate()
    MS->>BL: subscribe cmdRecv/cmdSend/deviceInfo/authData
    MS->>BL: A4、密钥交换、CMD_LOGIN、随机数/HMAC
    MS->>BL: subscribe authCtrl；读取认证结果
    MS->>BL: 建立并排空命令通道
    MS-->>DS: authenticated=true 或抛错
    loop 轮询或用户命令
        DS->>MS: sendCommand(SIID/PIID)
        MS->>BL: encrypted write(cmdSend)
        BL->>CB: 分块 writeValue
        DEV-->>CB: cmdRecv notification
        CB-->>BL: didUpdateValueFor
        BL->>MS: onNotification -> handleNotification
        MS->>MS: 队列读、解密、匹配响应/分发 push
        MS-->>DS: MiotMessage
    end
    DEV-->>CB: 断连或蓝牙状态改变
    CB-->>BL: delegate disconnect/state 回调
    BL-->>DS: onDisconnect 经 Task 投递到 actor
    DS->>BL: dropConnection/shutdown
```

认证细节以当前 `MibleSession.authenticate` 源码为准：先订阅 `.cmdRecv`、`.cmdSend`、`.deviceInfo`、`.authData`，再执行 0xA4 初始化及 0xF2 占位回写；随后订阅 `.authCtrl`、发送登录/随机密钥，派生方向密钥并校验设备 HMAC，发送本机 HMAC，处理可选挑战应答，最后接受认证结果 0x21/0x11。认证成功后重置计数器并排空设备推送；`DeviceSession` 只有在 `authenticate()` 返回后才发布已连接状态。

## 超时与资源边界

| 操作 | 源码时限/行为 |
| --- | --- |
| `CBMibleLink.connect` 蓝牙初始化 | 30 秒；等待期间响应 `Task` 取消与连接代次变化 |
| 外设广播扫描 | 默认 20 秒；命中目标后停扫；扫描超时再尝试接管已连接外设 |
| 建立连接 / 服务发现 / 特征发现 | 15 秒 / 10 秒 / 10 秒 |
| 清理旧连接 | 发起取消并最多等待 3 秒；超时后继续 |
| 固件读取、订阅/取消订阅、带响应写 | 默认 4 秒 / 5 秒 / 每块 4 秒 |
| 无响应写 | 按 CoreBluetooth 返回的写入长度切块，每块睡眠 20 毫秒 |
| 配对扫描 | 蓝牙状态最多等待 5 秒；扫描默认 8 秒，`WizardModel` 实际传 6 秒 |
| 常规轮询 | 初始 2 秒；`setPollInterval` 将传入值夹到 0.5–10 秒 |
| 四口采集 | 每轮目标 1 秒；每路 GET 等待 2 秒；全局 30 秒无数据或 30 秒无有效负载时结束 |

`CBMibleLink` 同时核对连接代次、外设与特征对象；`DeviceSession.withTransactionLock` 在 actor 重入期间串行执行设置和控制事务。

## 现存测试与证据

位于 `src/macos/Tests/CuktechBleTests/` 的现存测试文件为 `MiBeaconAdvertisementTests.swift`，包含四项真实用例：

| 测试 | 实际断言 |
| --- | --- |
| `testParsesBarePayload` | 裸 FE95 payload 解析出 MAC `AA:BB:CC:DD:EE:FF` 与 productId `0x660E` |
| `testParsesPayloadWithServiceUUIDPrefix` | 前缀 `95 FE` 的 payload 解析出同一 MAC 与 productId |
| `testRejectsWhenMacBitIsClear` | 帧控制 bit4 未置位时返回 `nil` |
| `testRejectsTruncatedPayload` | 截断与空数据返回 `nil` |

这些断言覆盖 `MiBeaconAdvertisement.parse` 和解析结果的 `macString`；没有现存 BLE 扫描、CoreBluetooth 回调、GATT 或 `DeviceSession` 测试。本轮未执行测试，文档结论来自逐文件源码和上述真实测试源。

`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift` 另有协议层用例：

| 测试 | 实际断言 |
| --- | --- |
| `testFullAuthAndGet` | 认证成功、认证结果已发送，GET 返回正确 MIoT 标识及端口电压/电流/功率。 |
| `testWrongTokenFailsAtDeviceHmac` | 错误 token 在设备 HMAC 校验失败，session 未认证。 |
| `testPortPushIsParsedAndDeliveredWhileReading` | 读取期间 push 的 opcode、typeId 与 payload 被交付。 |
| `testEmptyPortSwitchPushIsDeliveredWhileReading` | 读取期间空值 PIID16 push 被交付，且读响应仍返回。 |

这些用例测试 `MibleSession` 协议处理，不执行真实 CoreBluetooth/GATT 生命周期或 `DeviceSession` 状态逻辑。

## 待确认

1. 目标 macOS 设备上的授权弹窗、实际 GATT 服务/特征、固件差异、认证与断连回调时序均无本轮运行记录；实际设备运行结果未知。

