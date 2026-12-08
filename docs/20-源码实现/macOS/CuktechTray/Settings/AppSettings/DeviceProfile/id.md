<a id="sym-appsettings-deviceprofile-id-getter-sig1"></a>
# `DeviceProfile.id`

**签名：** `var id: String { get }`<br>
**源码：** [AppSettings.swift:11–11](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L11-L11)

**职责：** 以 MAC 字符串作为 Codable/Identifiable 设备资料的身份。
**结果：** String，直接返回 `mac`；无错误。

**流程：** 读取存储属性 `mac`。
**状态 / 副作用：** 无写入。
**边界：** MAC 格式不在此 getter 校验。
