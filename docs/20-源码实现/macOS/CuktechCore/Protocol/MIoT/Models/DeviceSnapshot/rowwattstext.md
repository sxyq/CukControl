<a id="sym-models-devicesnapshot-rowwattstext-method-sig1"></a>
# `DeviceSnapshot.rowWattsText(_:)`

**签名：** `public func rowWattsText(_ slot: PortSlot) -> String`<br>
**源码：** [Models.swift:195–200](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L195-L200)

**职责：** 生成端口右侧功率文字。
**结果：** 断电、无应答/乘客破折号，或 WattStyle.text。；CSV 返回语义：String

**流程：** 按 enabled、hasData、passenger 分支，否则格式 watts。
**状态 / 副作用：** 分配字符串。
**边界：** 乘客无独立读数；不展示 0 W。

## 相关实现
- 被调者：[DeviceSnapshot.isMergedPassenger(_:)](ismergedpassenger.md#sym-models-devicesnapshot-ismergedpassenger-method-sig1)
- 被调者：[WattStyle.text(_:)](../WattStyle/text.md#sym-models-wattstyle-text-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.isMergedPassenger(_:)"]
    THIS --> N0
    N1["WattStyle.text(_:)"]
    THIS --> N1
    THIS["DeviceSnapshot.rowWattsText(_:)"]
```
