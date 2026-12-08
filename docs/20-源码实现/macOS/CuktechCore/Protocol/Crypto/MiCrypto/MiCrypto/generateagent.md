<a id="sym-micrypto-micrypto-generateagent-method-sig1"></a>
# `MiCrypto.generateAgent()`

**签名：** `public static func generateAgent() -> String`<br>
**源码：** [MiCrypto.swift:74–76](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L74-L76)

**职责：** 生成参考 Android/MIIO User-Agent。
**结果：** 拼固定设备串及 11、6 位随机片段。
**状态 / 副作用：** 调用随机数生成。
**边界：** 随机字符来自 agentChars；长度模板固定。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 被调者：[MiCrypto.randomString(_:_:)](randomstring.md#sym-micrypto-micrypto-randomstring-method-sig1)
