<a id="sym-traycontroller-traycontroller-wirepanel-method-sig1"></a>
# `TrayController.wirePanel()`

**签名：** `private func wirePanel()`<br>
**源码：** [TrayController.swift:617–693](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L617-L693)

**职责：** 把 PanelModel 动作接回设备、设置、曲线与采集流程。
**状态 / 副作用：** 为 PanelModel 写大量 escaping 闭包；设置初始显示值；成功保存后更新会话轮询等。
**边界：** 持久化失败时将对应值还原到 settings 或写错误。
**并发：** 闭包由 panel.model 持有并弱捕获 controller；BLE 方法通过 Task 异步。

```mermaid
flowchart TD
    N0["绑定配对/增删改选设备、控制、退出"]
    N1["初始化轮询/曲线/展示/报告设置"]
    N2["分别绑定持久化回调"]
    N3["连接关于/设置/采集动作"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [panel-model-onpair](wirepanel/closures/panel-model-onpair.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpair-closure-sig1)
- [panel-model-onadddevice](wirepanel/closures/panel-model-onadddevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onadddevice-closure-sig1)
- [panel-model-onselectdevice](wirepanel/closures/panel-model-onselectdevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onselectdevice-closure-sig1)
- [panel-model-ontoggledevice](wirepanel/closures/panel-model-ontoggledevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ontoggledevice-closure-sig1)
- [panel-model-onrenamedevice](wirepanel/closures/panel-model-onrenamedevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onrenamedevice-closure-sig1)
- [panel-model-onforgetdevice](wirepanel/closures/panel-model-onforgetdevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onforgetdevice-closure-sig1)
- [panel-model-onreconnect](wirepanel/closures/panel-model-onreconnect.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onreconnect-closure-sig1)
- [panel-model-onquit](wirepanel/closures/panel-model-onquit.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onquit-closure-sig1)
- [panel-model-onsetport](wirepanel/closures/panel-model-onsetport.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetport-closure-sig1)
- [panel-model-onsetscene](wirepanel/closures/panel-model-onsetscene.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetscene-closure-sig1)
- [panel-model-oncapturereportorderchanged](wirepanel/closures/panel-model-oncapturereportorderchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-oncapturereportorderchanged-closure-sig1)
- [panel-model-ondevicepresentationchanged](wirepanel/closures/panel-model-ondevicepresentationchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ondevicepresentationchanged-closure-sig1)
- [panel-model-onchartsecondschanged](wirepanel/closures/panel-model-onchartsecondschanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onchartsecondschanged-closure-sig1)
- [panel-model-onshowabout](wirepanel/closures/panel-model-onshowabout.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowabout-closure-sig1)
- [panel-model-onshowsettings](wirepanel/closures/panel-model-onshowsettings.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowsettings-closure-sig1)
- [panel-model-onpollintervalchanged](wirepanel/closures/panel-model-onpollintervalchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpollintervalchanged-closure-sig1)
- [panel-model-onstartcapture](wirepanel/closures/panel-model-onstartcapture.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstartcapture-closure-sig1)
- [panel-model-onstopcapture](wirepanel/closures/panel-model-onstopcapture.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstopcapture-closure-sig1)

## 相关实现
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
- 被调者：[TrayController.addDevice()](adddevice.md#sym-traycontroller-traycontroller-adddevice-method-sig1)
- 被调者：[TrayController.reconnect()](reconnect.md#sym-traycontroller-traycontroller-reconnect-method-sig1)
- 被调者：[TrayController.runWizard()](runwizard.md#sym-traycontroller-traycontroller-runwizard-method-sig1)
- 被调者：[TrayController.showSettings()](showsettings.md#sym-traycontroller-traycontroller-showsettings-method-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onadddevice](wirepanel/closures/panel-model-onadddevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onadddevice-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged](wirepanel/closures/panel-model-oncapturereportorderchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-oncapturereportorderchanged-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onchartsecondschanged](wirepanel/closures/panel-model-onchartsecondschanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onchartsecondschanged-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged](wirepanel/closures/panel-model-ondevicepresentationchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ondevicepresentationchanged-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onforgetdevice](wirepanel/closures/panel-model-onforgetdevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onforgetdevice-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onpair](wirepanel/closures/panel-model-onpair.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpair-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onpollintervalchanged](wirepanel/closures/panel-model-onpollintervalchanged.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpollintervalchanged-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onquit](wirepanel/closures/panel-model-onquit.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onquit-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onreconnect](wirepanel/closures/panel-model-onreconnect.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onreconnect-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onrenamedevice](wirepanel/closures/panel-model-onrenamedevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onrenamedevice-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onselectdevice](wirepanel/closures/panel-model-onselectdevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onselectdevice-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onsetport](wirepanel/closures/panel-model-onsetport.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetport-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onsetscene](wirepanel/closures/panel-model-onsetscene.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetscene-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onshowabout](wirepanel/closures/panel-model-onshowabout.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowabout-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onshowsettings](wirepanel/closures/panel-model-onshowsettings.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowsettings-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onstartcapture](wirepanel/closures/panel-model-onstartcapture.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstartcapture-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-onstopcapture](wirepanel/closures/panel-model-onstopcapture.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstopcapture-closure-sig1)
- 被调者：[TrayController.wirePanel().closure@panel-model-ontoggledevice](wirepanel/closures/panel-model-ontoggledevice.md#sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ontoggledevice-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.init(settings:)"]
    N0 --> THIS
    N1["TrayController.addDevice()"]
    THIS --> N1
    N2["TrayController.reconnect()"]
    THIS --> N2
    N3["TrayController.runWizard()"]
    THIS --> N3
    N4["TrayController.showSettings()"]
    THIS --> N4
    THIS["TrayController.wirePanel()"]
```
