<a id="sym-appsettings-appsettings-load-method-sig1"></a>
# `AppSettings.load()`

**签名：** `public static func load() throws -> AppSettings`<br>
**源码：** [AppSettings.swift:121–124](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L121-L124)

**职责：** 从 config.json 加载设置，不存在时返回默认配置。
**结果：** AppSettings；Data 读取或 JSON 解码错误通过 throws 传播。
**状态 / 副作用：** 读配置文件；不写文件。
**边界：** 仅文件不存在时返回默认值；已存在但无效的文件错误向调用者抛出。

```mermaid
flowchart TD
    N0["检查 fileURL.path 是否存在"]
    N1["不存在则调用默认初始化器"]
    N2["存在则读取 Data 并交给 JSONDecoder 解码"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[AppDelegate.applicationDidFinishLaunching(_:)](../../../App/CukControlApp/AppDelegate/applicationdidfinishlaunching.md#sym-cukcontrolapp-appdelegate-applicationdidfinishlaunching-method-sig1)

**需求：** [R-15](../../../../../../10-需求/产品需求索引.md)
