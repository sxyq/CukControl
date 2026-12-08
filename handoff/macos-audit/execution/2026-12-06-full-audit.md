# 2026-12-06 macOS 全量源码审阅与整改

## 源码版本

- 仓库：`sxyq/CukControl`。
- 本次执行前远端 `main`：`5e90e122733d67d296ff87eb7fa59f6201951ec0`。
- 本次执行前远端整改分支：`51cb96864006b843c75f4b9d680b106e9be1e786`；该版本是本轮改动的祖先。
- 整改分支：`fix/macos-correctness-audit-full-2026-12-06`。
- 全量审阅记录提交：`5230f54ce4d5c368a636af16eab5b1d89db71f49`；本轮后续源码提交：`628d98e618c1cddc8851ab2cc1d125c974492cee`，已推至 `origin/fix/macos-correctness-audit-full-2026-12-06`，未改 `main`，未创建 PR 或发布 Release。
- 关键提交：审阅整改 `b4d02ca`，测试输入 `6b91958`，workflow 产物路径 `ab00ef8`，最终报告 `5230f54`。
- 本次 handoff 写入前远端 `handoff`：`d23bdf411a23d165d1894e0be5d401135ab75b00`；交接文件只提交到 `handoff/`。

## 阅读范围与结果

- 初次审阅版本的 `src/macos/Sources/`：38 个 Swift 文件、1,603 个实现体；逐个阅读实现体及必要的直接调用链。最终版本因新增 `ModeIcon` 实现体为1,612项，见本文末尾。
- 初次全审阅时的函数台账快照：`REVIEWED_OK` 1,529、`FIXED` 21、`NEEDS_VERIFICATION` 38、`NEEDS_MEASUREMENT` 15；该历史数据不代表最新 `39b0130` 实现体数量和状态，最终统计见本文末尾。
- 读取 macOS 测试源码、`Package.swift`、构建与启动脚本、macOS workflow、R-01~R-17 需求、架构说明、需求—源码映射、协议资料及相关 Git 历史。
- CodeGraph：145 个文件、5,670 个节点、14,883 条边、1 条未解析引用；函数索引：macOS 2,727 个符号、Windows 2,392 个符号、2,577 个审阅候选、207 条需求映射。
- 逐函数状态、调用依据、问题编号及风险见源码分支 `docs/00-总览/数据表/函数审阅台账.csv`；问题摘要见 `docs/40-修改记录/macOS/CukControl-函数审阅.md`；映射见 `docs/20-源码实现/需求与源码映射.md`。

## 已完成改动

- `AUD-057 / R-03`：`MibleSession.authenticate` 将握手失败分为 `MibleError.authentication`；`DeviceSession.start` 将认证错误按 5/10/20/40/80 秒退避，普通失败保留 2/4/8 秒；Windows 只作行为对照。
- `AUD-058 / R-10`：曲线时长保存失败时，`TrayController.wirePanel` 现在在恢复界面值和记错后立即结束，不再记录成功变更。
- 同一源码提交还包含已复核的问题处理、正式技术文档、现有函数索引工具和需求映射；逐项细节见上述源码分支记录。

## 实际验证

| 项目 | 结果 |
|---|---|
| Universal Release | 通过；arm64 与 x86_64 均存在，1 worker；SwiftPM 21.79 秒，任务总时长 25.729 秒 |
| 内存资源记录 | 等待子进程 CPU 24.650 秒、平均 0.958 核、最大 RSS 865,239,040 B；任务树峰值/平均内存及运行中 swap 未知。启动时可用内存 2,232,582,144 B、swap 空闲 639,694,274 B、系统压力 warning |
| App 组装与启动 | 签名与 `--selftest` 通过，安装到 `/Applications/CukControl.app` 并启动 |
| UI | 查看菜单栏应用、3D/经典平面切换、设备设置、四口报告、52 条 C1 采样明细及 207×6、52×5 两种 CSV 导出；临时导出文件已清理 |
| XCTest | `BLOCKED`；本机只有 CommandLineTools，没有 `/Applications/Xcode*.app`，`xcodebuild -version` 要求 Xcode；测试用例未执行 |
| GitHub Actions | run [47603317199](https://github.com/sxyq/CukControl/actions/runs/47603317199) 成功；macOS 107/107、Linux 103/103；Universal 双架构、App 组装/签名、自测、截图及 ZIP 打包通过，artifact [15967838379](https://github.com/sxyq/CukControl/actions/runs/47603317199/artifacts/15967838379) |
| 真机 BLE | 固件 `2.1.2_0079` 的早期只读会话曾认证并读到四口；最终安装版蓝牙为 `state=0, authorization=0`，未获得当前实时读数 |
| 设备写入与更新 | 未发送端口、模式或定时写入；GitHub Releases 列表为空，更新下载、发布身份与回退未运行 |
| 性能 | 未取得模块级 CPU、内存、磁盘 I/O、延迟或帧呈现数据，不宣称性能提升 |

## 任务状态

| ID | 状态 | 证据与未完成项 |
|---|---|---|
| MAC-001 | DONE | 初次阅读统计为38个文件、1,603个实现体；最新1,612项及状态见本文末尾 |
| MAC-002 | DONE | AUD-001~005、014 对应核心边界与协议用例在 run `47603317199` 两端通过 |
| MAC-003 | REVIEW | BLE 事务测试通过；AUD-006 真实供电写入、AUD-009 当前设备回调仍未实机验证 |
| MAC-004 | DONE | macOS 107/107、Linux 103/103；AUD-018 与 AUD-059 已解决 |
| MAC-005~006 | REVIEW | 源码处理已逐函数审阅；积分边界、归档失败及定时执行未全部动态验证 |
| MAC-007 | BLOCKED | 没有发布资产，更新安装与回退未端到端运行 |
| MAC-008 | REVIEW | 实际报告与导出 UI 已运行；异常资源及失败分支尚未触发 |
| MAC-009 | DONE | run `47603317199` 双架构、App 组装/签名、自测、截图和包均通过 |
| MAC-010 | DONE | Universal 包、签名、自测、安装、启动及列明的 UI 路径已验证 |
| MAC-011 | BLOCKED | 当前蓝牙不可用；设备写入还需用户对测试设备明确授权 |
| MAC-012 | REVIEW | AUD-060 已完成结构化图表身份改写并通过构建；真实运行性能数据未知 |
| MAC-013 | REVIEW | R-01~R-17 仍有未运行与未测量项 |

## 2026-12-06 后续：R-07 选择器与 R-10 曲线身份

- **源码版本：** `628d98e618c1cddc8851ab2cc1d125c974492cee`，推送至 `github.com/sxyq/CukControl` 的 `fix/macos-correctness-audit-full-2026-12-06`；未改 Windows 源码、`main` 或上游仓库。
- **R-07：** `src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift:10` 使用共享边框四列模式选项；宽度不足时内部切换 2×2。按钮仍以 `SceneMode.all`、`PanelModel.setScene` 与设备回读状态驱动。当前实现体台账中 17 项为 `NEEDS_VERIFICATION`；完整 CukControl 产品构建退出码 0、耗时 51.04 秒，实时窗口截图未运行。
- **R-10 / AUD-060：** `src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift:16` 把字符串身份改为 `ChartReading.ID(port:time:)`；源码调用关系为 `PanelView.dashboardPanel` → `PowerChartView.plot` → `ForEach(tracks[port])` → `ChartReading.id`。真实采样点数量、身份读取频率与性能变化未知。
- **增量构建：** `swift build --package-path src/macos --product CukControl --jobs 1 -Xswiftc -j1` 退出码 0、5.904 秒；`task-resources` 采用 1 worker/1 thread、`throttle=true`。子进程 CPU 4.513 秒、平均 0.764 核、等待子进程最大 RSS 423,755,776 B（不是任务树峰值）；任务树平均/峰值内存和运行期间 swap 未知。启动时可用内存 3,357,212,672 B、swap 空闲 1,169,036,410 B、压力 normal，建议内存预算 0。
- **索引：** CodeGraph 145 个文件、5,678 个节点、14,905 条边、14 条未解析引用；Swift 索引 macOS 2,739 个符号、Windows 2,392 个符号、2,585 个审阅候选及 216 条需求映射。当前 macOS 1,611 个实现体：`REVIEWED_OK` 1,519、`FIXED` 21、`NEEDS_VERIFICATION` 55、`NEEDS_MEASUREMENT` 16；无当前实现体 `STALE` 或 `NOT_REVIEWED`。
- **源码目录：** 38 个 Swift 文件位于 `CuktechBle`（3）、`CuktechCore`（15）、`CuktechTray`（20）；最大 `DeviceSession.swift` 812 行。
- **实际运行：** `/Applications/CukControl.app` 的 PID `5783` 继续运行；本轮没有安装、重启或打开新窗口。应用界面、CPU、内存、I/O、延迟和帧呈现的本轮运行验证均未执行；没有性能收益数据。

## 下一步

1. 当前本机缺少 Xcode/XCTest；远端当前提交测试已通过。
2. 最终安装版蓝牙当前不可用；恢复后可做只读连接，任何端口、模式或定时写入仍须用户授权。
3. GitHub Releases 当前无发布资产，下载、签名身份与失败回退无法实测。
4. 15 个性能候选尚无目标运行负载；CPU、内存、GPU、I/O、延迟和帧数据未知。

## 2026-12-06 接续：原始需求、最终模式设计与索引复核

### 原始来源核对

本节针对用户提供的当前提示词 `e560b790-0b5c-4e60-9290-61a46a72bf44/已粘贴的文本.txt`，执行范围以本地整改分支 `628d98e618c1cddc8851ab2cc1d125c974492cee` 为基线。任务中未发生 Windows 正式源码改动。

| 来源ID | 文件/来源 | 实际内容与有效性 | 状态 |
|---|---|---|---|
| SRC-001 | `e560b790-0b5c-4e60-9290-61a46a72bf44/已粘贴的文本.txt` | 本轮全量复核、UI-001~039、文档、六表、R-01~17、性能与验收要求 | 已完整读取；当前有效 |
| SRC-002 | `2c5b2b09-fc8f-42c5-a7ce-06322bc70e07/已粘贴的文本.txt` | 全仓文档整理、目录规划与源码审核原始要求 | 已读取；与 SRC-003、004 内容一致 |
| SRC-003 | `58973883-ab27-41d6-beae-2a211dd834d6/已粘贴的文本.txt` | 同一份工程整理提示词 | 已读取；重复来源，不另立需求 |
| SRC-004 | `c6ab975c-7e84-4134-83ca-18426099f6d4/已粘贴的文本.txt` | 同一份工程整理提示词 | 已读取；重复来源，不另立需求 |
| SRC-005 | `8e556984-d953-44ec-84f3-a2025b9eeb6b/已粘贴的文本.txt` | Windows 旧版/现行版对照与规划 | 已读取；仅历史行为对照，不授权改 Windows |
| SRC-006 | `CukControl_Final_Mode_Design.zip` | 1,202,398 B；含 `01_生图参考.png`、`02_原始截图.png`、`03_最终设计.svg`、`04_完整界面预览.png`、`05_CODEX_执行提示词.md`、`06_视觉规格.md`、`07_像素校验.json`、`README.md` | 已完整读取；当前唯一有效模式设计 |
| SRC-007 | `CukControl_Mode_Design_Package.zip` | 本机 Downloads 与已跟踪工程文件未发现 | 缺失；不作为当前方案来源 |
| SRC-008 | `CukControl_Mode_Design_SVG_Package.zip` | 本机 Downloads 与已跟踪工程文件未发现 | 缺失；不作为当前方案来源 |
| SRC-009 | `CukControl-0.3.0-mac.zip` | 已有应用发布包，不是模式设计包 | 仅发布产物，不用于 UI 规格 |
| SRC-010 | 用户在最终 ZIP 后回复“这个” | 指定 SRC-006；取代旧 A–E 候选方案 | 已确认 |

最终设计是四列说明型一体式选择器：SVG viewBox 726×250；外框 722×184、圆角16；四列等宽；选中框圆角13；SVG 包含星形、层叠菱面、胶囊接口、天平四种路径，浅蓝选中底与右上勾。`07_像素校验.json` 只证明合成预览框外像素未变，不是应用运行截图。

真实调用链已从当前 Swift 源码与 CodeGraph 查询复核：`DashboardView` → `PanelView.dashboardPanel` → `ModeSelectionCards` → `PanelModel.setScene(mode.value)` → `TrayController.onSetScene` → `TrayDevices.setScene/control` → `DeviceSession.setSceneMode` → MIoT SET 后 GET 设备回读。选择态由 `snapshot.sceneMode` 决定，断连/busy 禁用；未发送真实 BLE 写入。

### UI-001~UI-039 逐项状态

下表采用最终设计 ZIP、源码及本轮隔离运行证据。产品 `DashboardView` 在隔离 Debug 应用中运行；真实设备读数和正式安装版流程单独标注。

| ID | 验收项与证据 | 初始状态 | 动作/结果 | 最终状态 |
|---|---|---|---|---|
| UI-001 | AI、数码生态、单口、均衡次序 | 四项在运行界面按 `SceneMode.all` 顺序显示 | 四种模式状态均可切换 | PASS |
| UI-002 | 四个图标与模式含义 | 最新 SwiftUI 路径图标在 Dashboard 中显示 | 实际截图可见；未做 SVG 像素差分 | PARTIAL |
| UI-003 | 图标轮廓逐元素对照 SVG | 路径已按设计实现并实际渲染 | 逐点轮廓比较未做 | PARTIAL |
| UI-004 | 图标颜色、线宽 | 浅深色主题均实际显示 | 颜色/线宽像素比对未做 | PARTIAL |
| UI-005 | 图标尺寸 | 正式模式卡组件实际显示 | 未记录图形独立像素尺寸 | PARTIAL |
| UI-006 | 图标位置 | 正常四列与2×2布局均截图 | 未与设计图测量坐标差 | PARTIAL |
| UI-007 | 控件排列 | 926×797 pt四列；620×720 pt完整2×2 | 两种布局均实际显示 | PASS |
| UI-008 | 共用外框结构 | 四项置于同一外框内 | 实际截图可见 | PASS |
| UI-009 | 控件等宽 | 四列/2×2选项等宽排列 | 实际布局可见 | PASS |
| UI-010 | 外框圆角 | 四列及窄窗截图均显示圆角外框 | 实际布局可见 | PASS |
| UI-011 | 内部选中圆角 | 四个选中态均实际显示 | 实际布局可见 | PASS |
| UI-012 | 外框边线 | 浅深色均实际显示主题边线 | 设计色值精确差异未测 | PARTIAL |
| UI-013 | 横竖分隔线 | 四列及2×2分隔线可见 | 实际布局可见 | PASS |
| UI-014 | 留白与间距 | 两种尺寸均运行并截图 | 未作设计图像素差分 | PARTIAL |
| UI-015 | 标题字号/字重 | Dashboard 中实际显示标题 | 精确字重/像素高度未测 | PARTIAL |
| UI-016 | 说明字号/行距 | 四种模式说明实际显示 | 换行及像素间距未逐项测量 | PARTIAL |
| UI-017 | 原始说明文字 | 实际内容来自 `SceneMode.all` 的 `mode.hint` | 屏幕文本与源码一致 | PASS |
| UI-018 | 选中背景 | 四选中态及浅深色均运行显示 | 与参考色值像素比较未做 | PARTIAL |
| UI-019 | 选中描边 | 四个选中状态均实际显示描边 | 线宽/透明度精确差异未测 | PARTIAL |
| UI-020 | 选中勾圈 | 系统勾圈在各选中态可见 | SVG 图形差异未逐像素对比 | PARTIAL |
| UI-021 | 未选中态 | 实际截图显示无额外卡片阴影或彩色底座 | 已观察 | PASS |
| UI-022 | hover | 未采集鼠标悬停状态 | 状态未知 | BLOCKED |
| UI-023 | pressed | 未采集按下状态 | 状态未知 | BLOCKED |
| UI-024 | 键盘焦点 | 未执行键盘焦点操作 | 状态未知 | BLOCKED |
| UI-025 | disabled | 断连/busy隔离状态显示禁用逻辑 | 原生禁用态视觉细节未测 | PARTIAL |
| UI-026 | busy | 隔离界面实际显示 busy 状态 | 模拟状态，不代表 BLE 行为 | PASS |
| UI-027 | 断连 | 隔离界面实际显示断连状态 | 模拟状态，不代表 BLE 行为 | PASS |
| UI-028 | 未知/等待回读 | 隔离界面显示未知/等待态且未本地伪造选中 | 模拟状态 | PASS |
| UI-029 | 四种设备回读 | 未连接真实充电器 | 真实 BLE 回读未验证 | BLOCKED |
| UI-030 | 点击区域 | 四种模式选中状态均通过实际点击切换 | Dashboard 操作通过 | PASS |
| UI-031 | 浅色模式 | 隔离 Dashboard 实际以浅色显示 | 截图已保存 | PASS |
| UI-032 | 深色模式 | 隔离 Dashboard 实际以深色显示 | 截图已保存 | PASS |
| UI-033 | 正常宽度 | 926×797 pt、侧栏收起时显示四列 | 实际截图已保存 | PASS |
| UI-034 | 窄窗宽度 | 620×720 pt、侧栏展开时2×2完整显示 | 下限夹持后无裁切 | PASS |
| UI-035 | 辅助技术 | Dashboard 控件可由辅助功能树观察 | 标签与选中语义未逐项验证 | PARTIAL |
| UI-036 | Reduce Motion | 本轮未切换系统 Reduce Motion 设置 | 运行结果未知 | BLOCKED |
| UI-037 | ROI 外界面保持 | 设备图与周边布局在截图中保留 | 参考图像素差分未做 | PARTIAL |
| UI-038 | 最新源码真实渲染 | 正式 `DashboardView` 在隔离 Debug 应用内实际渲染 | 未启动正式安装版 | PASS |
| UI-039 | SVG 对照真实渲染 | 最新 UI 已实际渲染并截图 | 与 SVG 的逐元素差分未做 | PARTIAL |

UI 统计：39 项，PASS 18、PARTIAL 16、BLOCKED 5；FAIL 0。真实 BLE 回读、hover/pressed、键盘焦点及 Reduce Motion 仍未验证；模式图形与最终 SVG 的精确像素差异尚未量化。

### 正式需求 R-01~R-17

| ID | 当前源码/静态依据 | 本轮验收结果 | 状态 |
|---|---|---|---|
| R-01 | `CukControlApp`、`TrayController`、dashboard | 源码审阅继承有效；本轮产品构建通过，未重新运行窗口 | PARTIAL |
| R-02 | `WizardWindow`、`XiaomiClient`、`JSONValue` | 核心解析已有旧 SHA 测试证据，本轮未运行 XCTest | PARTIAL |
| R-03 | `BleScanner`、`CBMibleLink`、`MibleSession`、`DeviceSession` | 连接/认证源码已有审阅，当前没有 BLE 会话 | PARTIAL |
| R-04 | `TrayDevices` 多设备容器和持久设置 | 源码保持，本轮未实机切换 | PARTIAL |
| R-05 | `MiotCodec`、`DeviceSession.refreshOnce`、读数面板 | 读数源码保持，当前设备无实时值 | PARTIAL |
| R-06 | `PanelModel.setPort`、`DeviceSession.setPortEnabled` | 本轮无真实端口写入 | PARTIAL |
| R-07 | `SceneMode.all`→选择器→`setSceneMode`→GET 回读 | SVG 图标重绘并构建通过；无窗口/真机验收 | PARTIAL |
| R-08 | `DeviceSession.reloadSettings`、设置窗 | 源码保持，设备设置未重读 | PARTIAL |
| R-09 | `ClockSchedule` 与设备倒计时实现 | 源码保持，实际定时器未运行 | PARTIAL |
| R-10 | `PowerChartView`、`PowerHistory`、`CaptureTraceView` | 结构化 chart ID 已构建；运行曲线及性能未知 | PARTIAL |
| R-11 | 本机 JSON/gzip 归档、恢复、删除和 CSV | 代码保留；本轮未启动当前 build 进行归档路径验收 | PARTIAL |
| R-12 | App 安装/卸载路径 | 当前 CukControl.app 未替换，最新安装状态未验收 | PARTIAL |
| R-13 | `SMAppService` 登录启动 | 源码映射存在，本轮未操作系统启动设置 | PARTIAL |
| R-14 | updater 与公开发布资产 | 本轮不读取 GitHub/Release；下载、签名与回滚未运行 | BLOCKED |
| R-15 | Keychain/本机设置、日志与归档 | 源码审阅保留，本轮没有运行时隐私验收 | PARTIAL |
| R-16 | `DeviceEntityView`、`ChargerSceneView` | 不改3D/平面；当前正式 App 未打开验证 | PARTIAL |
| R-17 | 统一应用图标与资源 | 模式设计包未要求改 App 图标；最新 App bundle 未重建安装 | PARTIAL |

R 统计：17 项，PARTIAL 16、BLOCKED 1、PASS 0、FAIL 0。产品需求实现与运行验收分开记录。

### 文档及六张 CSV 的核查摘要

- 正式 `docs/` 清点为80份（清理前）：68份原位保留、10份更新、2份旧交接页删除；当前 `docs/` 有78份 Markdown。仓库另有9份根目录/源码/工具说明，均保留。`python3 tools/indexing/function_index.py --check-links` 实测259条本地 Markdown 链接、涉及87个文件，缺失目标0。两个旧交接页已与 handoff 内容比较；有效状态转由 handoff 承载，源码分支不再保留第二个交接入口。
- 旧交接页仅在本 handoff 状态提交后从源码分支删除，并移除其导航链接；不删除其它用户数据。
- 六表逐行宽度与表头一致、函数精确键无重复：源码/文档映射18×8；macOS符号表2,744×15；Windows符号表2,392×15；函数审阅台账3,175×22；需求映射218×7；当时验证台账15×9。本轮新增Universal证据后，验证台账为16×9。
- 需求映射生成器曾给4条无平台标签、6条无模块文档的条目留空；现按源文件路径补平台/模块文档，并把 `TrayController.wirePanel` 从错误的 `PanelView.swift` 路径改到真实 `TrayController.swift`。当前218条映射平台/模块文档均非空。
- `function_index.py` 过去对同逻辑身份的多个同签名闭包取最近行号，会把旧人工状态赋给错误闭包。现只在唯一同签名项，或唯一逻辑身份且没有签名候选时回配；重复闭包身份保留旧 `STALE`，当前新实现不自动继承结论。
- 重生成后当前 macOS 有1,612个实现体；模式选择器18个当前实现体的状态已登记，旧 SF Symbols 映射方法单列 `DELETED`。历史 `STALE` 按源码片段与调用身份分类并留在原台账，不批量改为已审阅。

### 文档清理逐份记录

本表登记清理前的80份正式 `docs/` 文件（当前保留78份）及另外9份仓库级说明；两份删除页只留路径与处理证据。KEEP 68、UPDATE 10、DELETE 2、MERGE 0、MOVE 0、ARCHIVE 0、未处理 0、阻塞 0（正式 `docs/`）。另9份仓库级说明均 KEEP。链接证据为本节上方实际链接扫描结果。

| 文档ID | 路径 | 用途 | 处理 | 证据 |
|---|---|---|---|---|
| DOC-001 | `docs/00-总览/README.md` | 总览入口 | UPDATE | 导航改为现有正式目录 |
| DOC-002 | `docs/00-总览/工程架构.md` | 目录职责与数据流 | KEEP | 路径和三模块职责与源码树一致 |
| DOC-003 | `docs/00-总览/开发工作流.md` | 构建与索引入口 | KEEP | 命令指向现存脚本和索引工具 |
| DOC-004 | `docs/00-总览/数据表/README.md` | 六表字段与生成说明 | UPDATE | 补充重复闭包唯一匹配及 DELETED 保留规则 |
| DOC-005 | `docs/00-总览/界面与窗口索引.md` | 界面入口导航 | KEEP | 目标模块存在 |
| DOC-006 | `docs/10-需求/产品需求索引.md` | R-01~R-17 总入口 | UPDATE | R-07 映射到最终选择器行为 |
| DOC-007 | `docs/10-需求/安装与更新/安装与更新.md` | 安装、启动与更新需求 | KEEP | 对应需求模块原位保留 |
| DOC-008 | `docs/10-需求/定时与采集/定时与采集.md` | 定时与采集需求 | KEEP | 对应需求模块原位保留 |
| DOC-009 | `docs/10-需求/应用与设备管理/应用与设备管理.md` | 应用和设备管理需求 | KEEP | 对应需求模块原位保留 |
| DOC-010 | `docs/10-需求/界面与交互/界面与交互.md` | 界面交互需求 | KEEP | 对应需求模块原位保留 |
| DOC-011 | `docs/10-需求/监测与控制/监测与控制.md` | 监测控制需求 | UPDATE | R-07 说明与最终模式实现一致 |
| DOC-012 | `docs/10-需求/账号与连接/账号与连接.md` | 登录、BLE 连接需求 | KEEP | 对应需求模块原位保留 |
| DOC-013 | `docs/10-需求/隐私与本机数据/隐私与本机数据.md` | 本机数据与隐私需求 | KEEP | 对应需求模块原位保留 |
| DOC-014 | `docs/20-源码实现/README.md` | 源码说明导航 | KEEP | 链接目标存在 |
| DOC-015 | `docs/20-源码实现/macOS/CuktechBle.md` | BLE 模块说明 | KEEP | 对应3个 Swift 源码文件 |
| DOC-016 | `docs/20-源码实现/macOS/CuktechCore.md` | Core 模块说明 | KEEP | 对应15个 Swift 源码文件 |
| DOC-017 | `docs/20-源码实现/macOS/CuktechTray-App.md` | App 入口实现 | KEEP | 对应当前源码文件 |
| DOC-018 | `docs/20-源码实现/macOS/CuktechTray-Capture.md` | 采集实现 | KEEP | 对应当前源码文件 |
| DOC-019 | `docs/20-源码实现/macOS/CuktechTray-Dashboard.md` | Dashboard 实现 | UPDATE | 补充 Canvas 图标与选择状态代码位置 |
| DOC-020 | `docs/20-源码实现/macOS/CuktechTray-Devices.md` | 多设备实现 | KEEP | 对应当前源码文件 |
| DOC-021 | `docs/20-源码实现/macOS/CuktechTray-Pairing.md` | 配对实现 | KEEP | 对应当前源码文件 |
| DOC-022 | `docs/20-源码实现/macOS/CuktechTray-Settings.md` | 设置实现 | KEEP | 对应当前源码文件 |
| DOC-023 | `docs/20-源码实现/macOS/CuktechTray.md` | Tray 模块总说明 | KEEP | 对应20个 Swift 源码文件 |
| DOC-024 | `docs/20-源码实现/windows/CuktechLogin.md` | Windows 登录说明 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-025 | `docs/20-源码实现/windows/CuktechMible.md` | Windows BLE 说明 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-026 | `docs/20-源码实现/windows/NativeAot.md` | Windows NativeAOT 说明 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-027 | `docs/20-源码实现/windows/NativeAot/taskbar-component.md` | Windows 任务栏组件说明 | KEEP | 历史/现行行为对照 |
| DOC-028 | `docs/20-源码实现/windows/NativeAot/zorder-fix.md` | Windows 窗口层级记录 | KEEP | 历史实现记录 |
| DOC-029 | `docs/20-源码实现/windows/Platform.md` | Windows 平台层说明 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-030 | `docs/20-源码实现/windows/TrayCore.md` | Windows 核心库说明 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-031 | `docs/20-源码实现/windows/其他源码.md` | Windows 其他模块索引 | KEEP | 仅文档对照，不改 Windows 源码 |
| DOC-032 | `docs/20-源码实现/协议/control-protocol.md` | 实测控制协议 | KEEP | 协议行为依据保留 |
| DOC-033 | `docs/20-源码实现/协议/protocol-research.md` | 协议研究资料 | KEEP | 研究依据原位保留 |
| DOC-034 | `docs/20-源码实现/需求与源码映射.md` | R-01~R-17 到函数映射 | UPDATE | 修正 TrayController 路径并更新 R-07 函数 |
| DOC-035 | `docs/30-测试/验证说明.md` | 测试入口和结果 | UPDATE | 加入本轮真实产品构建及环境边界 |
| DOC-036 | `docs/40-修改记录/README.md` | 修改记录导航 | KEEP | 指向现有记录 |
| DOC-037 | `docs/40-修改记录/macOS/CukControl-函数审阅.md` | 逐函数审阅与风险 | UPDATE | 更新至1,612实现体及当前/历史状态 |
| DOC-038 | `docs/40-修改记录/macOS/CuktechCore-JSONValue.md` | JSONValue 整改记录 | KEEP | 问题与现有源码记录保留 |
| DOC-039 | `docs/40-修改记录/macOS/CuktechTray-Dashboard.md` | Dashboard 改动记录 | UPDATE | 补充最终 SVG 图标修改 |
| DOC-040 | `docs/90-历史归档/README.md` | 历史材料导航 | KEEP | 归档用途明确 |
| DOC-041 | `docs/90-历史归档/macOS/mac-plan-2026-11-24.md` | 旧 macOS 方案 | KEEP | 历史方案，非当前设计来源 |
| DOC-042 | `docs/90-历史归档/windows/design-proposal.md` | Windows 历史设计 | KEEP | 历史参考，不作当前 macOS 需求 |
| DOC-043 | `docs/90-历史归档/windows/rust-spike.md` | Windows Rust 技术验证 | KEEP | 历史技术验证 |
| DOC-044 | `docs/90-历史归档/windows/stack-research.md` | Windows 技术栈研究 | KEEP | 历史研究资料 |
| DOC-045 | `docs/90-历史归档/发行说明/windows/release-0.4.0.md` | Windows 0.4.0 中文发行说明 | KEEP | 历史发行记录 |
| DOC-046 | `docs/90-历史归档/发行说明/windows/release-0.4.4.en.md` | Windows 0.4.4 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-047 | `docs/90-历史归档/发行说明/windows/release-0.4.4.md` | Windows 0.4.4 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-048 | `docs/90-历史归档/发行说明/windows/release-0.4.5.en.md` | Windows 0.4.5 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-049 | `docs/90-历史归档/发行说明/windows/release-0.4.5.md` | Windows 0.4.5 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-050 | `docs/90-历史归档/发行说明/windows/release-0.4.6.en.md` | Windows 0.4.6 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-051 | `docs/90-历史归档/发行说明/windows/release-0.4.6.md` | Windows 0.4.6 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-052 | `docs/90-历史归档/发行说明/windows/release-0.4.7.en.md` | Windows 0.4.7 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-053 | `docs/90-历史归档/发行说明/windows/release-0.4.7.md` | Windows 0.4.7 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-054 | `docs/90-历史归档/发行说明/windows/release-0.5.0.en.md` | Windows 0.5.0 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-055 | `docs/90-历史归档/发行说明/windows/release-0.5.0.md` | Windows 0.5.0 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-056 | `docs/90-历史归档/发行说明/windows/release-0.5.1.en.md` | Windows 0.5.1 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-057 | `docs/90-历史归档/发行说明/windows/release-0.5.1.md` | Windows 0.5.1 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-058 | `docs/90-历史归档/发行说明/windows/release-0.5.10.en.md` | Windows 0.5.10 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-059 | `docs/90-历史归档/发行说明/windows/release-0.5.10.md` | Windows 0.5.10 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-060 | `docs/90-历史归档/发行说明/windows/release-0.5.2.en.md` | Windows 0.5.2 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-061 | `docs/90-历史归档/发行说明/windows/release-0.5.2.md` | Windows 0.5.2 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-062 | `docs/90-历史归档/发行说明/windows/release-0.5.3.en.md` | Windows 0.5.3 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-063 | `docs/90-历史归档/发行说明/windows/release-0.5.3.md` | Windows 0.5.3 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-064 | `docs/90-历史归档/发行说明/windows/release-0.5.4.en.md` | Windows 0.5.4 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-065 | `docs/90-历史归档/发行说明/windows/release-0.5.4.md` | Windows 0.5.4 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-066 | `docs/90-历史归档/发行说明/windows/release-0.5.5.en.md` | Windows 0.5.5 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-067 | `docs/90-历史归档/发行说明/windows/release-0.5.5.md` | Windows 0.5.5 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-068 | `docs/90-历史归档/发行说明/windows/release-0.5.6.en.md` | Windows 0.5.6 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-069 | `docs/90-历史归档/发行说明/windows/release-0.5.6.md` | Windows 0.5.6 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-070 | `docs/90-历史归档/发行说明/windows/release-0.5.7.en.md` | Windows 0.5.7 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-071 | `docs/90-历史归档/发行说明/windows/release-0.5.7.md` | Windows 0.5.7 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-072 | `docs/90-历史归档/发行说明/windows/release-0.5.8.en.md` | Windows 0.5.8 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-073 | `docs/90-历史归档/发行说明/windows/release-0.5.8.md` | Windows 0.5.8 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-074 | `docs/90-历史归档/发行说明/windows/release-0.5.9.en.md` | Windows 0.5.9 英文发行说明 | KEEP | 与中文版本分别保留 |
| DOC-075 | `docs/90-历史归档/发行说明/windows/release-0.5.9.md` | Windows 0.5.9 中文发行说明 | KEEP | 与英文版本分别保留 |
| DOC-076 | `docs/90-历史归档/开发日志.md` | 历史开发记录 | KEEP | 历史信息与当前状态分开 |
| DOC-077 | `docs/README.md` | 文档总入口 | UPDATE | 导航到现有目录并移除失效交接入口 |
| DOC-078 | `docs/assets/marketing/coolapk-介绍稿.md` | 商店宣传文案 | KEEP | 独立内容保留 |
| DOC-079 | `docs/00-总览/交接/当前工作状态.md` | 旧交接状态快照 | DELETE | 内容已过期；当前状态由 `handoff/02_STATUS.md` 承载 |
| DOC-080 | `docs/00-总览/交接/新对话启动提示词.md` | 旧交接提示词 | DELETE | 内容已过期；启动入口由 `handoff/00_START.md` 承载 |
| DOC-081 | `AGENTS.md` | 项目工作规则 | KEEP | 根目录规则文件，未改 |
| DOC-082 | `CHANGELOG.en.md` | 英文发行记录 | KEEP | 根目录历史发行文档 |
| DOC-083 | `CHANGELOG.md` | 中文发行记录 | KEEP | 根目录历史发行文档 |
| DOC-084 | `README.en.md` | 英文项目入口 | KEEP | 根目录项目说明 |
| DOC-085 | `README.md` | 中文项目入口 | KEEP | 根目录项目说明 |
| DOC-086 | `src/macos/README.md` | macOS 源码说明 | KEEP | 源码目录入口 |
| DOC-087 | `src/windows/libraries/CuktechLogin/DevCheck/README.md` | Windows DevCheck 工具说明 | KEEP | 仅作 Windows 对照 |
| DOC-088 | `src/windows/libraries/CuktechLogin/README.md` | Windows 登录库说明 | KEEP | 仅作 Windows 对照 |
| DOC-089 | `tools/protocol/windows/token-fetch/README.md` | Windows 协议工具说明 | KEEP | 工具用途文档保留 |

### 本轮真实构建与运行边界

- 最终 SVG 的四组路径已在 `ModeSelectionCards.swift` 逐段转为 Canvas Path；真实设备操作链和 `mode.value` 未改。完整产品构建退出码0、task-resources耗时53.808秒；细调连接器线宽后增量构建退出码0、3.889秒。固定1 worker/1 thread。
- 最新启动快照：16 GiB；可用2,389,131,264 B；swap 空闲878,444,544 B；压力warning、预算0，使用普通磁盘并 throttle。最后一次任务等待子进程 CPU3.617秒、均值0.930核、最大RSS423,985,152 B（仅等待子进程，不是任务树峰值）；任务树均值/峰值内存及运行期间 swap 未知。
- 产品编译通过不构成 XCTest、Universal、签名安装、真实 UI 或设备验收。当前 `/Applications/CukControl.app` PID 5783 未替换、未重启；没有新运行截图。
- 本轮未读取 GitHub 或触发 CI/Actions；只推送获准的源码与 handoff 提交，不改 Windows 源码。

## 2026-12-06 最终接续结果

### 源码版本与提交

- Swift 源码版本：`39b0130382b372377a30bcbc7d4710b8b2f970ea`。本轮源分支提交 `faa4f1fbdc6b3a65efad5c9972e5d766fe33f5a5` 只含正式文档、索引工具和 CSV；它之后没有 Swift 源码变更。
- `faa4f1f` 已推送到 `origin/fix/macos-correctness-audit-full-2026-12-06`，实际 Git 输出显示从 `39b0130` 快进到 `faa4f1f`。未读取远端、未触发 GitHub Actions、未创建 PR/Release，未改 Windows 源码。
- handoff 变更只写入本分支 `handoff/`；源仓库工作树中用户的未跟踪 `src/macos/` 不纳入提交。

### 原始需求与验收总表

以下总表只统计 `HANDOFF-001` 与 `MAC-001`~`MAC-016` 共17个互斥任务ID；UI、函数、文档、CSV 和测试子项随后分别统计，避免重复计数。

| 专项 | 任务ID数 | 已核查 | 未核查 | PASS | PARTIAL | FAIL | 已修复待验收 | BLOCKED |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 图标与 UI | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 工程目录、逐函数审阅与索引 | 2 | 2 | 0 | 2 | 0 | 0 | 0 | 0 |
| 文档与六张 CSV 清理 | 1 | 1 | 0 | 1 | 0 | 0 | 0 | 0 |
| macOS 优化 | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 正式需求、协议、构建、测试与验收 | 11 | 11 | 0 | 0 | 9 | 0 | 0 | 2 |
| handoff 维护 | 1 | 1 | 0 | 1 | 0 | 0 | 0 | 0 |
| **合计** | **17** | **17** | **0** | **4** | **11** | **0** | **0** | **2** |

图标与 UI 的39条验收为 PASS 11、PARTIAL 15、FAIL 0、FIXED_PENDING_TEST 3、BLOCKED 10；R-01~R-17 为 PARTIAL 16、BLOCKED 1。当前界面未显示新 App，UI 状态不并入 PASS。

### 文档逐项清理合计

- 正式 `docs/` 清理前80份 Markdown：KEEP 68、UPDATE 10、DELETE 2；当前保留78份。
- 仓库级 `AGENTS.md`、根 README/CHANGELOG、源码及工具 README 共9份：均 KEEP。
- 共核对89个文档记录，当前项目87份 Markdown；待处理0，阻塞0。DOC-001~089 的路径、用途、处理和依据已逐行登记在本文件前面的清理台账。
- 源码分支 `python3 tools/indexing/function_index.py --check-links`：259条本地 Markdown 链接、87个文件、缺失0；handoff 工作树复用同一链接工具核对182条、69个 Markdown 文件、缺失0。

### 当前函数索引与历史身份

- 38个 Swift 文件、1,612个当前实现体：`REVIEWED_OK` 1,519、`FIXED` 21、`NEEDS_VERIFICATION` 56、`NEEDS_MEASUREMENT` 16；当前实现体 `STALE` 0、`NOT_REVIEWED` 0。
- 历史审阅身份588条保留为 `STALE`，逐条按历史函数体和当前候选分为：单候选正文重复443、多候选匹配16、正文不同103、无当前逻辑候选23、历史工作树快照缺失3。1条旧 `ModeSelectionCards.symbol` 确认为删除并标记 `DELETED`，生成器已重跑且保留该状态。
- 六表分别为18×8、2,744×15、2,392×15、3,175×22、218×7、16×9；行宽与列数一致，MacOS符号和函数精确键重复数0，需求映射 `platform` 与 `module_doc` 空值0。Windows符号表2,392行保持原内容。
- 索引实数：CodeGraph 145文件、5,682节点、14,912边、8条未解析引用；Swift符号表 macOS 2,744、Windows 2,392；审阅候选2,586，需求映射218。

### 性能状态

- 16条函数实现体仍为 `NEEDS_MEASUREMENT`：`DeviceSession.refreshOnce` 与3个内部GET闭包、`DeviceSession.reloadSettings` 与2个内部实现、`PowerHistory.add` 两项及 `statistics`/`cumulativeOutput`/`portSamples`、`ChartReading.id`、`PowerChartView.init`、`PowerChartView.plot`、`LogFile.append`。
- `ChartReading.id` 已从字符串插值改为 `(port,time)` 的 `Hashable` 身份；源码构建通过，但没有真实运行中的调用量、CPU、内存分配、延迟或帧呈现前后数据。其他历史模块级候选见 `handoff/macos-audit/performance/README.md`，运行测量均未知。

### 最新版本验证与剩余事项

| 验证项 | 状态 | 当前证据 |
|---|---|---|
| 完整源码/需求静态审阅 | PASS | 38个 Swift 文件、1,612个实现体、R-01~R-17、协议及调用链登记 |
| `git diff --check` | PASS | 源分支提交前退出码0 |
| Markdown 链接 | PASS | 259条目标全部存在 |
| 函数索引重生成 | PASS | 2,744 macOS、2,392 Windows符号；旧 `DELETED` 与人工状态保留 |
| 需求映射 | PASS | 218行；`platform` 与 `module_doc` 无空值 |
| SwiftPM 产品构建 | PASS | CukControl完整构建退出码0、53.808秒；末次图标微调增量3.889秒 |
| Core XCTest | BLOCKED | CommandLineTools 无 XCTest 模块，测试用例未执行 |
| BLE XCTest | BLOCKED | 同一本机 XCTest 环境缺失条件 |
| Linux 协议/核心测试 | PARTIAL | 仅历史 SHA `ab00ef826250dcb2dad09125d5d60fb1ce546302` 的 run `47603317199` 有103/103结果；当前未触发 CI |
| Universal 双架构 | PASS | 当前 Swift 代码 SHA `39b0130`；`scripts/macos/build-universal.sh` 完成，生成双架构产品 |
| lipo 架构 | PASS | 二进制实际包含 arm64 与 x86_64 |
| App Bundle 组装 | PASS | 临时 `CukControl.app` 组装完成，大小7.2 MiB |
| 资源完整性 | PASS | `AppIcon.icns` 与 `UltraTree-device.png` 实际存在 |
| 签名与 `--selftest` | PASS | ad-hoc 签名 `codesign --verify` 与自测均通过 |
| ZIP 归档 | PASS | 临时 `CukControl-0.3.0-mac.zip` 4,334,611 B；`unzip -t` 无错误 |
| 最新真实 UI 截图 | BLOCKED | 当前安装 App PID 5783 未替换、退出或重启；无新窗口截图 |
| 四模式隔离状态 | BLOCKED | 仓库无可用的模式 UI 模拟入口；未新增 mock 或假数据 |
| 浅深色/窄宽/键盘焦点 | BLOCKED | 需显示更新后的真实窗口，当前安装进程保持原样 |
| 真实性能回归 | BLOCKED | 无运行工作负载与同条件前后采样 |
| 代码版本与本地包关系 | PASS | 本地包由 SHA `39b0130` 的 Swift 代码构建；随后 `faa4f1f` 只改文档、索引脚本与 CSV |

本次 Universal 采用 `task-resources` 计划：启动预算内存0、swap余量低于2 GiB、压力 warning；未停止任务，固定1 worker/1 thread、throttle=true、普通磁盘、降低调度优先级运行。耗时138.590秒，exit 0；SwiftPM 99.37秒；已等待子进程 CPU 148.532秒、平均1.072核、最大RSS 1,100,349,440 B（非任务树峰值）；任务树平均/峰值内存、运行中swap、GPU未知。临时 `.app` 与 ZIP 已移入废纸篓，当前安装 App 未变更。

验证子项合计20：PASS 13、PARTIAL 1、BLOCKED 6。剩余实质事项为 XCTest、UI真实呈现与设备回读、运行性能量测；Windows 正式源码未修改。

## 函数索引与 macOS 性能接续

### 提交与范围

- 源码提交 `78e1e7ef1a2d534d3778b1b5bfde9366f77e95d4`；索引提交 `7672ffc`；执行证据提交 `7c5a363`。源分支 `fix/macos-correctness-audit-full-2026-12-06` 已由 Git 输出确认推送至 `origin`；未读取远端、未触发 Actions/CI。
- 38 个 macOS Swift 文件已按 Core 15、BLE 3、Tray 20 覆盖性能源码阅读；Windows 正式源码未修改。

### 函数索引和旧身份处置

- 当前活动台账 2,584 行；macOS 实现体 1,610 个：`REVIEWED_OK` 701、`FIXED` 7、`NEEDS_VERIFICATION` 501、`NEEDS_MEASUREMENT` 14、`NOT_REVIEWED` 387、`STALE` 0。
- 历史归档 631 行：588 条旧 `STALE`、42 条旧 `REVIEWED_OK`、1 条旧 `DELETED`。原588条逐项分类为正文唯一候选443、正文不同103（签名唯一但正文变化41、唯一逻辑候选但签名变化15、多个当前候选47）、无逻辑候选23、正文相同且多候选16、工作树快照不可恢复3。23条无候选记录逐项处置为敏感日志移除6、响应日志辅助函数移除1、合并5、替换2、迁移1、界面重组未能唯一关联5、设置闭包候选3。
- 42 条旧 `REVIEWED_OK` 中，7条正文唯一但父实现改变而不转移状态，2条旧 `PowerHistory.value` 函数内联到 `PowerHistory.add`，33条没有审阅版本号；1条旧模式符号维持 `DELETED`。
- 索引器19项 Python 单元回归通过。覆盖路径移动、行号移动、签名与重载、嵌套闭包、增删拆并、平台边界、快照缺失、归档目标、人工状态与理由去重。
- CodeGraph CLI 1.6.2 同步2个变更文件、81个节点，索引报告146文件、5,725节点、15,086边、up to date；函数索引两轮生成字节差异0，Windows 2,392行字节一致，归档增加0、重入0，需求映射218项。

### 性能改动与测量

| PERF_ID | 实际改动或保留 | 证据与状态 |
|---|---|---|
| PERF-001 | `PowerHistory` 用有效前缀和摊销压缩替代每点 `removeFirst`；重复端口查找合并 | Swift 6.4.2 arm64、`-O`、四口确定性输入、1次预热/3次运行；100、1,000、1,800、10,000 点中位数分别由 0.039/0.391/0.685/10.597 ms 变为 0.032/0.334/0.590/3.585 ms。容量、顺序、样本数、能量及累计输出断言通过；真实 BLE 负载与内存未知 |
| PERF-002 | `NotifyQueue` 用游标摊销压缩 FIFO | 合成5,000帧由1.166–1.186 ms变为0.290–0.680 ms；同机上下文切换波动明显，不报告收益百分比。新 FIFO XCTest 未运行 |
| PERF-003 | `DashboardView.archiveEntries` 排序前建立首位置映射 | 复杂度约 `O(R² log R)` 降为 `O(A + R log R)`；保留同一排序规则，真实报告量和 UI 时间未知 |
| PERF-004 | `LogFile` 调用时保存时间，在串行队列复用 ISO8601 格式器 | 产品构建通过；实际日志频率、队列延迟和 I/O 未测 |
| PERF-005 | `CaptureAccumulator` 保留现有 7,200 样本上限，不引入共享可变缓存 | 7,200次追加/发布合计19.841–22.541 ms与20.322–25.304 ms，代码未变，未宣称收益；完整 SwiftUI 重建和内存树未知 |

完整模块状态见 [MAC-012 性能记录](../performance/README.md) 与 `docs/00-总览/数据表/函数审阅台账.csv`。PowerChart/CaptureTrace 视图重建、真实窗口帧/GPU/内存、归档 I/O、真实 BLE 延迟仍未量测。

### 构建、测试与资源

- `swift build --package-path src/macos --product CukControl --jobs 1 -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1` 退出0；SwiftPM 54.25秒，task-resources 57.666秒，CPU 53.419秒、平均0.926核、等待子进程最大 RSS 861,028,352 B（非任务树峰值）；任务树平均/峰值内存未知。启动快照可用内存2,196,963,328 B、swap空闲1,521,882,234 B、warning压力、建议内存预算0；单工位、throttle=true、普通磁盘执行。编译器提示 CommandLineTools 链接目录和已弃用 RealityKit API。
- 同命令 `swift test` 14.925秒退出1，测试目标在运行前因 `unable to resolve module dependency: XCTest` 编译失败；CPU 13.586秒、平均0.910核、等待子进程最大 RSS 346,488,832 B；任务树内存未知。未更换或安装工具链。
- 双轮索引任务17.563秒、CPU14.900秒、平均0.848核、最大等待子进程RSS47,562,752 B；执行时可用内存2,415,935,488 B、swap空闲1,199,969,402 B、warning压力、预算0。所有重任务均固定一工位，不持续采样或动态调度。
- 没有安装、启动或替换正式 App；没有连接或控制真实 BLE 设备。MAC-012 仍为 `REVIEW`，原因是实际 App CPU/内存/GPU/帧/I/O 和 BLE 时延未知；`local-xctest` 保持 `BLOCKED`。

## 2026-12-07 前一阶段快照（源码 `1b92e70`）

### 源码台账与历史身份

- 最新代码 SHA `1b92e7092b1bef98155754b2e2c8c2351eee839f`；历史分类提交 `8ad117f`、Universal证据提交 `a314de8`、UI启动边界记录 `757a7bc` 已推送至 `origin/fix/macos-correctness-audit-full-2026-12-06`，最近Git输出 `a314de8..757a7bc`。没有修改 Swift 产品代码。
- 当前 macOS 38个Swift文件、1,617个实现体：1,502 `REVIEWED_OK`、95 `NEEDS_VERIFICATION`、19 `FIXED`、1 `NEEDS_MEASUREMENT`、0 `NOT_REVIEWED`。805个闭包：792 `REVIEWED_OK`、6 `NEEDS_VERIFICATION`、7 `FIXED`、0 `NOT_REVIEWED`。
- 7c5a363历史版本1,610个实现体含501条 `NEEDS_VERIFICATION`、387个 `NOT_REVIEWED` 闭包。501条分类：150条指向未保存工作树（含 `DeviceSession.isRunning`）；242条完整身份仍匹配当前行（195已审阅、46仍待实环境、1已修复）；98条仅能按唯一同签名候选关联且不转移旧状态（97当前已审阅、1仍待实环境）；2条候选签名变化且不转移旧状态；剩余9条为 `CaptureTraceView.swift` 采集报告的1个方法和8个闭包，现迁至 `CuktechCore/History/CaptureReport.swift`，对应当前实现另行审阅。
- 387个旧未读闭包：195个精确身份当前 `REVIEWED_OK`；7个唯一同签名候选当前分别审阅但未继承状态；180个属于重复签名的多候选身份，不按签名赋旧状态；5个 `makePort` 闭包已随报告算法迁入 `CaptureReport.swift`，当前对应实现均已审阅。当前805个闭包全部有单独状态记录。
- 当前95条待核实分类：真实设备/协议50、应用窗口/导出21、本机缺 `XCTest.framework` 18、账号或发布服务5、公开 HTTP header语义1；性能表另有 `CaptureTraceView.init` 1项待量测。逐项明细在源码分支 `docs/00-总览/数据表/函数审阅台账.csv`。
- 索引器现有22项回归通过；两轮生成输出字节相同，历史归档仍为751行，新增0行、重复键0。运行输出 macOS符号2,758、Windows符号2,392、审阅台账2,591行、需求映射228行。

### 归档与性能实测

- 直接运行现有 Release 基准入口，环境 macOS 27.2.1 / Swift 6.4.2 / arm64 / `-O`；1次预热、5次重复，固定1 worker/1 thread、节流开启。任务耗时13.384174秒，CPU11.556671秒，平均0.863458核，等待子进程最大RSS63,275,008B（非任务树峰值）；任务树内存未知。启动可用内存2,279,161,856B、swap空闲757,334,016B，系统压力提示warning；未动态调整执行参数。
- 最新中位数（旧/当前 ms）：PowerHistory 9.227083/4.740458（RSS 7,192,576/7,913,472B）；CaptureStatistics 2.490417/0.114667；图表投影重建/缓存0.103625/0.013458，系列字符串/整数键0.194875/0.050958，两遍/合并扫描0.740708/0.339375；NotifyQueue移头/游标1.898875/1.181708（RSS 6,537,216/6,569,984B）；5,000组Dashboard排序49.549417/21.175042；4视图投影68.856167/16.775292；报告候选6.464875/2.573667；完整报告构造11.959167/12.234500（当前慢2.3%）；20,000次格式器新建/复用1,494.376125/20.790958。输入输出等价，NotifyQueue 20,000帧FIFO断言通过。
- 独立测量：CaptureAccumulator 7,200点0.358667ms、95.612777778Wh、有效6,739秒；`CaptureArchiveReader` 9个文件、12,563压缩字节、9记录、0不可读，原始耗时13.070/14.974/85.687/90.252/285.389ms，中位数85.687250ms，进程RSS9,355,264B；LogFile两写入者共1,000条唯一行，中位数67.343417ms，进程RSS11,157,504B。
- 原始每轮结果、确定性输入与逐项RSS写入源码分支验证台账 `performance-measurement` 行。测量程序为12月6日预编译，编译时 SHA 未记录；本轮运行器记录 `1b92e70`，被测实现文件自 `4cedd1e` 后未变。应用完整报告构造无总提速，归档时间离散；应用级 CPU/内存/GPU/帧/I/O、真实 BLE 延迟仍未知。

### 构建与剩余状态

- `swift build --package-path src/macos --product CukControl --jobs 1 -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1` 在源码 `1b92e70` 退出0；SwiftPM 99.12秒、任务111.6468秒、CPU83.1225秒，等待子进程最大RSS749,518,848B（非任务树峰值）。
- 同参数 `swift test` 因 `unable to resolve module dependency: XCTest` 在测试用例运行前退出；没有 XCTest断言结果。
- `task-resources`单工位完成当前源码Universal Release：SwiftPM 71.42秒、任务74.638502秒、exit0；CPU91.145057秒、平均1.221153核、等待子进程最大RSS970,358,784B（非任务树峰值），任务树内存未知。启动可用内存2,937,864,192B，swap空闲1,822,886,461B，建议内存余量360,883,814B，实际子进程RSS高于建议预算；以单工位、普通磁盘、`throttle=true`继续完成。二进制13,873,512B，`lipo`确认x86_64与arm64。
- `make-app.sh`临时组装7.3M App，ad-hoc签名验证与 `--selftest`通过；`package.sh`生成4,363,588B ZIP，`unzip -t`无错误。临时App与ZIP已删除。正式App未启动：`TrayController.start -> loadDevices -> boot -> DeviceSession.start` 会自动连接已保存且启用的设备；当前没有指定测试充电器，实际窗口、交互和设备验证仍待安全测试环境。
- 95条实环境待项、1项应用性能待测。没有启动正式 App、没有操作真实 BLE、没有修改 Windows产品源码；MAC-001与MAC-012仍为 `REVIEW`，MAC-016为 `DONE`。

## 2026-12-07 最终复核（源码 `ac1d3c4`）

- 当前正式 Swift 文件41个：Core18、BLE3、Tray20；macOS实现体1,628个，状态为1,498 `REVIEWED_OK`、29 `FIXED`、100 `NEEDS_VERIFICATION`、1 `NEEDS_MEASUREMENT`、0 `NOT_REVIEWED`。811个闭包为798/7/6/0。历史38文件版本保持在各自提交记录中，不计入当前文件数。
- 原95项运行/服务事项依赖真实BLE与协议50、窗口/导出21、缺XCTest 18、账号/发布5、公开HTTP 1；另1项 `CaptureTraceView.init` 性能测量。隔离UI入口完成源码审阅与Debug构建，实际窗口等待运行授权。
- CodeGraph本轮增量同步2个文件、144节点；函数索引22项回归通过。人工状态更新后连续生成两次，均新增0条历史记录；历史归档仍为独立CSV。
- Debug `CukControl` 构建退出0，任务13.067秒；最终Universal Release构建退出0，任务128.867秒，CPU116.834秒、平均0.907核、等待子进程最大RSS962,887,680 B（非任务树峰值）；`lipo`分别确认arm64、x86_64。任务树内存均值/峰值未知。构建没有组装、安装或启动App。
- 最终源码 `swift test` 因本机无 `XCTest.framework` 于用例执行前退出；18项 XCTest 未运行。产品在CommandLineTools下Debug及Universal Release构建均通过。
- Release基准二进制SHA-256 `93a9e050fd43b0ae8993154bb80d8dfc5bb08f3d2fea9750c0f871cd3663f0f4`；三轮完整基准与所有配对输出检查通过。CaptureReport构造三轮中位数均略快；真实App性能和曲线窗口刷新未测。29项全部原始样本与进程RSS见 `docs/00-总览/数据表/验证与待办台账.csv` 的 `performance-measurement` 行及 MAC-012。
- 本轮未操作Windows源码、正式App或真实BLE设备；隔离窗口、CSV点击导出、浅深色与宽窄布局仍待授权运行。

## 2026-12-07 最终性能与隔离 UI 收尾（Swift 源码 `7b7c531`）

- 源码分支最新 Swift 代码提交 `7b7c531c955d495f414646ddd0707ff4f63199d3` 已推送到用户仓库整改分支。当前正式 Swift 文件41个，macOS实现体1,638个（1,516 `REVIEWED_OK`、28 `FIXED`、93 `NEEDS_VERIFICATION`、1 `NEEDS_MEASUREMENT`、0 `NOT_REVIEWED`），818个闭包（805/7/6/0）。`function_index.py` 补入 DEBUG 分支实现体识别；索引器22项既有用例通过，重复生成六张表字节一致，历史归档768条且身份重复0。
- 当前源码 Debug `CukControl` 构建退出0；Universal Release退出0，`lipo`确认arm64和x86_64。构建未组装、签名或安装正式App。Swift XCTest 因本机工具链缺少 `XCTest.framework` 未进入用例。
- Release基准由源码 `7b7c531` 构建，二进制SHA-256 `ddd01f7caf312fadc2c5124501176ce54d6f4361b44d3edb9e58c55de638d914`；29项、1次预热、5次计时、连续3轮，配对输出与边界断言通过。完整报告构造旧/当前11.859/11.978ms，未观察到总构造提速；原始计时和RSS在源码验证台账及MAC-012。
- 获准的隔离UI实际显示四模式、浅深色、四端口、实时曲线、采集报告、采样表与CSV（725行、每口181条）；有效窗宽655px。明细窗口与指标切换的AX可见时间分别875ms和462ms，不能当作纯初始化或帧时间。正常控制器窗口、窄窗继续收缩及真实BLE仍未运行。
- 临时测试导出与资源目录已清；唯一尚待释放的 `/tmp/CukControl-isolated-ui.JT4ZL8` 中，PID 89685 仍为 `U` 状态并映射到其中的 `--version` 可执行文件。本轮不再向该进程发信号，也不删除它仍在使用的目录；若进程自然退出后才可清除该临时应用包。其余临时资源目录已按精确路径处理。

## 2026-12-07 最终收尾（源码 `520bc09f19a0e4545ac96612076c5f181eb47a56`）

- 源码整改分支 `fix/macos-correctness-audit-full-2026-12-06` 的 `520bc09` 已推送。当前41个 Swift 文件；1,648个实现体为1,506 `REVIEWED_OK`、49 `FIXED`、93 `NEEDS_VERIFICATION`；813个闭包为795/12/6。索引历史归档914条，重复身份0；连续生成不新增历史项。索引回归22项通过。
- 93条待验证实现按当前文件分布：BLE连接/扫描/会话45；加密与协议会话17；账号/HTTP5；应用/控制器/设置/采集26。它们分别需要真实 BLE/回调、18项 XCTest 可用工具链、账号或公开 HTTP 语义、正式 AppKit 窗口及少量长期采集证据；隔离 Dashboard 运行不替代这些条件。
- 隔离入口缺参/错参/重复参数退出64，初始化失败退出74并清理目录；最终 Cmd-Q 正常退出删除运行目录。另一个裸可执行进程以 SIGTERM 结束，退出143并留下空目录，目录已移入废纸篓；崩溃或 SIGKILL 清理未验证。隔离分支不进入正式 TrayController、配置凭据、定时器、更新或 BLE 路径；隔离应用使用独立临时目录。最终正式 `DashboardView` 实际运行在隔离 Debug 应用中，926×797 pt为四列，620×720 pt为完整2×2；浅深色、3D/经典平面、四个选中态、报告与CSV导出可见。CSV为725行；12张脱敏截图位于 `screenshots/`。模拟UI不表示真机读数。
- 最新 `CukControlApp.swift` 中 `IsolatedUIDemoView.body`（242–316行）已完整阅读：将隔离 `PanelModel` 和独立 `WizardModel` 传入产品 Dashboard；状态切换只改本地快照，导出仅写测试临时目录。符号清单记录该计算属性；总实现体数字仍按既有索引口径统计。
- UI-001至UI-039统计：PASS18、PARTIAL16、BLOCKED5、FAIL0。真实BLE回读、hover、pressed、键盘焦点、Reduce Motion待验证；图标与SVG精确像素对照、辅助技术细目及主题尺寸尚未量化。
- Release Universal二进制13,972,536 B、arm64+x86_64；临时App签名、自测、资源读取和 `CukControl-0.3.0-mac.zip` 完整性均通过，ZIP为4,387,815 B。`CukControlBenchmarks --check`通过；Release基准程序1,460,024 B，SHA-256 `a0f69097d7acb9b02ca716872116f3c5e76e42b331dab622be261cc0ccd40dab`。Release task-resources 209.549秒、CPU167.605秒、平均0.800核、等待子进程最大RSS551,141,376 B；新 Debug 构建155.665秒、CPU133.029秒、平均0.855核、最大RSS873,529,344 B。两次任务树内存/GPU未知。正式安装版未替换，未发布。
- 新 Debug运行175.28秒，用户/系统CPU13.09/4.48秒，最大RSS221,265,920 B，峰值进程内存420,005,256 B，swap和块I/O为0。窗口926×797 pt、缩放1；`PowerChartView.init` 37.488 ms/1,800点，后续32.783、35.308、13.262 ms；`CapturePortReportView.init` 2.792 ms/4记录、724样本；`CaptureTraceView.init` 0.255 ms/181样本。此前7,200保留样本初始化18.780 ms。持续刷新、3D绘制耗时、窗口隐藏/再显示延迟、长采集、GPU及帧呈现未知。
- XCTest 18项未运行：本机 Command Line Tools 无 `XCTest.framework`。真实BLE、更新下载与回退、账号服务及正式 AppKit 启动/设置路径仍待各自环境。PID 89685及旧隔离目录均不存在；本轮临时 App、参数计划、隔离输出目录和 SwiftPM 缓存均已移入废纸篓或清理，已知目标路径不存在。
- 一次较早界面操作曾短暂打开正式 CukControl 后退出，未点设备控制；最后隔离验收没有重启或替换正式安装版。没有修改 Windows 正式源码或触发 GitHub Actions。
