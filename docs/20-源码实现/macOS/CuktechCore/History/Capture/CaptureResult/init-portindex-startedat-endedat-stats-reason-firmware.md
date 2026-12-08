<a id="sym-capture-captureresult-init-portindex-startedat-endedat-stats-reason-firmware-initializer-sig1"></a>
# `CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmware:)`

**签名：** `public init(portIndex: Int, startedAt: Date, endedAt: Date, stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?)`<br>
**源码：** [Capture.swift:408–417](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L408-L417)

**职责：** 保存端口、日期、统计、结束原因和固件。
**结果：** 设置 portIndex；由 PortData.portName 推导 portName；赋其他字段。
**状态 / 副作用：** 初始化记录。
**边界：** 日期类型 Date；不检查时间顺序。

```mermaid
flowchart TD
    N0["设置 portIndex"]
    N1["由 PortData.portName 推导 portName"]
    N2["赋其他字段"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[PortData.portName(_:)](../../../Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
