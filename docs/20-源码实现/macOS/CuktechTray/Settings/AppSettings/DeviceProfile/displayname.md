<a id="sym-appsettings-deviceprofile-displayname-getter-sig1"></a>
# `DeviceProfile.displayName`

**签名：** `var displayName: String { get }`<br>
**源码：** [AppSettings.swift:12–12](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L12-L12)

**职责：** 为未命名设备提供默认产品名。
**结果：** String；`name` 非空时原样返回，否则为 `CUKTECH 10 Ultra`。

**流程：** 判断 `name.isEmpty` 并选择名称。
**状态 / 副作用：** 无写入。
**边界：** 仅空字符串触发产品名默认值；不裁剪空白。
