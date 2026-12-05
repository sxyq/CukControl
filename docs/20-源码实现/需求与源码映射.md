# 需求—源码—函数映射

每行对应[产品需求](../requirements/product-requirements.md)中的一个编号。路径从仓库根目录起算；Windows 栏对应 NativeAOT 当前源码。

| 需求 | macOS 源码与函数 | Windows NativeAOT 源码与函数 |
|---|---|---|
| R-01 应用入口与菜单 | `mac/Sources/CuktechTray/App/CukControlApp.swift`：`CukControlApp`、`AppDelegate.applicationDidFinishLaunching`；`mac/Sources/CuktechTray/App/TrayController.swift`：`start`、`buildMenu` | `src/windows/apps/NativeAot/App/Program.cs`：`Main`；`src/windows/apps/NativeAot/App/TrayApp.cs`：`ShowPanel`；`src/windows/apps/NativeAot/App/TrayApp.Menu.cs`：`BuildMenu` |
| R-02 米家扫码与设备选择 | `mac/Sources/CuktechTray/Pairing/WizardWindow.swift`：`WizardModel.beginLogin`、`pick`；`mac/Sources/CuktechCore/Account/XiaomiClient.swift`：`requestQr`、`waitForScan`、`devices`、`fetchBeaconKeyToken`；`mac/Sources/CuktechCore/Account/JSONValue.swift`：`parseOrNil`、`parse`、`Parser.parseNumber` | `src/windows/apps/NativeAot/UI/WizardWindow.cs`：`ShowWizard`；`src/windows/libraries/CuktechLogin/XiaomiClient.Qr.cs`：`RequestQrAsync`；`XiaomiClient.Login.cs`：`PollUntilScannedAsync`；`XiaomiClient.Devices.cs`：`GetDevicesAsync` |
| R-03 BLE 连接与认证 | `mac/Sources/CuktechBle/Scanning/BleScanner.swift`：`scan`；`mac/Sources/CuktechBle/Connection/CBMibleLink.swift`：`connect`；`mac/Sources/CuktechBle/Session/DeviceSession.swift`：`connectOnce`；`mac/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift`：`authenticate` | `src/windows/platform/WinRtMibleLink.cs`：`ConnectAsync`；`src/windows/libraries/CuktechMible/MibleSession.cs`：`AuthenticateAsync`；`src/windows/libraries/TrayCore/DeviceClient.cs`：`RunAsync` |
| R-04 多设备管理 | `mac/Sources/CuktechTray/Devices/TrayDevices.swift`：`loadDevices`、`selectDevice`、`boot`、`stop`；`mac/Sources/CuktechTray/App/TrayController.swift`：`addDevice` | `src/windows/apps/NativeAot/App/TrayApp.Devices.cs`：`GetDevice`、`TickDevices`、`ToggleDevice`、`RenameDevice`、`ForgetDevice`；`src/windows/libraries/TrayCore/Settings.cs`：`MigrateDevices`、`SaveDevices` |
| R-05 实时读数 | `mac/Sources/CuktechBle/Session/DeviceSession.swift`：`refreshOnce`；`mac/Sources/CuktechTray/Devices/TrayDevices.swift`：`apply`；`mac/Sources/CuktechCore/History/PowerHistory.swift`：`add` | `src/windows/libraries/TrayCore/DeviceClient.cs`：`RefreshAsync`；`src/windows/apps/NativeAot/App/TrayApp.Devices.cs`：`TickDevices`；`src/windows/apps/NativeAot/Services/PowerHistory.cs`：`Add`、`Snapshot` |
| R-06 端口供电控制 | `mac/Sources/CuktechTray/Dashboard/PanelView.swift`：`PanelModel.setPort`；`mac/Sources/CuktechBle/Session/DeviceSession.swift`：`setPortEnabled` | `src/windows/libraries/TrayCore/DeviceClient.cs`：`SetPortEnabledAsync`；`src/windows/apps/NativeAot/UI/PanelWindow.cs`：`TogglePortAsync` |
| R-07 充电模式 | `mac/Sources/CuktechTray/Dashboard/PanelView.swift`：`PanelModel.setScene`；`mac/Sources/CuktechBle/Session/DeviceSession.swift`：`setSceneMode` | `src/windows/libraries/TrayCore/DeviceClient.cs`：`SetSceneModeAsync`；`src/windows/apps/NativeAot/UI/PanelWindow.cs`：`SetModeAsync` |
| R-08 设备设置 | `mac/Sources/CuktechBle/Session/DeviceSession.swift`：`reloadSettings`、`setScreenTimeout`、`setProtocol`；`mac/Sources/CuktechTray/Settings/SettingsWindow.swift`：`setScreenTimeout`、`setProtocol` | `src/windows/libraries/TrayCore/DeviceClient.cs`：`ReadDeviceSettingsAsync`、`SetScreenTimeoutAsync`、`SetProtocolAsync`；`src/windows/apps/NativeAot/UI/DeviceSettingsWindow.cs`：`StartRead`、`DoWrite` |
| R-09 定时关闭 | `mac/Sources/CuktechTray/Settings/ClockSchedule.swift`：`resume`、`add`、`remove`、`step`；`mac/Sources/CuktechBle/Session/DeviceSession.swift`：`setCountdown` | `src/windows/apps/NativeAot/Services/TimerService.cs`：`Tick`、`Cancel`；`src/windows/apps/NativeAot/App/TrayApp.Devices.cs`：`OpenTimer`、`SetPortCountdown`；`src/windows/apps/NativeAot/UI/TimerWindow.cs`：`ShowModal`、`AddPlan` |
| R-10 实时与采集曲线 | `mac/Sources/CuktechTray/Dashboard/PowerChartView.swift`、`mac/Sources/CuktechTray/Capture/CaptureTraceView.swift`：`.interpolationMethod(.monotone)`；`mac/Sources/CuktechCore/History/PowerHistory.swift`：`add` | `src/windows/apps/NativeAot/Services/PowerHistory.cs`：`Add`、`Snapshot`；`src/windows/apps/NativeAot/UI/PanelWindow.Paint.cs`：`PaintChartPage`；`src/windows/apps/NativeAot/UI/CaptureWindow.cs`：`Paint` |
| R-11 采集持久化与 CSV | `mac/Sources/CuktechBle/Session/DeviceSession.swift`：`startCapture`、`runCapture`；`mac/Sources/CuktechTray/Devices/TrayDevices.swift`：`publishCapture`；`mac/Sources/CuktechTray/Dashboard/PanelView.swift`：`loadCaptures`、`saveCapture`、`deleteCapture`；`mac/Sources/CuktechTray/Capture/CaptureTraceView.swift`：`CaptureReportPort.totals`；`mac/Sources/CuktechCore/History/Capture.swift`：`csvText` | `src/windows/libraries/TrayCore/DeviceClient.cs`：`StartCapture`、`CaptureTickAsync`、`FinishCapture`；`src/windows/apps/NativeAot/UI/CaptureWindow.cs`：`ToggleCapture`、`ExportCsv`。`LastCapture` 仅存于进程内，CSV 在用户导出时写文件 |
| R-12 安装与卸载 | `mac/Sources/CuktechTray/App/TrayController.swift`：`installApp` | `src/windows/apps/NativeAot/Services/Installer.cs`：`Install`、`Uninstall`；调用入口在 `src/windows/apps/NativeAot/App/TrayApp.cs`。独立安装器源码在 `src/windows/installers/Setup/` |
| R-13 登录时启动 | `mac/Sources/CuktechTray/App/TrayController.swift`：`toggleLoginAtStartup`，通过 `SMAppService.mainApp` 注册 | `src/windows/apps/NativeAot/App/TrayApp.cs`：`ToggleAutoStart`、`IsAutoStartEnabled` |
| R-14 应用更新 | `mac/Sources/CuktechTray/App/TrayController.swift`：`performUpdateCheck`、`offerUpdate`；`mac/Sources/CuktechTray/App/CukControlUpdater.swift`：`downloadAndInstall`、`applyStagedUpdate` | `src/windows/apps/NativeAot/App/TrayApp.Updates.cs`：`RunUpdateCheck`、`StartUpdate`、`AfterUpdateDownloaded`；`src/windows/libraries/TrayCore/UpdateCheck.cs`：`RunAsync`、`PickAsset`；`src/windows/apps/NativeAot/Services/Updater.cs`：`DownloadAsync`、`Replace` |
| R-15 隐私与本机数据 | `mac/Sources/CuktechTray/App/CukControlApp.swift`：`acceptPrivacy`；`mac/Sources/CuktechTray/Settings/AppSettings.swift`：`directory`、`load`、`save`、`LogFile` | `src/windows/apps/NativeAot/UI/ConsentWindow.cs`：`Ask`、`Agree`；`src/windows/libraries/TrayCore/Settings.cs`：`FilePath`、`Load`、`Save`；`src/windows/libraries/TrayCore/LogSink.cs`：`Write` |
| R-16 三维实体与经典平面设备屏幕 | `mac/Sources/CuktechTray/Dashboard/DeviceEntityView.swift`：`imageFrame`、`anchors`、`screenImage`；`mac/Sources/CuktechTray/Dashboard/ChargerSceneView.swift`：`image`、`panelImage`、`ChargerMetalView.buildDevice`、`draw(in:)` | 无同类机身平面视图；NativeAOT 使用端口卡片与原生读数面板 |
| R-17 应用图标与圆角 | `mac/Resources/AppIcon.png`；`mac/scripts/make-icon.swift`：`draw(pixels:)`；`mac/Sources/CuktechTray/App/CukControlApp.swift`：设置 `NSApp.applicationIconImage` | `src/windows/apps/NativeAot/Rendering/WattIcon.cs`：`DrawBadge`、`DrawBolt`；`src/windows/apps/NativeAot/UI/TrayIcon.cs`：`Add`、`Update`，用于 Windows 状态托盘图标 |

## 目录职责

```text
mac/Sources/CuktechCore/{Account,App,Device,History,Protocol/{Crypto,MIoT}}/
mac/Sources/CuktechBle/{Scanning,Connection,Session}/
mac/Sources/CuktechTray/{About,App,Capture,Dashboard,Devices,Pairing,Settings,Shared}/
src/windows/apps/NativeAot/{App,Platform,Rendering,Services,UI}/
src/windows/apps/WinForms033/                         Windows 0.3.3 旧外壳
src/windows/libraries/{CuktechLogin,CuktechMible,TrayCore}/
src/windows/platform/
src/windows/installers/Setup/                         独立安装器
```

独立安装器由根目录 `build-setup.ps1` 构建；当前 NativeAOT 菜单中的安装与卸载由 `Services/Installer.cs` 实现。
