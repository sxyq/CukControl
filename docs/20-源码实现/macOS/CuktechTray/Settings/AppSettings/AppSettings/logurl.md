<a id="sym-appsettings-appsettings-logurl-getter-sig1"></a>
# `AppSettings.logURL`

**签名：** `public static var logURL: URL { get }`<br>
**源码：** [AppSettings.swift:119–119](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L119-L119)

**职责：** 派生日志文件 URL。
**结果：** URL；不抛错。

**流程：** 在 directory 后追加 `tray.log`。
**状态 / 副作用：** 无；不创建文件或目录。
**边界：** 日志文件实际创建由 LogFile 调用方负责。
