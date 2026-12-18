# Tray Dashboard 源码实现文档

源码与需求映射对应本机当前实现；函数技术说明索引见总览数据表。

## 文件

| 文档 | 实现范围 |
| --- | --- |
| [ChargerSceneView.swift](ChargerSceneView/README.md) | SwiftUI 与 MTKView/RealityKit 桥接、屏幕纹理、GPU 帧调度、接口拾取及三维模型销毁 |
| `src/macos/Sources/CuktechTray/Dashboard/ChargerGeometrySpec.swift` | AD1204U 外形尺寸、估算的壳体曲率、屏幕、端口和折叠插脚参数 |
| `src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift` | 带端面 UV 的连续外壳、真实接口开孔及弱引用网格缓存 |
| [DashboardView.swift](DashboardView/README.md) | 独立监测窗口导航、采集归档、筛选/排序、工具栏和侧栏 |
| [DeviceEntityView.swift](DeviceEntityView/README.md) | 端口选择绑定、稳定的三维视图、平面显示覆盖、实体引线投影和视角控制 |
| [ModeSelectionCards.swift](ModeSelectionCards/README.md) | 充电模式选择卡、四列/两列排版和图标绘制 |
| [MonitorComponents.swift](MonitorComponents/README.md) | 连接标记、端口详情、供电绑定和端口监测行 |
| [PanelView.swift](PanelView/README.md) | PanelModel、面板布局、设备/采集动作、窗口和弹出面板控制 |
| [PowerChartView.swift](PowerChartView/README.md) | 曲线转换结果读取、选择、过滤、坐标轴和 Charts 绘制 |
| [../Shared/WindowBackdrop/README.md](../Shared/WindowBackdrop/README.md) | 全尺寸内容窗口的玻璃背景；监测窗口保留原生不透明标题栏 |

## 函数索引

类型与函数按源文件目录导航；完整身份、签名、行号、调用关系及文档锚点见[函数技术说明索引](../../../../00-总览/数据表/函数技术说明索引.csv)。

## 数据与状态路径

1. DeviceSession 的快照处理器经 TrayDevices.boot 注册；回调切回主队列后调用 TrayDevices.apply。活动设备且 PanelModel.isPresenting 时快照进入 PanelModel.snapshot；PowerHistory 仍按采样规则接收数据。
2. PanelView 将 snapshot 传入端口读数、PowerChartView 和 DeviceEntityView。端口开关经 PanelModel.setPort 回调到 TrayController.setPort；模式选择经 PanelModel.setScene 到 TrayController.setScene。设备回读的 snapshot.sceneMode 决定当前模式显示。
3. PanelModel.chartProjection 选择 isolatedHistory、活动设备 history 或空历史，并由 PowerChartProjectionCache 按设备 ID、历史修订/数量/最新时间、范围秒数及当前整秒缓存。PowerChartView.init 再从该结果建立可绘制读数和排序索引。
4. DashboardView 的 `monitor` Window 由 CukControlApp 声明，默认尺寸 1180×820，最小内容宽度 620。详情列内容宽度小于 792 时使用紧凑布局；菜单栏弹出面板固定宽 378。窄宽排版见 [PanelView](PanelView/README.md) 与 [ModeSelectionCards](ModeSelectionCards/README.md)。
5. DeviceEntityView 始终保留同一 ChargerSceneView；classicDeviceView 开启且非预览/模式强调时，以 ClassicDeviceView 覆盖画面，进入模式或预览后显示原三维实例。三维不可用时回退为平面实体视图。系统外观没有显式 preferredColorScheme 覆盖；SwiftUI 语义色随系统外观，设备材质、端口色和屏幕渲染中仍有固定色值。
6. ChargerSceneView.dismantleNSView 调用 ChargerMetalView.tearDown；它暂停 MTKView、解绑 delegate/通知/跟踪区域、清空回调与实体、释放纹理和 drawable 并置空 Metal device。实际回调时序、设备 GPU 运行表现和帧率属于运行时，源码没有实测记录。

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
| ChargerSceneView.swift | 67 |
| DashboardView.swift | 74 |
| DeviceEntityView.swift | 54 |
| ModeSelectionCards.swift | 18 |
| MonitorComponents.swift | 42 |
| PanelView.swift | 126 |
| PowerChartView.swift | 74 |
| 合计 | **455** |

条目数及 Symbol_ID/doc_anchor 以当前函数索引 CSV 为准。无实测时写“未知”或“本轮未运行”；不把源码推断写成设备实测，也不把测试存在写成通过。
