<a id="sym-clockschedule-clockscheduleview-body-getter-sig1"></a>
# `ClockScheduleView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [ClockSchedule.swift:216–259](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L216-L259)

**职责：** 显示关闭端口、重复频率、钟点、设备规则进度及移除操作。
**状态 / 副作用：** Picker 绑定局部 @ViewState；添加/移除按钮提交 schedule 操作；其它内容读取 @ObservedObject。
**边界：** 只显示 rule.device 等于当前 device 的记录；next、pending、running、lastDue/outcome 按优先级显示。

```mermaid
flowchart TD
    N0["构建端口/重复 Picker"]
    N1["添加按钮调用 schedule.add"]
    N2["过滤当前 device 的规则并显示 next/running/pending/outcome"]
    N3["尾部按钮调用 schedule.remove"]
    N4["显示 schedule.error"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [vstack-alignment-leading-spacing-12](body/closures/vstack-alignment-leading-spacing-12.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12](body/closures/vstack-alignment-leading-spacing-12.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1)
