<a id="sym-appsettings-appsettings-save-method-sig1"></a>
# `AppSettings.save()`

**签名：** `public func save() throws`<br>
**源码：** [AppSettings.swift:126–141](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L126-L141)

**职责：** 将当前设置以兼容旧字段的 JSON 写入用户配置目录。
**状态 / 副作用：** 创建/更新配置目录和 config.json；修改目录/文件 POSIX 权限；不修改当前值类型实例。
**边界：** 兼容旧字段仅在 devices.first 存在时更新；空 devices 时保留 self 的旧字段。
**并发：** 同步文件系统与 JSON 编码调用；无 actor/任务隔离。

```mermaid
flowchart TD
    N0["创建目录并设 0700"]
    N1["配置 prettyPrinted/sortedKeys"]
    N2["复制 self"]
    N3["若 devices 非空则将首个设备的 MAC/token/peripheralId 同步到旧版顶层字段"]
    N4["编码后原子写入 fileURL"]
    N5["最后将配置文件权限设 0600"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

**需求：** [R-15](../../../../../../10-需求/产品需求索引.md)
