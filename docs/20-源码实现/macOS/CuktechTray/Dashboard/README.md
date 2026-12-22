# Tray Dashboard 源码实现文档

应用版本 0.3.1；本页对应仓库 `main` 当前 Dashboard 源码，更新时间 2026-12-22。历史发行标签 `macos-v0.3.1` 与当前代码版本分开记录；安装及用户验收状态见[工程记录](../../工程与测试.md)和[当前任务](../../当前任务.md)。

## 2026-12-19 本地 Release 记录

历史运行观测及其对应提交见[工程与运行记录](../../工程与测试.md)。当前视觉、快速反向动画、实体操作及窗口重开由用户按[当前任务](../../当前任务.md)验收。

本机实际运行图：

- [监测页](../../../../assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png)
- [充电模式页](../../../../assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png)
- [三维预览页](../../../../assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png)

插脚坐标在 `ChargerGeometrySpec.swift`：GB 1002—2024 图 1 对应的插脚标称间距 12.7 mm、金属薄边 1.55 mm、宽边 6.4 mm、壳面外投影 16 mm；机身实测资料来源报告外形 66.89 × 75.59 × 33.13 mm。2.35 × 7 × 24 mm 槽、轴深 3.4 mm、轴位置及金属段 10 mm 是建模参数，未经本机实物测量。`ChargerMeshBuilder.makeBody()` 在外壳网格留出两处开口，`makeProngRecess()` 生成槽底和四壁；`ChargerSceneView.buildDevice()` 添加银色金属插脚、绝缘根部和铰轴。

页面过渡由 `PanelView.DashboardTransition` 和 `DashboardSceneLayout` 插值，`DeviceEntityView` 沿同一进度分配模型、端口卡片和预览高度；监测详情与曲线随进度收缩。源码已呈现该路径，过渡质量与快速反向交互仍需用户验收。

监测窗口使用单一 AppKit `NSWindow`；语义标题保留、重复可见标题隐藏，系统红黄绿按钮及三个原生工具按钮保留。`DashboardView` 左侧和详情区背景分别绘制系统材质至标题栏上方；本轮未制作新实机截图，最终窗口外观由用户验收。

## 文件

| 文档 | 实现范围 |
| --- | --- |
| [ChargerSceneView.swift](ChargerSceneView/README.md) | SwiftUI 与 MTKView/RealityKit 桥接、屏幕纹理、GPU 帧调度、接口拾取及三维模型销毁 |
| [ChargerGeometrySpec.swift](ChargerGeometrySpec/README.md) | AD1204U 外形、屏幕、端口、插脚与固定相机参数及其来源 |
| [ChargerMeshBuilder.swift](ChargerMeshBuilder/README.md) | 带端面 UV 的连续外壳、真实接口和槽口及弱引用网格缓存 |
| [DashboardView.swift](DashboardView/README.md) | 独立监测窗口导航、采集归档、筛选/排序、工具栏和侧栏 |
| [DeviceEntityView.swift](DeviceEntityView/README.md) | 端口选择绑定、稳定的三维视图、平面显示覆盖、实体引线与姿态复位 |
| [ModeSelectionCards.swift](ModeSelectionCards/README.md) | 充电模式选择卡、四列/两列排版和图标绘制 |
| [MonitorComponents.swift](MonitorComponents/README.md) | 连接标记、端口详情、供电绑定和端口监测行 |
| [PanelView.swift](PanelView/README.md) | PanelModel、面板布局、设备/采集动作、窗口和弹出面板控制 |
| [PowerChartView.swift](PowerChartView/README.md) | 曲线转换结果读取、选择、过滤、坐标轴和 Charts 绘制 |
| [../Shared/WindowBackdrop/README.md](../Shared/WindowBackdrop/README.md) | 系统材质背景随窗口外观状态变化；监测窗口标题栏延伸到内容区 |

## 函数索引

类型与函数按源文件目录导航；完整身份、签名、行号、调用关系及文档锚点见[函数技术说明索引](../../../../00-总览/数据表/函数技术说明索引.csv)。

## 数据与状态路径

1. DeviceSession 的快照处理器经 TrayDevices.boot 注册；回调切回主队列后调用 TrayDevices.apply。活动设备且 PanelModel.hasVisiblePanel 时快照进入 PanelModel.snapshot；PowerHistory 仍按采样规则接收数据。
2. PanelView 将 snapshot 传入端口读数、PowerChartView 和 DeviceEntityView。端口开关经 PanelModel.setPort 回调到 TrayController.setPort；模式选择经 PanelModel.setScene 到 TrayController.setScene。设备回读的 snapshot.sceneMode 决定当前模式显示。
3. PanelModel.chartProjection 选择 isolatedHistory、活动设备 history 或空历史，并由 PowerChartProjectionCache 按设备 ID、历史修订/数量/最新时间、范围秒数及当前整秒缓存。PowerChartView.init 再从该结果建立可绘制读数和排序索引。
4. `AppDelegate.showDashboardWindow` 使用 AppKit `NSWindow` 创建 DashboardView，默认内容尺寸 1180×820，最小内容宽度 620。详情列内容宽度小于 792 时使用紧凑布局；菜单栏弹出面板固定宽 378。窄宽排版见 [PanelView](PanelView/README.md) 与 [ModeSelectionCards](ModeSelectionCards/README.md)。
5. DeviceEntityView 始终保留同一 ChargerSceneView；classicDeviceView 开启且非预览/模式强调时，以 ClassicDeviceView 覆盖画面，进入模式或预览后显示原三维实例。三维不可用时回退为平面实体视图。系统外观没有显式 preferredColorScheme 覆盖；SwiftUI 语义色随系统外观，设备材质、端口色和屏幕渲染中仍有固定色值。
6. 窗口关闭时 `AppDelegate.windowWillClose` 对关联的 `ChargerMetalView` 调用 `tearDown`，并在关闭回调后解除内容控制器；`ChargerSceneView.dismantleNSView` 也调用 `tearDown`。资源释放包括暂停 MTKView、解绑 delegate/通知/跟踪区域、清空回调与实体、释放纹理和 drawable 并置空 Metal device。静态内容按需绘制，姿态动画期间由 MTKView 驱动帧更新；本轮未实测 GPU 用量或帧率。

## 实物几何来源

- [充电头网拆解](https://www.chongdiantou.com/archives/1751592295521.html)：源码引用 66.89 × 75.59 × 33.13 mm 外形数据；本轮网页 TLS 连接失败，数值未能独立核对。
- [什么值得买开箱](https://post.smzdm.com/p/al4dnpep/) 与 [MobileAI 开箱](https://mobileai.net/2025/08/11/cuktech-10-ultra/)：本机可见的开箱图确认接口顺序、折叠插脚、外壳分界及纹理；圆角、孔位和插脚尺寸仍为估算。

## 需求编号

编号沿用 docs/20-源码实现/需求与源码映射.md：R-01 菜单栏与应用入口；R-04 多设备管理；R-05 实时读数；R-06 端口供电控制；R-07 充电模式；R-10 实时/采集曲线；R-11 采集和归档；R-16 设备模型及平面展示。未映射到单项产品需求的纯排版或绘图助手记为“无单项编号”。

## 仓库内现有测试证据

以下 XCTest 覆盖 Core 数据规则；仓库没有直接覆盖 Dashboard 交互、窗口销毁或 Metal/RealityKit 绘制的用例。

| 测试文件 | 当前源码包含的相关方法 | 覆盖范围 |
| --- | --- | --- |
| `src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift` | `testMinStepThrottles`、`testClockGoingBackwardsClears`、`testBreaksAreNegative`、`testCapacityDropsOldest`、`testSnapshotWindow`、`testDemo` | PowerHistory 采样节流、断点、容量、窗口和演示数据；不覆盖 PowerChartProjectionCache 或 SwiftUI 图表 |
| `src/macos/Tests/CuktechCoreTests/ModelsTests.swift` | `testSnapshotSumsTotal`、`testMissingPortReadingDoesNotShowOrSumStalePower`、`testIdlePortDoesNotContributeItsLastReading`、`testDisabledMergedPortCannotOwnOrContributeItsLastReading`、`testIdlePortDetail`、`testSceneNames`、`testPortSlotZeroBasedIndex`、`testMergedPairC3OwnsTheReading`、`testMergedPairAOwnsWhenC3Idle`、`testMergedPairBothWorkingPrefersC3`、`testNotMergedKeepsOriginalBehavior`、`testNoDataIsNotMerged` | 设备快照读数、端口状态、合并通道和模式名称；不覆盖 Dashboard 按钮或绑定 |
| `src/macos/Tests/CuktechCoreTests/CaptureTests.swift` | `testSteadyLoad`、`testVoltageStepIsNotAveraged`、`testUnplugIsNotARailChange`、`testIdleDoesNotCount`、`testGapIsSkipped`、`testSmallJitterIsSameRail`、`testResultFormatting`、`testCsvExport`、`testSharedChannelOwnerAndPassengerSamplesAreIdentified`、`testSampleCap` | 采集数据、读数积分及 CSV；不覆盖 PanelModel 文件读写/删除 |

| Swift 源文件 | 当前 CSV 实现体行数 |
| --- | ---: |
| ChargerSceneView.swift | 110 |
| DashboardView.swift | 84 |
| DeviceEntityView.swift | 47 |
| ModeSelectionCards.swift | 13 |
| MonitorComponents.swift | 48 |
| PanelView.swift | 143 |
| PowerChartView.swift | 109 |
| 合计 | **654** |

条目数、Symbol_ID 和 doc_anchor 见当前函数索引 CSV，运行结果由工程记录单独维护。
