<a id="sym-miotcodec-portdata-portname-method-sig1"></a>
# `PortData.portName(_:)`

**签名：** `public static func portName(_ index: Int) -> String`<br>
**源码：** [MiotCodec.swift:217–219](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L217-L219)

**职责：** 按 1-based index 生成端口名。
**结果：** 4 为 A，其余为 C+index；不抛错。；CSV 返回语义：String

**流程：** 单条件格式化。
**状态 / 副作用：** 分配字符串。
**边界：** 输入不夹限。

## 相关实现
- 调用者：[DeviceSession.runCapture(session:port:onUpdate:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/runcapture-session-port-onupdate.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-method-sig1)
- 调用者：[DeviceSession.setCountdown(port:minutes:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/setcountdown-port-minutes.md#sym-devicesession-devicesession-setcountdown-port-minutes-method-sig1)
- 调用者：[DeviceSession.setProtocol(_:port:on:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/setprotocol-port-on.md#sym-devicesession-devicesession-setprotocol-port-on-method-sig1)
- 调用者：[DeviceSession.setProtocol(_:port:on:).closure@try-await-withtransactionlock-urgent-true](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/setprotocol-port-on/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-setprotocol-port-on-closure-try-await-withtransactionlock-urgent-true-closure-sig1)
- 调用者：[DeviceSession.startCapture(port:onUpdate:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/startcapture-port-onupdate.md#sym-devicesession-devicesession-startcapture-port-onupdate-method-sig1)
- 调用者：[CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmware:)](../../../../History/Capture/CaptureResult/init-portindex-startedat-endedat-stats-reason-firmware.md#sym-capture-captureresult-init-portindex-startedat-endedat-stats-reason-firmware-initializer-sig1)
- 调用者：[PortSlot.name](../../Models/PortSlot/name.md#sym-models-portslot-name-getter-sig1)
- 调用者：[CapturePortReportView.body](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body.md#sym-capturetraceview-captureportreportview-body-getter-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/scrollview.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/scrollview-vstack-alignment-leading.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/nment-leading-spacing-18-hstack.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/nment-leading-spacing-18-hstack-spacing-14.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/hstack-spacing-14-foreach-ports.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-foreach-ports-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports.closure@hstack-spacing-5](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-foreach-ports-closure-hstack-spacing-5-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/hstack-menu.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu.closure@foreach-records-sorted-0-portindex-1-portindex](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-foreach-records-sorted-0-portindex-1-portindex-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/nment-leading-spacing-18-vstack-alignment-leadin-2.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/gnment-leading-spacing-8-foreach-ports.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures/foreach-ports-hstack-alignment-firstte.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-hstack-alignment-firsttextbaseline-closure-sig1)
- 调用者：[CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline.closure@hstack-spacing-6](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/body/closures.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-hstack-alignment-firsttextbaseline-closure-hstack-spacing-6-closure-sig1)
- 调用者：[CapturePortReportView.exportCSV()](../../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/exportcsv.md#sym-capturetraceview-captureportreportview-exportcsv-method-sig1)
- 调用者：[CaptureTraceView.body](../../../../../CuktechTray/Capture/CaptureTraceView/CaptureTraceView/body.md#sym-capturetraceview-capturetraceview-body-getter-sig1)
- 调用者：[CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18](../../../../../CuktechTray/Capture/CaptureTraceView/CaptureTraceView/body/closures/vstack-alignment-leading-spacing-18.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-sig1)
- 调用者：[CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack](../../../../../CuktechTray/Capture/CaptureTraceView/CaptureTraceView/body/closures/nment-leading-spacing-18-hstack-1.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig1)
- 调用者：[CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4](../../../../../CuktechTray/Capture/CaptureTraceView/CaptureTraceView/body/closures/hstack-vstack-alignment-leading.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-vstack-alignment-leading-spacing-4-closure-sig1)
- 调用者：[CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4.closure@hstack-spacing-7](../../../../../CuktechTray/Capture/CaptureTraceView/CaptureTraceView/body/closures.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-vstack-alignment-leading-spacing-4-closure-hstack-spacing-7-closure-sig1)
- 调用者：[ChargerMetalView.buildDevice()](../../../../../CuktechTray/Dashboard/ChargerSceneView/ChargerMetalView/builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- 调用者：[CaptureArchiveMenu.makeNSView(context:)](../../../../../CuktechTray/Dashboard/DashboardView/CaptureArchiveMenu/makensview-context.md#sym-dashboardview-capturearchivemenu-makensview-context-method-sig1)
- 调用者：[PowerChartView.init(model:compact:focusedPort:onSelectPort:)](../../../../../CuktechTray/Dashboard/PowerChartView/PowerChartView/init-model-compact-focusedport-onselectport.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-initializer-sig1)
- 调用者：[PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map](../../../../../CuktechTray/Dashboard/PowerChartView/PowerChartView/init-model-compact-focusedport-onselectport/closures.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-portnames-1-4-map-closure-sig1)
- 调用者：[TrayController.setPort(_:_:)](../../../../../CuktechTray/Devices/TrayDevices/setport.md#sym-traydevices-traycontroller-setport-method-sig1)
- 调用者：[ClockScheduleView.body](../../../../../CuktechTray/Settings/ClockSchedule/ClockScheduleView/body.md#sym-clockschedule-clockscheduleview-body-getter-sig1)
- 调用者：[ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12](../../../../../CuktechTray/Settings/ClockSchedule/ClockScheduleView/body/closures/vstack-alignment-leading-spacing-12.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1)
- 调用者：[ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack](../../../../../CuktechTray/Settings/ClockSchedule/ClockScheduleView/body/closures/nment-leading-spacing-12-hstack-1.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-sig1)
- 调用者：[ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port](../../../../../CuktechTray/Settings/ClockSchedule/ClockScheduleView/body/closures.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-sig1)
- 调用者：[ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port.closure@foreach-1-4-id-self](../../../../../CuktechTray/Settings/ClockSchedule/ClockScheduleView/body/closures.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-foreach-1-4-id-self-closure-sig1)
- 调用者：[SettingsAction.name](../../../../../CuktechTray/Settings/SettingsWindow/SettingsAction/name.md#sym-settingswindow-settingsaction-name-getter-sig1)
- 调用者：[SettingsView.countdownButton(port:current:)](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/countdownbutton-port-current.md#sym-settingswindow-settingsview-countdownbutton-port-current-method-sig1)
- 调用者：[SettingsView.powerSection](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection.md#sym-settingswindow-settingsview-powersection-getter-sig1)
- 调用者：[SettingsView.powerSection.closure@section](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/section.md#sym-settingswindow-settingsview-powersection-closure-section-closure-sig1)
- 调用者：[SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/section-foreach-1-4-id-self.md#sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-sig1)
- 调用者：[SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/foreach-1-4-id-self-hstack-spacing-5.md#sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-sig1)
- 调用者：[SettingsView.timerSection](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/timersection.md#sym-settingswindow-settingsview-timersection-getter-sig1)
- 调用者：[SettingsView.timerSection.closure@section-subtitle-cukcontrol](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/timersection/closures/section-subtitle-cukcontrol.md#sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-sig1)
- 调用者：[SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/timersection/closures/tion-subtitle-cukcontrol-foreach-1-4-id-self.md#sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-foreach-1-4-id-self-closure-sig1)
- 调用者：[SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6](../../../../../CuktechTray/Settings/SettingsWindow/SettingsView/timersection/closures/foreach-1-4-id-self-hstack-spacing-6.md#sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-foreach-1-4-id-self-closure-hstack-spacing-6-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.runCapture(session:port:onUpdate:)"]
    N0 --> THIS
    N1["DeviceSession.setCountdown(port:minutes:)"]
    N1 --> THIS
    N2["DeviceSession.setProtocol(_:port:on:)"]
    N2 --> THIS
    N3["DeviceSession.startCapture(port:onUpdate:)"]
    N3 --> THIS
    N4["CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmw..."]
    N4 --> THIS
    N5["PortSlot.name"]
    N5 --> THIS
    N6["CapturePortReportView.body"]
    N6 --> THIS
    N7["CapturePortReportView.exportCSV()"]
    N7 --> THIS
    N8["CaptureTraceView.body"]
    N8 --> THIS
    N9["ChargerMetalView.buildDevice()"]
    N9 --> THIS
    N10["CaptureArchiveMenu.makeNSView(context:)"]
    N10 --> THIS
    N11["PowerChartView.init(model:compact:focusedPort:onSelectPort:)"]
    N11 --> THIS
    N12["TrayController.setPort(_:_:)"]
    N12 --> THIS
    N13["ClockScheduleView.body"]
    N13 --> THIS
    N14["SettingsAction.name"]
    N14 --> THIS
    N15["SettingsView.countdownButton(port:current:)"]
    N15 --> THIS
    N16["SettingsView.powerSection"]
    N16 --> THIS
    N17["SettingsView.timerSection"]
    N17 --> THIS
    THIS["PortData.portName(_:)"]
```

**测试：** [testPortNames · MiotCodecTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift)
