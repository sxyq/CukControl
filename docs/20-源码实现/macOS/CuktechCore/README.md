# CuktechCore 源码实现

应用版本 0.3.1；本页导航至当前 Core 源码，更新时间 2026-12-22。需求入口见[源码映射](../../需求与源码映射.md)，运行样本见[性能索引](../../../30-性能/README.md)。


本模块包含 `src/macos/Sources/CuktechCore/` 下 18 个 Swift 文件。文件、类型和函数说明从下列目录进入；完整实现身份、源码行号、调用关系与需求映射见五张索引表。

## 文件

| 分组 | 实现文档 |
| --- | --- |
| Account | [HTTPTransport.swift](Account/HTTPTransport/README.md)、[JSONValue.swift](Account/JSONValue/README.md)、[XiaomiClient.swift](Account/XiaomiClient/README.md) |
| Device | [DeviceSettings.swift](Device/DeviceSettings/README.md) |
| History | [Capture.swift](History/Capture/README.md)、[CaptureArchiveReader.swift](History/CaptureArchiveReader/README.md)、[CaptureReport.swift](History/CaptureReport/README.md)、[PowerHistory.swift](History/PowerHistory/README.md) |
| Protocol / MIoT | [MiotCodec.swift](Protocol/MIoT/MiotCodec/README.md)、[Models.swift](Protocol/MIoT/Models/README.md) |
| Protocol / Crypto | [AES.swift](Protocol/Crypto/AES/README.md)、[CCM.swift](Protocol/Crypto/CCM/README.md)、[Hex.swift](Protocol/Crypto/Hex/README.md)、[MiCrypto.swift](Protocol/Crypto/MiCrypto/README.md)、[MibleCrypto.swift](Protocol/Crypto/MibleCrypto/README.md)、[MibleSession.swift](Protocol/Crypto/MibleSession/README.md) |
| App | [BuildInfo.swift](App/BuildInfo/README.md)、[LogFile.swift](App/LogFile/README.md) |

## Core 调用路径

```mermaid
flowchart LR
  QR[米家登录与设备 API] --> HTTP[HTTPTransport]
  QR --> MC[MiCrypto]
  QR --> JV[JSONValue]
  BLE[DeviceSession / CBMibleLink] --> MS[MibleSession]
  MS --> MC2[MibleCrypto]
  MS --> CCM[AESCCM / AES]
  MS --> MI[MiotCodec / Models]
  DS[DeviceSnapshot] --> PH[PowerHistory]
  DS --> CA[CaptureAccumulator]
  CA --> CR[CaptureResult / CSV]
  CR --> AR[CaptureArchiveReader]
  CR --> RP[CaptureReport]
```

## 需求与测试证据

- 需求编号依据 [需求与源码映射](../../需求与源码映射.md)：账户登录 R-02，BLE 认证与 MIoT R-03，实时读数 R-05，设备设置 R-08，曲线 R-10，采集与归档 R-11，本机日志 R-15。
- Core 当前 XCTest 文件为 `src/macos/Tests/CuktechCoreTests/` 下的 `CaptureTests.swift`、`DeviceSettingsTests.swift`、`GoldenVectorTests.swift`、`MiCryptoTests.swift`、`MibleSessionTests.swift`、`MiotCodecTests.swift`、`ModelsTests.swift`、`PowerHistoryTests.swift`、`SmokeTests.swift`、`XiaomiClientTests.swift`。
- 这些路径指向当前 Core XCTest 源码；运行结果记录在验证与待办台账。
