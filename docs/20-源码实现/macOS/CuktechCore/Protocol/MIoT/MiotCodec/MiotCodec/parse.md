<a id="sym-miotcodec-miotcodec-parse-method-sig1"></a>
# `MiotCodec.parse(_:)`

**签名：** `public static func parse(_ pt: [UInt8]) -> MiotMessage?`<br>
**源码：** [MiotCodec.swift:120–169](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L120-L169)

**职责：** 校验并解析 MIoT 帧。
**结果：** 有效帧 MiotMessage；格式不符 nil；不抛错。；CSV 返回语义：MiotMessage?
**状态 / 副作用：** 只分配解码字段/值数组。
**边界：** 最短帧、长度、type、opcode、空 PIID16 推送均有明确分支；未知 opcode nil。
**并发：** 同步；Session 在异步链路调用。

```mermaid
flowchart TD
    N0["先验头/总长"]
    N1["读取 opcode 与 id"]
    N2["按 SET/GET/ACK/push/Result 解析长度/type/value"]
    N3["SET Result 回落响应解析"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[MibleSession.decodeInline(_:deadline:)](../../../Crypto/MibleSession/MibleSession/decodeinline-deadline.md#sym-miblesession-miblesession-decodeinline-deadline-method-sig1)
- 调用者：[MibleSession.drainDevicePush()](../../../Crypto/MibleSession/MibleSession/draindevicepush.md#sym-miblesession-miblesession-draindevicepush-method-sig1)
- 调用者：[MibleSession.drainPendingPushes()](../../../Crypto/MibleSession/MibleSession/drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)
- 被调者：[MiotCodec.hasValidCommandValue(type:length:)](hasvalidcommandvalue-type-length.md#sym-miotcodec-miotcodec-hasvalidcommandvalue-type-length-method-sig1)
- 被调者：[MiotCodec.hasValidResponseValue(type:length:)](hasvalidresponsevalue-type-length.md#sym-miotcodec-miotcodec-hasvalidresponsevalue-type-length-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.decodeInline(_:deadline:)"]
    N0 --> THIS
    N1["MibleSession.drainDevicePush()"]
    N1 --> THIS
    N2["MibleSession.drainPendingPushes()"]
    N2 --> THIS
    N3["MiotCodec.hasValidCommandValue(type:length:)"]
    THIS --> N3
    N4["MiotCodec.hasValidResponseValue(type:length:)"]
    THIS --> N4
    THIS["MiotCodec.parse(_:)"]
```
