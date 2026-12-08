<a id="sym-appsettings-appsettings-fileurl-getter-sig1"></a>
# `AppSettings.fileURL`

**签名：** `public static var fileURL: URL { get }`<br>
**源码：** [AppSettings.swift:118–118](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L118-L118)

**职责：** 派生配置 JSON 文件 URL。
**结果：** URL；不抛错。

**流程：** 在 directory 后追加 `config.json`。
**状态 / 副作用：** 无；不验证文件是否存在。
**边界：** 文件存在性由 load 检查，写入由 save 执行。
