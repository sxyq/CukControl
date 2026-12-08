<a id="sym-models-wattstyle-text-method-sig1"></a>
# `WattStyle.text(_:)`

**签名：** `public static func text(_ w: Double) -> String`<br>
**源码：** [Models.swift:47–47](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L47-L47)

**职责：** 功率数字附 W 单位。
**结果：** String；不抛错。；CSV 返回语义：String

**流程：** 调用 format，再拼接 W。
**状态 / 副作用：** 分配字符串。
**边界：** 沿用 format 的 100 W 阈值。

## 相关实现
- 调用者：[DeviceSnapshot.rowWattsText(_:)](../DeviceSnapshot/rowwattstext.md#sym-models-devicesnapshot-rowwattstext-method-sig1)
- 调用者：[DeviceSnapshot.totalText](../DeviceSnapshot/totaltext.md#sym-models-devicesnapshot-totaltext-getter-sig1)
- 调用者：[TrayController.updateTitle(force:)](../../../../../CuktechTray/App/TrayController/TrayController/updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)
- 被调者：[WattStyle.format(_:)](format.md#sym-models-wattstyle-format-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.rowWattsText(_:)"]
    N0 --> THIS
    N1["DeviceSnapshot.totalText"]
    N1 --> THIS
    N2["TrayController.updateTitle(force:)"]
    N2 --> THIS
    N3["WattStyle.format(_:)"]
    THIS --> N3
    THIS["WattStyle.text(_:)"]
```

**测试：** [testWattTextFormat · ModelsTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/ModelsTests.swift)
