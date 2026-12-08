# 逐项缺陷台账（历史审计与最新复核任务）

> **2026-12-09 当前版本说明：** 下方保留原 AUD 编号和历史源码证据。当前正式 main 为1c018e05，索引状态与旧人工审阅不一致；先核对实际源版本和对应修复，再处理未关闭缺陷，不能自动把历史修复当作当前测试通过。现行任务见 [05_TASKS](../../05_TASKS.md)。

原证据基线 `fdf2e6eac2e533c5a0a45529ffbbd4ad47682853`；下表描述历史风险与验收标准。2026-12-06 状态索引为历史记录；最新状态见文末2026-12-07收尾及源码分支函数台账。AUD-015 是 AUD-004 日志调用链的补证，不重复计数。

| ID / 优先级 | 原证据路径（相对 mac/Sources，行号为历史基线） | 风险与验收条件 |
|---|---|---|
| AUD-001 P0 | CuktechCore/Account/JSONValue.swift:45–52；XiaomiClient.swift:647–649 | 浮点到整数可能溢出，转换失败/小数可能误判为零。验证非有限、超范围、非整数及合法状态码；严格失败语义。 |
| AUD-002 P0 | CuktechCore/Protocol/Crypto/MibleSession.swift:390–430 | 仅属性匹配，GET/SET 与请求序列号匹配不足；确认实测协议，再验证迟到响应、类型不符与序号回绕。 |
| AUD-003 P0 | CuktechCore/Protocol/Crypto/MibleSession.swift:488–501 | 认证前更新接收计数器；认证通过后原子提交候选状态，验证坏帧、重放/乱序及回绕；协议语义须核查。 |
| AUD-004 P0 | CuktechCore/Protocol/Crypto/MibleSession.swift:251 | 会话密钥日志；删除敏感内容、审查所有日志输出与存储；不将真实日志或凭据提交。 |
| AUD-005 P0 | CuktechCore/Protocol/Crypto/CCM.swift:123–164 | 非空 AAD 分块填充不符标准，非法密钥可终止进程；标准独立向量含非空 AAD、非法参数和篡改认证测试。当前设备会话使用空 AAD，不推断现有连接必失败。 |
| AUD-006 P0 | CuktechBle/Session/DeviceSession.swift:322–343 及 setProtocol/writeSetting/refreshOnce | SET 错误码、GET 回读及实际确认不足；验证设备拒绝、回读失败、未知状态，不误报成功。 |
| AUD-007 P1 | CuktechBle/Session/DeviceSession.swift:231–245；CuktechCore/Protocol/MIoT/Models.swift:196–211 | 缺测保留旧 W/V/A，总功率与行显示可能计入旧值或禁用端口；区分有效、最后读数、缺测和已关，统一各界面。 |
| AUD-008 P1 | CuktechCore/History/Capture.swift:46–61,215–255 | 空载恢复、有效时长、跨档积分口径不一致；验证插拔、阶跃、缺测、时间倒退、共用通道切换与选区/累计一致性。 |
| AUD-009 P0 | CuktechBle/Connection/CBMibleLink.swift | 回调外设身份、连接代次及写操作匹配，跨队列访问；验证延迟/旧回调、取消、重连、通知订阅、写入流控。 |
| AUD-010 P0 | mac/Package.swift:37；mac/scripts/build-universal.sh:16–30、make-app.sh:17–25、package.sh；.github/workflows/macos.yml:47–126 | CukControl 与 CuktechTray 名称不一致；校验真实入口、两架构、包路径与上传；截图失败不可静默成功。 |
| AUD-011 P1 | CuktechTray/Settings/AppSettings.swift:83–128 | 解码失败返回默认值，保存可能覆盖可恢复数据；迁移、损坏备份、原始文件保护及凭据权限测试。 |
| AUD-012 P1 | CuktechTray/Settings/ClockSchedule.swift:97–178 | 执行后持久化失败可能导致重启重复断电、过期任务反复调度；明确执行意图、恢复与失败语义，模拟磁盘写失败。 |
| AUD-013 P1 | CuktechTray/App/CukControlUpdater.swift；About/AboutWindow.swift:60–75；App/CukControlApp.swift | digest 缺失、发布身份、预发布过滤、并发安装、等待超时与失败退出码；明确签名信任策略，失败安全回滚，不擅自发布。 |
| AUD-014 P0 | CuktechCore/Protocol/MIoT/MiotCodec.swift:115–134 | 截断帧、长度和错误码默认；按真实协议区分 ACK/GET/push，验证最小长度、声明长度及宽度，避免无错误码等同成功。 |
| AUD-015 P0（合并 AUD-004） | MibleSession→DeviceSession:173→TrayDevices:200→AppSettings:145 LogFile | 已追踪到本机持久日志；没有证据表明外传；修复与 AUD-004 同一任务。 |
| AUD-016 P1 | CuktechTray/Capture/CaptureResultWindow.swift:244–305,343–359；CaptureArchiveView.swift:51；CaptureTraceView.swift | 原 CSV/复制/明细实现存在，但主要入口切换到四口报告，需恢复 R-11 实际入口；失败 UI 独立于成功状态。 |
| AUD-017 P1 | CuktechTray/Dashboard/ChargerSceneView.swift；DeviceEntityView.swift | RealityKit、纹理、网格、字体、图片/滤镜强制解包与异常；验证失败降级到可用平面视图或明确错误，保留按需绘制。 |
| AUD-018 P0 | mac/Tests/CuktechCoreTests/CaptureTests.swift:104–115,140 | 两个用例七个失败断言；见构建验证记录；先核对用户要求和变更历史，再决定实现还是测试预期需要调整。 |
| AUD-019 P1 | CuktechTray/Dashboard/PanelView.swift:58–144 | JSON 成功但 gzip 失败可能磁盘/UI 不一致；四口归档、退出收尾、恢复、删除与异常处理须验证。 |
| AUD-020 P1 | CuktechTray/Dashboard/PanelView.swift:51–55；Devices/TrayDevices.swift；App/TrayController.swift:406 | 可见性优化可能漏菜单栏显示时主动同步；检查隐藏、重新显示、切设备、最新快照。 |
| AUD-021 P1 | CuktechCore/Protocol/MIoT/Models.swift；CuktechTray/Dashboard/MonitorComponents.swift | 共用计量不等同物理端口不可独立控制；以设备能力与实测协议确认，不重复累加或擅自改变开关语义。 |
| AUD-022 P1 | CuktechBle/Session/DeviceSession.swift；CuktechTray/Devices/TrayDevices.swift；Pairing/WizardWindow.swift；Settings/SettingsWindow.swift；App/TrayController.swift | 检查旧异步任务、绑定、取消、退出期间状态/数据污染；新代次不接收旧结果，保存操作正确收尾。 |
| AUD-024 P1 | 最新 5e90e12 ChargerSceneView.swift | 新 panelImage 将纹理绘入玻璃面；保留用户视觉意图，复核新材质、屏幕数据、亮度、3D/经典平面及资源异常；未真实验收。 |

其他静态风险候选：HTTP Header 和取消、JSON 字符串/递归深度、十六进制边界、云 API 部分失败/区域与加密错误回退、扫描旧超时、窗口与报告选区及样本排序。纳入 MAC-001 的逐函数核查，只有查到实质证据后编号新缺陷，不把候选直接等同已复现。

## 每条问题完成记录
问题 ID；复核源码 SHA；实际文件/函数/调用链及对应 R 编号；最小失败复现/反例；修复策略与兼容边界；改动 SHA；测试命令、结果、链接；真实设备/环境限制；最终状态；下一步。若被证伪则记录证伪理由与证据，不删原记录。所有具体细节可在本三级目录按 AUD ID 新建记录。

## 2026-12-06 历史状态索引

- 当前源码依据：`5230f54ce4d5c368a636af16eab5b1d89db71f49`；完整问题摘要位于该提交的 `docs/40-修改记录/macOS/CukControl-函数审阅.md`，逐函数依据位于 `docs/00-总览/数据表/函数审阅台账.csv`。
- `DONE`：`AUD-001~005`、`AUD-010`、`AUD-014`、`AUD-018`、`AUD-056`、`AUD-059`。相关用例在 run `47603317199` 的 macOS/Linux 测试通过；AUD-010 的双架构构建与应用打包也通过。
- `REVIEW`：`AUD-006~009`、`AUD-011~012`、`AUD-016~017`、`AUD-019~022`、`AUD-024~025`、`AUD-027~034`、`AUD-036~038`、`AUD-040~044`、`AUD-046~048`、`AUD-050~054`、`AUD-057~058`。源码依据已记录，设备写入、故障路径或实测行为仍有未完成项。
- `BLOCKED`：`AUD-013`、`AUD-026`、`AUD-035`、`AUD-039`。GitHub Releases 没有可用发布资产，下载、签名发布者核对及失败恢复未运行。
- `AUD-015` 归入 `AUD-004`。`AUD-034`、`AUD-044`、`AUD-047` 与 15 个实现体仍待性能量测；模块级 CPU、内存、GPU、延迟、磁盘 I/O 与帧呈现数据未知。
- 其他新增审阅项及重复实现结论见最终源码审阅报告；未编号条目不自动记为已复现问题。
- `AUD-059 / MAC-004`：run `47601293629` 的输入 `"invalid"` 可解码为 Base64；`6b91958` 改为非法输入 `%%%` 并保留 `XCTAssertNil`。run `47603317199` 两端通过，状态为 `DONE`。

## 2026-12-07 最新源码状态

源码 SHA `520bc09f19a0e4545ac96612076c5f181eb47a56`；活动函数台账有93条 `NEEDS_VERIFICATION`，按源文件分为 BLE/扫描/会话45、加密/协议会话17、账号/HTTP5、应用/控制器/设置/采集26。Release 双架构、临时 App 签名与自测通过；本机 XCTest、正式安装版窗口、真实 BLE、账号及更新下载/回退分别保持未验证。逐项证据见 [执行收尾](../execution/2026-12-06-full-audit.md#2026-12-07-最终收尾源码-520bc09f19a0e4545ac96612076c5f181eb47a56) 与源码函数台账。
