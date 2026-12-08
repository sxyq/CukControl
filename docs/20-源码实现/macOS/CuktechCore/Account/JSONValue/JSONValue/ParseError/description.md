<a id="sym-jsonvalue-jsonvalue-parseerror-description-getter-sig1"></a>
# `JSONValue.ParseError.description`

**签名：** `public var description: String { get }`<br>
**源码：** [JSONValue.swift:148–154](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L148-L154)

**职责：** 把 ParseError 转为中文文本。
**结果：** 按错误 case 生成描述，字符索引为解析 byte offset。
**状态 / 副作用：** 返回 String。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
