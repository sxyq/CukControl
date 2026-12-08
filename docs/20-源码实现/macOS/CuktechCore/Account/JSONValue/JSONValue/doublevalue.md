<a id="sym-jsonvalue-jsonvalue-doublevalue-getter-sig1"></a>
# `JSONValue.doubleValue`

**签名：** `public var doubleValue: Double? { get }`<br>
**源码：** [JSONValue.swift:62–69](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L62-L69)

**职责：** 把 number/string/bool 转 Double。
**结果：** number 直接解析；string 去空白解析；bool 转 1/0。
**状态 / 副作用：** 解析失败或其他 case 返回 nil；浮点精度受 Double 限制。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

```mermaid
flowchart TD
    N0["number 直接解析"]
    N1["string 去空白解析"]
    N2["bool 转 1/0"]
    N0 --> N1
    N1 --> N2
```
