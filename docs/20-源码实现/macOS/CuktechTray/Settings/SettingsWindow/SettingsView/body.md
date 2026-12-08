<a id="sym-settingswindow-settingsview-body-getter-sig1"></a>
# `SettingsView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [SettingsWindow.swift:108–165](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L108-L165)

**职责：** 组装窗口标题、滚动内容和底部操作；设备地址为空时隐藏设备定时和设备控制分区。
**状态 / 副作用：** 源码可见写入/调用：get: { panel.classicDeviceView }, set: { panel.setClassicDeviceView($0) }；if let address = model.deviceAddress {
**边界：** if let address = model.deviceAddress {

```mermaid
flowchart TD
    N0["先构建 header"]
    N1["滚动区显示本机显示选择"]
    N2["有设备地址时显示 ClockScheduleView 和四个设备设置分区"]
    N3["底部放关闭按钮"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)

## 相关实现
- 被调者：[SettingsView.body.closure@vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)
- 被调者：[SettingsView.section](section.md#sym-settingswindow-settingsview-section-method-sig1)
