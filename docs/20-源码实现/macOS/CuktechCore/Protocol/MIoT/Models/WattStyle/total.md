<a id="sym-models-wattstyle-total-method-sig1"></a>
# `WattStyle.total(_:)`

**签名：** `public static func total(_ w: Double) -> RGB`<br>
**源码：** [Models.swift:34–40](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L34-L40)

**职责：** 将总功率映射到全局状态色。
**结果：** RGB；不抛错。；CSV 返回语义：RGB

**流程：** 按 100、60、20、0.05 W 依序选择红、黄、绿、蓝、灰。
**边界：** >=100/60/20、>0.05；其余灰。

## 相关实现
- 调用者：[DeviceSnapshot.totalColor](../DeviceSnapshot/totalcolor.md#sym-models-devicesnapshot-totalcolor-getter-sig1)
- 调用者：[TrayController.updateTitle(force:)](../../../../../CuktechTray/App/TrayController/TrayController/updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.totalColor"]
    N0 --> THIS
    N1["TrayController.updateTitle(force:)"]
    N1 --> THIS
    THIS["WattStyle.total(_:)"]
```

**测试：** [testTotalBuckets · ModelsTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/ModelsTests.swift)
