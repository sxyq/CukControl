<a id="sym-appsettings-deviceprofile-macbytes-getter-sig1"></a>
# `DeviceProfile.macBytes`

**签名：** `var macBytes: [UInt8]? { get }`<br>
**源码：** [AppSettings.swift:15–15](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L15-L15)

**职责：** 将保存的 MAC 文本解析为 6 个字节。
**结果：** [UInt8]?；格式非法或字节数不符返回 nil。

**流程：** 移除冒号后调用 `bytes(_:count:)`，目标字节数为 6。
**状态 / 副作用：** 无写入；分配解析后的字节数组。
**边界：** 只删除冒号；其它分隔符不在本属性处理。

## 相关实现
- 被调者：[DeviceProfile.bytes(_:count:)](bytes-count.md#sym-appsettings-deviceprofile-bytes-count-method-sig1)
