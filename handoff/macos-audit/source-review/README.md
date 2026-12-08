# MAC-001 逐文件源码阅读与覆盖台账

> **2026-12-09 当前版本说明：** 以下原文是历史审阅证据（其“当前”仅指所标日期和 SHA）。现行 main 的函数技术说明索引已实际核对：1,672 个唯一实现体，其中构建脚本3个，813闭包，全部 DOCUMENTED、全部 NOT_REVIEWED。当前源码修订字段为 5ce95d67116dd8ab943c62da124c6caaa9387a89。现行五张表以 [权威索引](../../04_SOURCES.md) 为准。旧审阅状态未在当前 CSV 中继承，不得直接声称现行实现全读或全部未读。MAC-018 先按旧审阅实际版本、完整 symbol_id、正文指纹与证据对账；可证实且未变化才继承，变化、缺证、多候选逐项登记。MAC-017 核对文档拆分的 Mermaid 渲染和新增用例记录。具体差异见 [当前状态](../../02_STATUS.md)。本次未执行逐函数源码复审。

历史基线 [fdf2e6e](https://github.com/sxyq/CukControl/commit/fdf2e6eac2e533c5a0a45529ffbbd4ad47682853)。上一轮对 mac/Sources 38 个 Swift 正式文件逐文件读取正文（15 Core、3 BLE、20 Tray）。另读五份测试、Package.swift、三个构建打包脚本及 macOS workflow。历史函数索引约 758 项不等于逐函数验收。本表记录历史静态审阅结果，未建立每个实现体的行号/实际测试证据；不得标称 758 项全验收。最新源 5e90e122733d67d296ff87eb7fa59f6201951ec0 的增量为 ChargerSceneView 及三份文档，需重新核查最新实现。

## 当前逐函数审阅（2026-12-07，源码 SHA `520bc09f19a0e4545ac96612076c5f181eb47a56`）

- 整改源码分支：`fix/macos-correctness-audit-full-2026-12-06`；源码提交 `520bc09` 已推送至 `sxyq/CukControl` 对应分支；正式 Swift 文件41个（Core18、BLE3、Tray20）。
- 当前索引有1,648个 macOS 实现体：`REVIEWED_OK` 1,506、`FIXED` 49、`NEEDS_VERIFICATION` 93、`NEEDS_MEASUREMENT` 0、`NOT_REVIEWED` 0；813个闭包为795 `REVIEWED_OK`、12 `FIXED`、6 `NEEDS_VERIFICATION`。本轮隔离 Dashboard 运行未替代这些条目所需的设备、XCTest、账号或正式窗口证据。
- 精确历史版本 `7c5a363` 的1,610条实现体含501条 `NEEDS_VERIFICATION`；其中150条审阅版本引用未保存工作树，242条与当前身份完全一致（195已审阅、46仍待运行证据、1已修复），98条只能按唯一同签名映射且不转移旧状态（97当前已审阅、1仍待运行证据），2条签名已变且不转移状态，另9条旧采集报告实现已从 Tray 文件迁入 `CuktechCore/History/CaptureReport.swift`，当前对应实现另行审阅。387条旧未读闭包中195条精确身份当前已审阅、7条唯一签名候选当前已审阅但未继承状态、180条属于多候选身份、5条旧 `makePort` 闭包随报告逻辑迁移；当前闭包行均已逐条归类。
- 用户原列运行/服务事项中，隔离UI的模式卡、图表、报告和CSV已由确定性数据实际运行；索引保留93个 `NEEDS_VERIFICATION` 实现体，按当前源码文件为 BLE连接/扫描/会话45、协议加密与会话17、账号/HTTP5、应用/控制器/设置/采集26。18项XCTest因当前 Command Line Tools 缺少 `XCTest.framework` 未进入用例。
- `CaptureTraceView.init` 的源码与 `CaptureResultWindow` 调用已复阅；前一源码版实测初始化18.780ms（7,200保留/7,203输入样本），隔离UI点击采样明细至 AX 窗口可见约875ms，切换电压至 AX 状态可见约462ms。后两者是端到端时间；帧呈现未测。
- 当前历史归档 CSV 有914条数据、重复身份0；索引器新收录 DEBUG 分支中的存活访问器、方法和闭包。22项回归测试通过，两次连续索引生成的六张表均未增加历史条目。CodeGraph上次完整记录为150文件、5,892节点、15,755边；本轮同步1个Swift文件、59个节点，仍有15个未解析引用。活动台账2,622行、需求映射228行。
- 当前源码干净隔离 Debug构建149.66秒，Universal Release128.64秒；`lipo`确认arm64与x86_64。task-resources Debug任务155.665秒、等待子进程CPU133.029秒、平均0.855核、最大RSS873,529,344 B。Release `CukControlBenchmarks` 当前二进制1,460,024 B、SHA-256 `a0f69097d7acb9b02ca716872116f3c5e76e42b331dab622be261cc0ccd40dab`，`--check`通过。29项×3轮原始算法基准来自前一源码 `7b7c531`，本轮保留其测量结果而未重测未改动算法。
- 当前隔离 Dashboard进程运行175.28秒，user/system CPU13.09/4.48秒、最大RSS221,265,920 B、峰值内存占用420,005,256 B、swap及块I/O为0；`PowerChartView.init`为37.488 ms/1,800点，`CapturePortReportView.init`为2.792 ms/4记录、724样本，`CaptureTraceView.init`为0.255 ms/181样本。真实设备和常态刷新未测。已完整阅读 `IsolatedUIDemoView.body`（`CukControlApp.swift:242–316`）；隔离只操作模拟快照和专用临时目录。
- 隔离 UI 实际载入正式 `DashboardView`，显示四模式、四端口、经典平面、浅深色、曲线、四口报告和采样表；在926×797 pt四列及620×720 pt 2×2下均完成截图；CSV为725行、每口181条。一次 LaunchServices 调用未传入隔离参数，短暂进入普通启动并显示“正在连接”和四口断开；未点击设备控制项，`tray.log`保留。后续成功隔离运行直接启动 Debug 可执行文件并在配置加载前分流；本轮未连接真实BLE或重启正式安装版。
- 台账、起止行、调用证据、需求编号、问题号、改动提交、测试证据与剩余风险：源码分支 `docs/00-总览/数据表/函数审阅台账.csv`。函数索引仅用于定位，不替代完整源码阅读。
- `b89e802` 将同一完整台账身份匹配提前于重复签名歧义判断；22项索引回归通过，包含同身份闭包连续生成、插入/删除/顺序变化和正文修改。当前两次生成均保留人工状态，归档行数不变，813个当前闭包均有状态。
- 本轮没有替换正式安装版或操作真实BLE；Debug 隔离窗口已运行，普通 controller 窗口仍待运行证据。

下表为历史风险导航，不再表示尚未进行逐函数阅读；逐项现状以对应源码分支记录为准。

| 相对 mac/Sources 的路径 | 历史静态阅读发现/需验证 |
|---|---|
| CuktechCore/Account/HTTPTransport.swift | 取消传播、Header 归一化待核 |
| CuktechCore/Account/JSONValue.swift | AUD-001 数值边界；字符串与递归深度待核 |
| CuktechCore/Account/XiaomiClient.swift | 状态码、部分请求失败、会话和区域处理 |
| CuktechCore/App/BuildInfo.swift | 版本集中；构建名字冲突 AUD-010 |
| CuktechCore/Device/DeviceSettings.swift | 位掩码合理；固件兼容待测 |
| CuktechCore/History/Capture.swift | AUD-008 统计口径、精度、AUD-018 |
| CuktechCore/History/PowerHistory.swift | 缺测、时间基准及积分一致性 |
| CuktechCore/Protocol/Crypto/AES.swift | FIPS 测试覆盖；非法输入前置条件 |
| CuktechCore/Protocol/Crypto/CCM.swift | AUD-005 非空 AAD、参数错误 |
| CuktechCore/Protocol/Crypto/Hex.swift | 畸形/奇数输入宽松处理待核 |
| CuktechCore/Protocol/Crypto/MiCrypto.swift | 加密失败静默回退待核 |
| CuktechCore/Protocol/Crypto/MibleCrypto.swift | HKDF/HMAC 有黄金向量依据 |
| CuktechCore/Protocol/Crypto/MibleSession.swift | AUD-002/003/004 命令、计数器、日志 |
| CuktechCore/Protocol/MIoT/MiotCodec.swift | AUD-014 截断帧、错误码、长度 |
| CuktechCore/Protocol/MIoT/Models.swift | AUD-007/021 缺测与共用计量 |
| CuktechBle/Connection/CBMibleLink.swift | AUD-009 回调身份、队列、流控 |
| CuktechBle/Scanning/BleScanner.swift | 取消、旧超时、排序开销 |
| CuktechBle/Session/DeviceSession.swift | AUD-006/007/022 写入确认、生命周期 |
| CuktechTray/About/AboutWindow.swift | AUD-013 预发布、更新互斥 |
| CuktechTray/App/CukControlApp.swift | 更新退出码、资源失败 |
| CuktechTray/App/CukControlUpdater.swift | AUD-013 安装身份、超时、恢复 |
| CuktechTray/App/TrayController.swift | AUD-020/022 刷新、退出、复制阻塞 |
| CuktechTray/Capture/CaptureArchiveView.swift | AUD-016 报告入口缺导出 |
| CuktechTray/Capture/CaptureResultWindow.swift | AUD-016 导出不可达、失败显示 |
| CuktechTray/Capture/CaptureTraceView.swift | 选区、积分一致性、历史拼接、开销 |
| CuktechTray/Dashboard/ChargerSceneView.swift | AUD-017/024 初始化降级、最新材质 |
| CuktechTray/Dashboard/DashboardView.swift | 分组、排序、筛选及选区 |
| CuktechTray/Dashboard/DeviceEntityView.swift | AUD-017 图片/滤镜解包及重复生成 |
| CuktechTray/Dashboard/ModeSelectionCards.swift | 依赖设备真实回读 |
| CuktechTray/Dashboard/MonitorComponents.swift | AUD-007/021 缺测与物理控制 |
| CuktechTray/Dashboard/PanelView.swift | AUD-019/020 归档持久化、快照刷新 |
| CuktechTray/Dashboard/PowerChartView.swift | 曲线重复统计、样本有序假设 |
| CuktechTray/Devices/TrayDevices.swift | AUD-004/020/022 日志、会话生命周期 |
| CuktechTray/Pairing/WizardWindow.swift | 取消后网络、日志竞争待核 |
| CuktechTray/Settings/AppSettings.swift | AUD-004/011 配置、凭据、日志 |
| CuktechTray/Settings/ClockSchedule.swift | AUD-012 任务状态持久化 |
| CuktechTray/Settings/SettingsWindow.swift | AUD-006/022 回读、旧绑定任务 |
| CuktechTray/Shared/WindowBackdrop.swift | 责任单一；未发现明确新增缺陷 |

Swift产品构建在源码 `1b92e70` 退出0；`swift test` 在用例启动前因 `unable to resolve module dependency: XCTest` 退出，未运行 XCTest。索引工具22项现有回归均通过。Windows产品源码未改。

## 实施阶段需新增逐实现体台账
每个实际实现体一行，至少为 source_sha,path,start_line,end_line,symbol,caller,requirement_id,review_status,issue_id,fix_commit,test_evidence,next_action。覆盖函数、方法、初始化器、计算属性、关键闭包与状态转换，记录实际阅读范围和分段；未读明确 NOT_REVIEWED。核对函数索引与源码变化，不能将 CSV 索引直接复制为“正确”。完成每批后检查遗漏、函数覆盖、缺陷追踪、实际回归证据；按专题维护详细 CSV/Markdown，避免增加一级负担。
