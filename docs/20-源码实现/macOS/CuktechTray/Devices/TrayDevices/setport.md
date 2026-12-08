<a id="sym-traydevices-traycontroller-setport-method-sig1"></a>
# `TrayController.setPort(_:_:)`

**签名：** `func setPort(_ index: Int, _ enabled: Bool)`<br>
**源码：** [TrayDevices.swift:277–282](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L277-L282)

**职责：** 将 0 基端口启停交给 control 并附加反馈文案。
**状态 / 副作用：** 源码可见写入/调用：let port = PortData.portName(index + 1)；try await $0.setPortEnabled(index, enabled)
**边界：** 源码范围无独立条件分支。
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["源码 L277–L282 顺序：<code>func setPort(_ index: Int, _ enabled: Bool) {"]
    N1["let port = PortData.portName(index + 1)"]
    N2["control(pending: &quot"]
    N3["\(port) · 等待设备确认…&quot"]
    N4["confirmed: &quot"]
    N5["\(port) · 设备已确认\(enabled ? &quot"]
    N6["开启&quot"]
    N7[": &quot"]
    N8["关闭&quot"]
    N9[")&quot"]
    N10[") {"]
    N11["try await $0.setPortEnabled(index, enabled)</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
    N9 --> N10
    N10 --> N11
```

## 闭包
- [control-pending-port-confirmed-port-enabled](setport/closures/control-pending-port-confirmed-port-enabled.md#sym-traydevices-traycontroller-setport-closure-control-pending-port-confirmed-port-enabled-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[TrayController.control(pending:confirmed:_:)](control-pending-confirmed.md#sym-traydevices-traycontroller-control-pending-confirmed-method-sig1)
- 被调者：[TrayController.setPort(_:_:).closure@control-pending-port-confirmed-port-enabled](setport/closures/control-pending-port-confirmed-port-enabled.md#sym-traydevices-traycontroller-setport-closure-control-pending-port-confirmed-port-enabled-closure-sig1)

```mermaid
flowchart LR
    N0["PortData.portName(_:)"]
    THIS --> N0
    N1["TrayController.control(pending:confirmed:_:)"]
    THIS --> N1
    THIS["TrayController.setPort(_:_:)"]
```

**需求：** [R-06](../../../../../10-需求/产品需求索引.md)
