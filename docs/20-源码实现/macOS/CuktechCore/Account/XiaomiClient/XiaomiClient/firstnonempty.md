<a id="sym-xiaomiclient-xiaomiclient-firstnonempty-method-sig1"></a>
# `XiaomiClient.firstNonEmpty(_:_:)`

**签名：** `static func firstNonEmpty(_ object: [String: Any], _ names: [String]) -> String?`<br>
**源码：** [XiaomiClient.swift:627–635](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L627-L635)

**职责：** 按候选名取首个字符串或 NSNumber。
**结果：** 顺序遍历；非空 String 原样返回，NSNumber 转 stringValue。
**边界：** 空字符串跳过；O(m)。

## 相关实现
- 调用者：[XiaomiClient.loadSession(from:)](loadsession-from.md#sym-xiaomiclient-xiaomiclient-loadsession-from-method-sig1)
