<a id="sym-appsettings-appsettings-init-initializer-sig1"></a>
# `AppSettings.init()`

**签名：** `public init()`<br>
**源码：** [AppSettings.swift:71–71](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L71-L71)

**职责：** 创建采用属性声明默认值的空 AppSettings。
**结果：** 初始化 AppSettings；不抛错。

**流程：** 空初始化器；所有 stored properties 使用声明默认值。
**状态 / 副作用：** 建立值类型字段；不访问磁盘。
**边界：** 默认 pollInterval=2、chartSeconds=60、privacyAccepted=false、fixedMenuBarWidth=true、glassPanel=false 等由属性声明给定。
