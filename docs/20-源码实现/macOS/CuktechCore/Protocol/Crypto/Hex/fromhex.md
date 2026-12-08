<a id="sym-hex-array-where-element-uint8-fromhex-method-sig1"></a>
# `Array where Element == UInt8.fromHex(_:)`

**签名：** `public static func fromHex(_ string: String) -> [UInt8]`<br>
**源码：** [Hex.swift:5–16](../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/Hex.swift#L5-L16)

**职责：** 解码十六进制字节串。
**结果：** 返回成功解析的字节数组；无错误通道。；CSV 返回语义：[UInt8]
**状态 / 副作用：** 分配本地数组。
**边界：** 无效片段跳过；奇数尾字符单独尝试；空串为空数组。

```mermaid
flowchart TD
    N0["预留一半长度"]
    N1["从首字符以两字符步进"]
    N2["成功解析时追加字节"]
    N3["继续至尾"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
