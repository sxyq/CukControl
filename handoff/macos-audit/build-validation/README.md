# MAC-004 / MAC-009~011 / MAC-013 构建、测试与验收

> **2026-12-09 当前版本说明：** 以下原始构建证据均属历史指定 SHA。v0.3.0 已公开发行；[run 47891935299](https://github.com/sxyq/CukControl/actions/runs/47891935299) 的 Linux、Universal 构建、release asset 均成功，发行说明报告107/103测试及组装签名通过，实际 run head 为 bdb282ef80d41a2f0b19fb05f0c4da81dcc00505。当前 main 1c018e05 与该 run 无共同祖先；完整树 blob 对比发现15个产品 Swift 文件和5个测试 Swift 文件不同。因此现行版本需独立验证，旧“无公开 Release”不再成立，旧本地 XCTest 缺失也不能冒充当前环境状态。见 [02_STATUS](../../02_STATUS.md) / [MAC-004、009](../../05_TASKS.md)。本轮未执行新构建或测试。

## 2026-12-07 最终源码 `520bc09f19a0e4545ac96612076c5f181eb47a56`

- 最终干净隔离 Debug 构建149.66秒、Universal Release构建128.64秒、Release基准程序构建48.32秒；SwiftPM构建固定1 worker/1 thread、普通磁盘及节流。Debug隔离构建对应源SHA `520bc09`；Universal `CukControl` 为13,972,536 B，`lipo`确认arm64+x86_64。
- 临时App组装及签名验证、可执行文件 `--selftest`、资源读取、`CukControlBenchmarks --check` 和 `CukControl-0.3.0-mac.zip` 的 `unzip -t` 均通过；ZIP为4,387,815 B。没有安装、替换或发布应用。
- Release task-resources总耗时209.549秒、等待子进程CPU167.605秒、平均0.800核、等待子进程最大RSS551,141,376 B；干净 Debug 构建155.665秒、CPU133.029秒、平均0.855核、最大RSS873,529,344 B。两次任务树内存/GPU未知；启动预算0、swap余量低于2 GiB，均采用1 worker/1 thread。
- 隔离Debug应用实际载入正式 `DashboardView`；926×797 pt四列、620×720 pt完整2×2、浅深色、3D/经典平面、四种选中态、四口报告与CSV导出均已运行。CSV 725行；12张脱敏截图在 `../screenshots/`。未操作真实BLE。
- 本地18项XCTest未执行，Command Line Tools无法解析 `XCTest.framework`。真实BLE、正式安装版启动、更新下载/回退与账号服务仍需对应环境；没有启动GitHub Actions。
- 隔离 Dashboard 正常进程175.28秒，user/system CPU 13.09/4.48秒、最大RSS221,265,920 B、峰值进程内存420,005,256 B、swap及块I/O为0；实际打开报告与采样明细，Cmd-Q正常退出。持续刷新、GPU与帧呈现没有数据。

## 2026-12-06 接续构建（源码 SHA `78e1e7ef1a2d534d3778b1b5bfde9366f77e95d4`）

- `swift build --package-path src/macos --product CukControl --jobs 1 -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1` 退出0；SwiftPM 54.25秒，task-resources 57.666秒，CPU 53.419秒、平均0.926核、等待子进程最大 RSS 861,028,352 B（非任务树峰值）；任务树平均/峰值内存未知。启动可用内存2,196,963,328 B、swap空闲1,521,882,234 B、压力warning、建议预算0；单工位、普通磁盘、throttle=true。CommandLineTools 搜索路径和 RealityKit API 有警告。
- 同参数 `swift test` 在编译测试目标时因 `unable to resolve module dependency: XCTest` 退出1，14.925秒，测试用例未执行。task-resources CPU 13.586秒、平均0.910核、等待子进程最大 RSS 346,488,832 B（非任务树峰值）；任务树内存未知。产品构建无需 Xcode，测试所选工具链缺少 XCTest 模块。
- 19项 Python 索引回归通过。索引双轮生成字节一致；CodeGraph 1.6.2 同步2个文件、81节点，后续状态为 up to date。
- 索引后两轮运行任务17.564秒、CPU14.900秒、平均0.848核、等待子进程最大 RSS 47,562,752 B；任务树内存未知。纯 Swift 基准原始值见 [MAC-012 性能记录](../performance/README.md)。
- 本轮没有组装、替换或启动 App，也未操作 BLE；最新窗口与真实应用性能未验收。上一份 Universal/App/ZIP 验证对应源码 SHA `39b0130`，不是本源码版本的结果。

## 历史真实 CI 证据（源码 5e90e12）

源 SHA 5e90e122733d67d296ff87eb7fa59f6201951ec0，run [47537429015](https://github.com/sxyq/CukControl/actions/runs/47537429015)。
已读取 [Linux job 145727883444](https://github.com/sxyq/CukControl/actions/runs/47537429015/job/145727883444) 和 [macOS job 145727883757](https://github.com/sxyq/CukControl/actions/runs/47537429015/job/145727883757) 的完整日志并筛出失败断言。

- Linux：77 tests, 7 failures；macOS：81 tests, 7 failures；两边同样两个失败用例、七条断言。不要误记为七个测试用例失败。
- macOS MiBeaconAdvertisementTests 四个通过：testParsesBarePayload、testParsesPayloadWithServiceUUIDPrefix、testRejectsTruncatedPayload、testRejectsWhenMacBitIsClear。
- build (universal)、make app、selftest、launch/screenshot、wizard/panel screenshots、pack、artifact upload 均因 swift test 失败跳过。
- 本轮无本地实际运行；不把 CI 测试目标编译视作正式 Release 构建、签名、App 安装或运行证明。

## AUD-018 七个失败断言

| 文件 CaptureTests.swift | 用例 | 日志实际/预期 |
|---|---|---|
| L140 | testCsvExport | 文件名前缀 XCTAssertTrue 失败 |
| L104 | testResultFormatting | 0.360 vs 0.36 |
| L105 | testResultFormatting | 18.00 vs 18.0 |
| L107 | testResultFormatting | 2.000 vs 2.00 |
| L108 | testResultFormatting | 2.000 vs 2.00 |
| L111 | testResultFormatting | 摘要文本断言失败 |
| L115 | testResultFormatting | 摘要文本断言失败 |

先追溯格式、精度、品牌名、CSV 和摘要的已确认用户要求。明确是旧断言落后于正式需求，还是实现违反需求；不允许无依据修改测试预期或删除断言。验证原测试及新增边界条件。

## AUD-010 工程链路
Package.swift 正式产品名 CukControl；历史脚本/CI 仍查找 CuktechTray。make-app 产出 CukControl.app/Contents/MacOS/CukControl，package 产出 CukControl-版本-mac.zip，旧 CI 路径/上传 pattern 不一致。检查实际 SwiftPM 产物、脚本路径及参数入口；Universal 构建失败不可回退单架构后仍称成功，lipo 必须明确验证 arm64 和 x86_64。验证 .app、Info.plist、资源、签名、安装、启动及实际窗口。检查 --selftest/--wizard-demo/--panel-demo 是否为有效入口；不因 screenshot 步骤强制 true 而宣称 UI 通过。源码和测试修改与交接隔离。

## 历史验收矩阵（截至源码 5e90e12）
| 关卡 | 状态 | 证据/要求 |
|---|---|---|
| 测试目标编译 | CI 已执行 | 两端 XCTest 运行 |
| 全量 Core | FAIL | 同一批 7 断言 |
| BLE 广播解析 | PASS（仅 4 用例） | 上述 macOS 日志 |
| 延迟回调/重连模拟 | 未验证 | 新增测试 |
| Universal 正式构建 | 未执行 | CI 跳过 |
| App 组装与签名 | 未验证 | CI 跳过 |
| 安装和启动 | 未验证 | 真实执行证据 |
| 菜单栏、独立窗口、3D/平面、设置、四口报告、CSV | 未验证 | 真正 UI 操作与截图 |
| 实际 BLE 设备 | BLOCKED | 设备、权限及用户授权；先只读，实际控制前确认 |
| 定时、损坏配置、归档、更新失败恢复 | 未验证 | 模拟与安全测试 |
| 性能 | 未测 | 独立测量记录 |
| R-01~R-17 | 待逐项验收 | 需求—源码—测试—真实行为关联 |

任何新运行记录需写实际源码 SHA、环境、命令、退出码、测试数量、通过/失败/跳过、日志链接。若环境缺少 XCTest 或真机，写 BLOCKED 并列恢复条件；绝不填写虚构结果。

## 历史本地与 CI 结果（源码 SHA `628d98e`、`ab00ef8`）

以下为此前源码的测试、Universal 包与安装记录，不代表当前 `39b0130` 源码全部通过；最新本地 Universal 结果见本页顶部。本轮仅推送获准提交，不访问远端或触发 Actions。

| 项目 | 状态 | 依据 |
|---|---|---|
| Core/BLE XCTest | PASS | `swift test --package-path src/macos`；run `47603317199` macOS 107/107、Linux 103/103，全通过 |
| Universal Release | PASS | `bash scripts/macos/build-universal.sh src/macos`；67.26 秒，`lipo` 确认 x86_64 与 arm64 |
| App 组装、签名、自测 | PASS | `bash scripts/macos/make-app.sh src/macos/.build/apple/Products/Release/CukControl dist`、`dist/CukControl.app/Contents/MacOS/CukControl --selftest`；签名有效，包大小 7.4 MB |
| 截图与 ZIP | PASS | 实际启动进程；`screencapture -x shot.png` 返回 0，图像 158,928 bytes；`bash scripts/macos/package.sh dist` 生成 4,398,214-byte `CukControl-0.3.0-mac.zip` |
| GitHub Actions artifact | PASS | [CukControl-macos-universal.zip](https://github.com/sxyq/CukControl/actions/runs/47603317199/artifacts/15967838379)，artifact ID `15967838379`，大小 4,517,084 bytes |
| 本地 XCTest | BLOCKED | CommandLineTools 环境没有 XCTest；`xcodebuild -version` 要求 Xcode；远端同版本完整测试通过 |
| 本机 UI | PASS（已运行路径） | `/Applications/CukControl.app`；3D/经典平面、设备设置、四口报告、52 条 C1 采样明细与两种 CSV 导出 |
| R-07 四模式选择器 | PARTIAL | 新版 `ModeSelectionCards` 产品构建通过；现有安装版未替换，实时窗口布局未截图 |
| 真机 BLE 只读 | PARTIAL | 固件 `2.1.2_0079` 早期只读认证并读取四口；最终安装版蓝牙 `state=0, authorization=0` |
| 端口/模式/定时写入 | BLOCKED | 未发设备命令；任务要求实际状态变更前取得用户授权 |
| 更新下载与回退 | BLOCKED | Releases API 为空，无可用签名资产 |
| 性能量测 | REVIEW | AUD-060 曲线身份实现已构建；没有模块级 CPU、内存、I/O、延迟或帧数据，不宣称性能提升 |

本机 SwiftPM 21.79 秒；task-resources 25.729 秒、1 worker、exit 0；等待子进程 CPU 24.650 秒、平均 0.958 核、最大 RSS 865,239,040 B。任务树峰值/平均内存与执行中 swap 未知；启动时可用内存 2,232,582,144 B、swap 余量 639,694,274 B、系统压力 warning。

最终远端 run 由提交 `ab00ef826250dcb2dad09125d5d60fb1ce546302` 触发。run #21 的 Base64 测试输入问题由 `6b91958` 处理；run #22 的 SwiftPM 产物路径问题由 `ab00ef8` 处理。artifact 是 CI 下载产物，不是 GitHub Release；Release 上传步骤因本次不是版本标签而跳过。
