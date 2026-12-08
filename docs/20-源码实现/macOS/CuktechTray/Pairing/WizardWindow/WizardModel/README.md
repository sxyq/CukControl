# `WizardModel`

源码：[WizardWindow.swift:9–211](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L9-L211)

配对向导的数据源。四屏：认路 -> 扫码登录小米账号 -> 挑设备 -> 完成。 与 PanelModel 同一风格：不标 @MainActor，靠所有入口都在主线程（按钮回调、Task { @MainActor }）。

## 属性
- `step`
- `status`
- `error`
- `qrImage`
- `qrExpiresAt`
- `devices`
- `nearby`
- `scanning`
- `scanError`
- `busy`
- `manualMac`
- `manualToken`
- `doneText`
- `target`
- `onDone`
- `onClose`
- `log`
- `client`
- `scanner`
- `loginTask`
- `scanTask`

## 嵌套类型
- [Step](Step/README.md)

## 实现入口
- [prepare(target:onDone:)](prepare-target-ondone.md#sym-wizardwindow-wizardmodel-prepare-target-ondone-method-sig1)
- [beginLogin()](beginlogin.md#sym-wizardwindow-wizardmodel-beginlogin-method-sig1)
- [startScan()](startscan.md#sym-wizardwindow-wizardmodel-startscan-method-sig1)
- [rescan()](rescan.md#sym-wizardwindow-wizardmodel-rescan-method-sig1)
- [pick(_:)](pick.md#sym-wizardwindow-wizardmodel-pick-method-sig1)
- [submitManual()](submitmanual.md#sym-wizardwindow-wizardmodel-submitmanual-method-sig1)
- [close()](close.md#sym-wizardwindow-wizardmodel-close-method-sig1)
- [cancelLogin()](cancellogin.md#sym-wizardwindow-wizardmodel-cancellogin-method-sig1)
- [stopScan()](stopscan.md#sym-wizardwindow-wizardmodel-stopscan-method-sig1)
- [finish(_:)](finish.md#sym-wizardwindow-wizardmodel-finish-method-sig1)
