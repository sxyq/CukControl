# MAC-001 逐文件源码阅读与覆盖台账

历史基线 [fdf2e6e](https://github.com/sxyq/CukControl/commit/fdf2e6eac2e533c5a0a45529ffbbd4ad47682853)。上一轮对 mac/Sources 38 个 Swift 正式文件逐文件读取正文（15 Core、3 BLE、20 Tray）。另读五份测试、Package.swift、三个构建打包脚本及 macOS workflow。历史函数索引约 758 项不等于逐函数验收。本表记录历史静态审阅结果，未建立每个实现体的行号/实际测试证据；不得标称 758 项全验收。最新源 5e90e122733d67d296ff87eb7fa59f6201951ec0 的增量为 ChargerSceneView 及三份文档，需重新核查最新实现。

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

上一轮已读的五份测试：GoldenVectorTests、MibleSessionTests、MiotCodecTests、CaptureTests、XiaomiClientTests。当前需重新遍历完整 mac/Tests，而非只读以上五份。上一轮其他测试未逐文件审阅；CI 已运行不等于每份测试源码已读。

## 实施阶段需新增逐实现体台账
每个实际实现体一行，至少为 source_sha,path,start_line,end_line,symbol,caller,requirement_id,review_status,issue_id,fix_commit,test_evidence,next_action。覆盖函数、方法、初始化器、计算属性、关键闭包与状态转换，记录实际阅读范围和分段；未读明确 NOT_REVIEWED。核对函数索引与源码变化，不能将 CSV 索引直接复制为“正确”。完成每批后检查遗漏、函数覆盖、缺陷追踪、实际回归证据；按专题维护详细 CSV/Markdown，避免增加一级负担。
