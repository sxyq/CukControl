# 项目背景与长期目标

CukControl 是面向酷态科 10 号 Ultra 屏幕版 AD1204U 的独立第三方原生 macOS 控制台。米家扫码登录取得设备凭据，日常认证、读数和控制通过 BLE；使用 SwiftPM、SwiftUI、AppKit、Swift Charts、CoreBluetooth。正式发行 v0.3.0，macOS 26+，Universal（Apple Silicon / Intel），MIT，社区 ad-hoc 签名，未经过 Developer ID 公证。

## 正式工程边界

| 模块 | 职责 |
|---|---|
| `src/macos/Sources/CuktechCore/` | 登录、协议、密码学、设备数据和采集统计（18 个 Swift 文件） |
| `src/macos/Sources/CuktechBle/` | 扫描、连接、GATT、设备会话（3 个 Swift 文件） |
| `src/macos/Sources/CuktechTray/` | 应用、菜单栏、设备选择、设置、曲线、采集、3D/平面界面及更新（20 个 Swift 文件） |
| `src/macos/Tests/`、`scripts/macos/` | SwiftPM 测试、构建、组装、发行 |
| `docs/` | 正式需求、源码实现、数据表、协议、历史发行资料 |

当前公开 main 只保留 macOS 工程。旧 Windows NativeAOT/WinForms 属于历史或上游参考，不在正式产品范围；不得因旧交接提到它们而恢复源码。

## 产品需求（正式规格以 main 文档为准）

R-01 应用与菜单栏；R-02 扫码凭据；R-03 BLE 认证重连；R-04 多设备；R-05 四口实时读数；R-06 端口控制回读；R-07 模式回读；R-08 设备设置；R-09 本机定时和设备倒计时；R-10 实时与采集曲线；R-11 采集持久化、重启恢复、删除及 CSV 导出；R-12 安装；R-13 登录启动；R-14 更新；R-15 本机数据；R-16 三维及经典平面实体；R-17 图标。

正式需求“已实现”不等于实际验收通过。C3+A 共用计量与物理供电控制须按实测协议区分。保护已有功能和用户数据。

权威定义见 [04_SOURCES](04_SOURCES.md) 与 [产品需求索引](https://github.com/sxyq/CukControl/blob/1c018e05ae5971cacb8d46f28deb58be9340e1e5/docs/10-%E9%9C%80%E6%B1%82/%E4%BA%A7%E5%93%81%E9%9C%80%E6%B1%82%E7%B4%A2%E5%BC%95.md)。品牌工作只影响展示素材和 README，不改变产品规格。
