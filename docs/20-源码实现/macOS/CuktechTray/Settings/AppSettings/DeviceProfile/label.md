<a id="sym-appsettings-deviceprofile-label-getter-sig1"></a>
# `DeviceProfile.label`

**签名：** `var label: String { get }`<br>
**源码：** [AppSettings.swift:13–13](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L13-L13)

**职责：** 组合设备展示名与完整 MAC，供选择界面展示。
**结果：** String，格式为“展示名 · MAC”。

**流程：** 插值拼接 `displayName` 和 `mac`。
**状态 / 副作用：** 无写入。
**边界：** 不验证或规范化 MAC。
