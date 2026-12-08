<a id="sym-appsettings-deviceprofile-bytes-count-method-sig1"></a>
# `DeviceProfile.bytes(_:count:)`

**签名：** `private static func bytes(_ hex: String, count: Int) -> [UInt8]?`<br>
**源码：** [AppSettings.swift:24–33](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L24-L33)

**职责：** 把指定长度的纯十六进制文本解码为字节数组。
**结果：** [UInt8]?；长度、字符或解码数目不符返回 nil；不抛错。
**状态 / 副作用：** 只读字符串并创建 UTF-8 字符数组、配对字节和输出数组。
**边界：** count 为负或长度非 2×count 时字符数条件失败；非法字符返回 nil。

```mermaid
flowchart TD
    N0["生成 UTF-8 字节"]
    N1["要求长度等于 `count * 2` 且每字符属于 0–9/A–F/a–f"]
    N2["按步长 2 解码为 UInt8"]
    N3["仅在解码数等于 count 时返回数组"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](bytes-count/closures.md)

## 相关实现
- 调用者：[DeviceProfile.macBytes](macbytes.md#sym-appsettings-deviceprofile-macbytes-getter-sig1)
- 调用者：[DeviceProfile.normalizedMac(_:)](normalizedmac.md#sym-appsettings-deviceprofile-normalizedmac-method-sig1)
- 调用者：[DeviceProfile.tokenBytes](tokenbytes.md#sym-appsettings-deviceprofile-tokenbytes-getter-sig1)
- 被调者：[DeviceProfile.bytes(_:count:).closure@chars-allsatisfy](bytes-count/closures.md#sym-appsettings-deviceprofile-bytes-count-closure-chars-allsatisfy-closure-sig1)
- 被调者：[DeviceProfile.bytes(_:count:).closure@let-pairs-stride-from-0-to-chars-count-by-2-compactmap](bytes-count/closures.md#sym-appsettings-deviceprofile-bytes-count-closure-let-pairs-stride-from-0-to-chars-count-by-2-compactmap-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceProfile.macBytes"]
    N0 --> THIS
    N1["DeviceProfile.normalizedMac(_:)"]
    N1 --> THIS
    N2["DeviceProfile.tokenBytes"]
    N2 --> THIS
    THIS["DeviceProfile.bytes(_:count:)"]
```
