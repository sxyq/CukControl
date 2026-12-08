<a id="sym-appsettings-appsettings-directory-getter-sig1"></a>
# `AppSettings.directory`

**签名：** `public static var directory: URL { get }`<br>
**源码：** [AppSettings.swift:113–116](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L113-L116)

**职责：** 定位当前用户的 CuktechTray Application Support 目录。
**结果：** URL；不访问磁盘、不抛错。

**流程：** 取 FileManager 当前用户 home，追加 `Library/Application Support/CuktechTray` 并标记为目录。
**状态 / 副作用：** 无；仅构造 URL 值。
**边界：** 不创建目录；用户 home 由 Foundation 提供。

**需求：** [R-15](../../../../../../10-需求/产品需求索引.md)
