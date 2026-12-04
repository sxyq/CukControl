# 需求—源码—函数映射

入口文件路径对应当前仓库目录。Windows 条目描述 NativeAOT 代码；旧版 WinForms 入口单列，避免与现行实现混淆。

| 需求 | macOS 实现 | Windows NativeAOT 实现 | 依据 |
|---|---|---|---|
| R-01 原生入口与菜单 | `CuktechTray/App/UltraTreeApp.swift`: `CukControlApp`, `AppDelegate.applicationDidFinishLaunching`; `CuktechTray/App/TrayController.swift`: `start`, `buildMenu` | `NativeAot/App/Program.cs`: `Main`; `NativeAot/App/TrayApp.cs`: `TrayApp`, `ShowPanel`, `ToggleAutoStart`; `TrayApp.Menu.cs`: `BuildMenu` | `mac/Package.swift`; `README.md`; `mac/README.md` |
| R-02 配对与认证 | `CuktechTray/Pairing/WizardWindow.swift`: `WizardModel.startScan`; `CuktechBle/Scanning/BleScanner.swift`: `scan`; `CuktechCore/Account/XiaomiClient.swift`: `requestQr`, `waitForScan`, `devices`, `fetchBeaconKeyToken`; `CuktechCore/Protocol/Crypto/MibleSession.swift`: `authenticate` | `NativeAot/UI/WizardWindow.cs`: `ShowWizard`; `CuktechLogin/XiaomiClient.Qr.cs`, `XiaomiClient.Login.cs`; `CuktechMible/MibleSession.cs`; `platform/WinRtMibleLink.cs` | `docs/protocol/protocol-research.md` |
| R-03 多设备 | `CuktechTray/Devices/TrayDevices.swift`: `selectDevice`; `CuktechTray/App/TrayController.swift`: device menu selection | `NativeAot/App/TrayApp.Devices.cs`: `GetDevice`, `TickDevices`, `ToggleDevice`, `RenameDevice`, `ForgetDevice`; `TrayCore/DeviceProfile.cs` | `README.md`; `mac/README.md` |
| R-04 读数与控制 | `CuktechBle/Session/DeviceSession.swift`: `refreshOnce`, `setPortEnabled`, `setSceneMode`; `CuktechCore/Protocol/MIoT/MiotCodec.swift`: `buildCommand`, `parse` | `TrayCore/DeviceClient.cs`: `RefreshAsync`, `SetPortEnabledAsync`, `SetSceneModeAsync`; `NativeAot/UI/PanelWindow.cs`: `TogglePortAsync`, `SetModeAsync` | `docs/protocol/control-protocol.md` |
| R-05 设备设置 | `CuktechBle/Session/DeviceSession.swift`: `reloadSettings`, `setScreenTimeout`, settings setters; `CuktechTray/Settings/SettingsWindow.swift`: `SettingsModel`, `SettingsView` | `TrayCore/DeviceClient.cs`: `ReadDeviceSettingsAsync`, `SetScreenTimeoutAsync`, `SetProtocolAsync`; `NativeAot/UI/DeviceSettingsWindow.cs` | `docs/protocol/control-protocol.md` |
| R-06 定时关闭 | `CuktechTray/Settings/ClockSchedule.swift`: `resume`, `add`, `remove`, `step`; `CuktechBle/Session/DeviceSession.swift`: countdown setter | `NativeAot/Services/TimerService.cs`: `Tick`, `Cancel`; `NativeAot/App/TrayApp.Devices.cs`: `OpenTimer`, `SetPortCountdown`; `NativeAot/UI/TimerWindow.cs`: `ShowModal`; `TrayCore/TimerRule.cs` | `mac/README.md`; `docs/protocol/control-protocol.md` |
| R-07 实时与采集曲线 | `CuktechTray/Dashboard/PowerChartView.swift`: `PowerChartView.plot`; `CuktechTray/Capture/CaptureTraceView.swift`: `CaptureTraceView.body`; both use `.monotone` and retain sampling segments | `NativeAot/UI/PanelWindow.Paint.cs`: chart rendering; `NativeAot/UI/CaptureWindow.cs`: capture trace | `mac/Sources/CuktechCore/History/PowerHistory.swift`; `TrayCore/PowerHistory.cs` |
| R-08 采集持久化与 CSV | `CuktechBle/Session/DeviceSession.swift`: `startCapture`, `runCapture`; `CuktechTray/Dashboard/PanelView.swift`: `loadCaptures`, `saveCapture`, `deleteCapture`; `CuktechCore/History/Capture.swift`: `CaptureResult.csvText` | `TrayCore/DeviceClient.cs`: `StartCapture`, `FinishCapture`; `NativeAot/UI/CaptureWindow.cs`: CSV export | `mac/README.md`; Windows 当前以会话内采集和用户 CSV 导出为准 |
| R-09 安装与更新 | `CuktechTray/App/TrayController.swift`; `CuktechTray/App/CukControlUpdater.swift`: `downloadAndInstall`, `applyStagedUpdate`; `mac/scripts/make-app.sh`, `script/build_and_run.sh` | `NativeAot/Services/Installer.cs`: `Install`, `Uninstall`; `NativeAot/Services/Updater.cs`: `DownloadAsync`, `Replace` | `mac/README.md`; `README.md` |
| R-10 本机数据与隐私 | `CuktechTray/Settings/AppSettings.swift`: `directory`, `load`, `save`; `CuktechTray/App/UltraTreeApp.swift`: `acceptPrivacy`; `CuktechTray/Dashboard/PanelView.swift`: `capturesDirectory` | `TrayCore/Settings.cs`: `Load`, `Save`; `TrayCore/LogSink.cs`; `NativeAot/UI/ConsentWindow.cs` | `mac/README.md`; `README.md` |
| R-11 经典平面设备屏幕 | `CuktechTray/Dashboard/DeviceEntityView.swift`: `ClassicDeviceView.screenImage`; `CuktechTray/Dashboard/ChargerSceneView.swift`: `ChargerScreen.image` | Windows 面板为原生读数和端口卡片，没有该 macOS 经典平面设备图层 | 当前用户界面需求 |
| R-12 圆角应用图标 | `mac/Resources/AppIcon.png`; `mac/scripts/make-icon.swift`: `draw(pixels:)`; `mac/scripts/make-app.sh`; `CuktechTray/App/UltraTreeApp.swift`: `applicationIconImage` | Windows 图标由 NativeAOT 应用资源及托盘绘制入口提供 | 当前用户界面需求 |

## 模块路径

```text
mac/Sources/CuktechCore/{Account,App,Device,History,Protocol/{Crypto,MIoT}}/
mac/Sources/CuktechBle/{Scanning,Connection,Session}/
mac/Sources/CuktechTray/{About,App,Capture,Dashboard,Devices,Pairing,Settings,Shared}/
src/windows/apps/NativeAot/{App,Platform,Rendering,Services,UI}/
src/windows/libraries/{CuktechLogin,CuktechMible,TrayCore}/
src/windows/platform/
```

WinForms 旧版仍位于 `src/windows/apps/WinForms033/`；独立安装器位于 `setup/`。当前功能说明见[需求页](../requirements/product-requirements.md)，历史方案不作为代码现状依据。
