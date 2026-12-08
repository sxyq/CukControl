<a id="sym-xiaomiclient-xiaomiclient-isloggedin-getter-sig1"></a>
# `XiaomiClient.isLoggedIn`

**签名：** `public var isLoggedIn: Bool { get }`<br>
**源码：** [XiaomiClient.swift:146–148](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L146-L148)

**职责：** 合取检查 userId/ssecurity/serviceToken 是否有效。
**结果：** 调用 hasValue 三次。
**边界：** 空、0、false 视为无值；O(1)。
**并发：** 同步 actor 隔离实现。

## 相关实现
- 被调者：[XiaomiClient.hasValue(_:)](hasvalue.md#sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1)
