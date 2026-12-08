# CuktechCore 源码实现

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  


本目录逐文件对应 `src/macos/Sources/CuktechCore/` 下的 18 个 Swift 文件。实现条目的 Symbol_ID、doc_anchor、完整签名和源码行段按当前函数技术说明索引 CSV；属性清单与实现流程依据该提交源码。测试证据只指当前 `src/macos/Tests/` 中可定位的源码；本轮未运行 XCTest，执行结果未验证。

## 文件

| 分组 | 实现文档 |
| --- | --- |
| Account | [HTTPTransport.swift](Account/HTTPTransport.md)、[JSONValue.swift](Account/JSONValue.md)、[XiaomiClient.swift](Account/XiaomiClient.md) |
| Device | [DeviceSettings.swift](Device/DeviceSettings.md) |
| History | [Capture.swift](History/Capture.md)、[CaptureArchiveReader.swift](History/CaptureArchiveReader.md)、[CaptureReport.swift](History/CaptureReport.md)、[PowerHistory.swift](History/PowerHistory.md) |
| Protocol / MIoT | [MiotCodec.swift](Protocol/MIoT/MiotCodec.md)、[Models.swift](Protocol/MIoT/Models.md) |
| Protocol / Crypto | [AES.swift](Protocol/Crypto/AES.md)、[CCM.swift](Protocol/Crypto/CCM.md)、[Hex.swift](Protocol/Crypto/Hex.md)、[MiCrypto.swift](Protocol/Crypto/MiCrypto.md)、[MibleCrypto.swift](Protocol/Crypto/MibleCrypto.md)、[MibleSession.swift](Protocol/Crypto/MibleSession.md) |
| App | [BuildInfo.swift](App/BuildInfo.md)、[LogFile.swift](App/LogFile.md) |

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
- 文档中的“未见直接用例”表示在以上当前 Core 测试源码中未找到针对该实现体的直接断言；本仓库外调用者及测试执行结果均为未知。
