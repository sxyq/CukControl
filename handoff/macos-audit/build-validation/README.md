# MAC-004 / MAC-009~011 / MAC-013 构建、测试与验收

## 最新真实 CI 证据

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

## 验收矩阵（截至本次核查）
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
