<a id="sym-micrypto-micrypto-generatedeviceid-method-sig1"></a>
# `MiCrypto.generateDeviceId()`

**签名：** `public static func generateDeviceId() -> String`<br>
**源码：** [MiCrypto.swift:78–78](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L78-L78)

**职责：** 生成 16 位小写字母数字设备 ID。
**结果：** 调用 randomString(deviceIdChars,16)。
**状态 / 副作用：** 随机数生成。
**边界：** 输出长度固定 16。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 被调者：[MiCrypto.randomString(_:_:)](randomstring.md#sym-micrypto-micrypto-randomstring-method-sig1)
