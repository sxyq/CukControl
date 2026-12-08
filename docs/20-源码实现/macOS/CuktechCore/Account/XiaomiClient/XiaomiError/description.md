<a id="sym-xiaomiclient-xiaomierror-description-getter-sig1"></a>
# `XiaomiError.description`

**签名：** `public var description: String { get }`<br>
**源码：** [XiaomiClient.swift:81–90](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L81-L90)

**职责：** 将错误 case 转为中文说明。
**结果：** 按 case 格式化关联值或固定文本。
**边界：** 无恢复逻辑；O(1) 加输出长度。
**并发：** 同步 actor 隔离实现。
