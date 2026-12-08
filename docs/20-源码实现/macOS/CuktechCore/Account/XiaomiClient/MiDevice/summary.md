<a id="sym-xiaomiclient-midevice-summary-getter-sig1"></a>
# `MiDevice.summary`

**签名：** `public var summary: String { get }`<br>
**源码：** [XiaomiClient.swift:64–70](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L64-L70)

**职责：** 生成人类可读摘要。
**结果：** 依序加入非空 model/did、酷态科标记，以 · 拼接。
**状态 / 副作用：** 临时数组/字符串。
**边界：** 可能为空；O(m)。
**并发：** 同步 actor 隔离实现。
