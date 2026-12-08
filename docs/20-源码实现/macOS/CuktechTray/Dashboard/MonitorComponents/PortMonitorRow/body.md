<a id="sym-monitorcomponents-portmonitorrow-body-getter-sig1"></a>
# `PortMonitorRow.body`

**签名：** `var body: some View { get }`<br>
**源码：** [MonitorComponents.swift:117–172](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L117-L172)

**职责：** 呈现单口摘要、供电开关、详情展开控件和可选详情。
**状态 / 副作用：** 开关发起 setPort；按钮执行父 onExpand；无直接设备状态写入。
**边界：** 断连、缺读、busy 禁用 Toggle；合并 passenger 隐藏 Toggle。

```mermaid
flowchart TD
    N0["构建端口名称/状态/详情/瓦数"]
    N1["非 merged 显示 Toggle"]
    N2["详情按钮调 onExpand"]
    N3["expanded 时显示电压、电流、功率"]
    N4["按 compact 改尺寸与背景"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)
- [overlay](body/closures/overlay.md#sym-monitorcomponents-portmonitorrow-body-closure-overlay-closure-sig1)

## 相关实现
- 被调者：[PortMonitorRow.body.closure@overlay](body/closures/overlay.md#sym-monitorcomponents-portmonitorrow-body-closure-overlay-closure-sig1)
- 被调者：[PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)
