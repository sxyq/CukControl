<a id="sym-jsonvalue-jsonvalue-intvalue-getter-sig1"></a>
# `JSONValue.intValue`

**签名：** `public var intValue: Int? { get }`<br>
**源码：** [JSONValue.swift:45–60](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L45-L60)

**职责：** 将 number/string/bool 转 Int。
**结果：** number 先 Int；否则以 POSIX Decimal 检整数及 Int64 边界；string 去空白解析；bool 映射 1/0。
**状态 / 副作用：** 失败、非整数、溢出返回 nil；小数只接受精确整数。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

```mermaid
flowchart TD
    N0["number 先 Int"]
    N1["否则以 POSIX Decimal 检整数及 Int64 边界"]
    N2["string 去空白解析"]
    N3["bool 映射 1/0"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
