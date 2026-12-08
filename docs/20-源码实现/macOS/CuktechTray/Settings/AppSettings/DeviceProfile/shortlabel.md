<a id="sym-appsettings-deviceprofile-shortlabel-getter-sig1"></a>
# `DeviceProfile.shortLabel`

**签名：** `var shortLabel: String { get }`<br>
**源码：** [AppSettings.swift:14–14](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L14-L14)

**职责：** 组合展示名和 MAC 末五字符，供紧凑标题使用。
**结果：** String，格式为“展示名 · MAC 末五字符”。

**流程：** 取 MAC 后缀并插值拼接。
**状态 / 副作用：** 无写入。
**边界：** MAC 短于五字符时由 `suffix(5)` 返回实际可用后缀。
