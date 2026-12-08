# 全局待办与验收任务

状态：TODO=待开始，IN_PROGRESS=实际执行中，REVIEW=静态分析或修改待验证，BLOCKED=确有前置条件阻塞，DONE=对应验收证据齐备；不以讨论代替实际完成。

| ID | 优先级 | 工作 | 状态 | 证据/下一步 |
|---|---|---|---|---|
| HANDOFF-001 | P0 | 建立并隔离交接体系 | DONE | H1 `e050738` 推送命令成功；按当前授权不读取远端，不将交接文件混入源码提交 |
| MAC-001 | P0 | 更新真实源码版本、逐文件逐实现体审核 | REVIEW | Swift 源码 `7b7c531`：41个正式文件（Core18、BLE3、Tray20）、1,638个实现体：1,516 `REVIEWED_OK`、28 `FIXED`、93 `NEEDS_VERIFICATION`、1 `NEEDS_MEASUREMENT`、0 `NOT_REVIEWED`；818个闭包为805/7/6/0。历史 `7c5a363` 的501/387项仍单独保留；当前索引已纳入 DEBUG 分支实现 |
| MAC-002 | P0 | JSON、加密及协议会话正确性 | REVIEW | AUD-001~005、014 已整改；run `47603317199` 对应旧源码 SHA `ab00ef8`，最新源码未运行 XCTest |
| MAC-003 | P0 | BLE 回调/事务、设备控制结果 | REVIEW | AUD-002、003、006、009；本轮无实时 BLE 验证与控制写入 |
| MAC-004 | P0 | 修复现有测试失败 | REVIEW | 索引工具22项既有回归通过；源码 `7b7c531` 的产品 Debug/Universal Release 构建通过；本机缺 `XCTest.framework`，18项XCTest未运行 |
| MAC-005 | P1 | 有效功率、采集积分与缺测 | REVIEW | AUD-007、008、021；最终Release边界验证覆盖有序/乱序、重复时间、缺测及共用计量；真机状态仍未动态验证 |
| MAC-006 | P1 | 配置、定时、归档、生命周期可靠性 | REVIEW | AUD-011、012、019、022；失败注入和睡眠/重连交错未运行 |
| MAC-007 | P1 | 更新安装安全与可靠性 | BLOCKED | AUD-013；公开 Releases 列表为空，下载与回退未端到端运行 |
| MAC-008 | P1 | CSV 导出、窗口刷新、3D/平面异常降级 | REVIEW | Release报告边界结果通过；隔离UI实显四口报告、采样明细和CSV（725行，四口各181条）；正式控制器窗口及3D资源失败路径未运行 |
| MAC-009 | P0 | 构建脚本及 CI 名称、双架构交付 | REVIEW | Swift 源码 `7b7c531` Universal Release退出0、`lipo`确认arm64/x86_64；未组装或安装正式 App，也未运行CI |
| MAC-010 | P1 | 隔离 App 组装及 UI 验收 | REVIEW | 获准的Debug隔离演示已运行，四模式、浅深色、实时曲线、报告和CSV可见；655px为实际有效窗宽，未验证正常控制器窗口及菜单动作；正式配置、TrayController、BLE路径未进入 |
| MAC-011 | P1 | 实际 BLE 设备验证 | BLOCKED | 当前蓝牙 `state=0, authorization=0`；写入需明确授权 |
| MAC-012 | P2 | 真实性能量测、必要优化 | REVIEW | 源码 `7b7c531` 对应Release基准二进制SHA-256 `ddd01f7c…638d914`；29项×3轮、每项1次预热/5次计时，输出断言全部通过。完整报告构造旧/新11.859/11.978ms，未提速；PowerHistory输入10,000、保留1,800、物理数组2,800点，RSS增加约0.49–0.59MB。完整计时、RSS和三轮原值见 [MAC-012](macos-audit/performance/README.md) 与源码验证台账；完整App资源和纯 init 时间未知；隔离UI点击至AX可见875ms、指标切换462ms |
| MAC-013 | P1 | R-01~R-17 逐项验收与最终报告 | REVIEW | R-01~R-17 仍含未运行与未量测事项 |
| MAC-014 | P1 | 按最终设计实现并验收 macOS 四模式选择器 | REVIEW | SVG图标已用SwiftUI路径实现；隔离UI实际显示四模式及选中态、浅深色；655px有效窗宽，窄窗进一步收缩与键盘焦点仍未验证 |
| MAC-015 | P1 | 复核原始需求来源、正式文档和六张 CSV，清理过期交接副本 | DONE | 80 份正式文档逐份登记：68 保留、10 更新、2 份旧交接页删除；另9份根目录/源码/工具 Markdown 保留；六表已核对，交接与源码分支分开 |
| MAC-016 | P1 | 修订函数索引对重复闭包身份的回配并分类历史记录 | DONE | 22项索引回归通过；同身份闭包连续生成、插入/删除/重排/正文变化均有覆盖。7c5a363的501条待核实与387个旧闭包按历史版本单独分类；最终源码811个闭包状态为798 `REVIEWED_OK`、7 `FIXED`、6 `NEEDS_VERIFICATION`。本轮两次连续生成均新增0条归档；Windows符号2,392未变 |

## 当前合计

17个唯一任务ID：DONE 3、REVIEW 12、BLOCKED 2、TODO 0。DONE 为 HANDOFF-001、MAC-015、MAC-016；隔离UI已实跑，但普通窗口路径、XCTest、真实BLE及外部发布服务仍分别保留当前状态。

对应三级缺陷、修复 SHA、测试输出和下一步在 [macOS 专题](macos-audit/README.md) 中按任务维护；本表不堆积实现细节。handoff 的提交结果只按实际 push 输出记录，不执行远端读取。
