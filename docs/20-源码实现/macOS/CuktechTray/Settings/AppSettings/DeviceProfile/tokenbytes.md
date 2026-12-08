<a id="sym-appsettings-deviceprofile-tokenbytes-getter-sig1"></a>
# `DeviceProfile.tokenBytes`

**签名：** `var tokenBytes: [UInt8]? { get }`<br>
**源码：** [AppSettings.swift:16–16](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L16-L16)

**职责：** 将 token 文本解析为 12 个字节。
**结果：** [UInt8]?；格式非法或长度不符返回 nil。

**流程：** 裁去首尾空白后调用 `bytes(_:count:)`，目标字节数为 12。
**状态 / 副作用：** 无写入；分配解析后的字节数组。
**边界：** 首尾空白先删除；中间空格不删除。

## 相关实现
- 被调者：[DeviceProfile.bytes(_:count:)](bytes-count.md#sym-appsettings-deviceprofile-bytes-count-method-sig1)
