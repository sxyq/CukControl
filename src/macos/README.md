# CukControl · 原生 Mac 充电控制台

本地 Swift 重写版 **0.3.0**，面向 **macOS 26 及以上**。使用 SwiftUI、AppKit、Swift Charts、CoreBluetooth 和系统 CryptoKit，支持原生 Liquid Glass 与系统浅色、深色外观。

适用设备：酷态科 10 号 Ultra 屏幕版 AD1204U，蓝牙产品号 `0x660E`。首次通过米家扫码取得设备凭据，日常通过加密低功耗蓝牙读取和控制充电器。

## 下载 v0.3.0

[DMG 完整安装包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg) · [ZIP 应用包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip)。两个包均包含 Universal 应用，支持 Apple Silicon 与 Intel；采用社区 ad-hoc 签名，未使用 Apple Developer ID 公证。

## 启动与编译

应用安装路径为 `/Applications/CukControl.app`。在仓库根目录运行：

```sh
./scripts/macos/build_and_run.sh
```

脚本复用 `src/macos/.build` 的磁盘增量缓存，以单作业、单编译线程、低优先级构建当前 Mac 架构的 release 应用。再次运行会替换现有应用。

`--build` 只编译并安装；`--verify` 安装、启动并输出进程号；`--logs` 启动并查看日志；`--debug` 在 LLDB 中启动。版本查询：

```sh
/Applications/CukControl.app/Contents/MacOS/CukControl --version
```

右键菜单可将应用安装到「应用程序」、设置登录时启动，并开启启动后自动检查更新。发现新版本后，点「下载并安装更新」即可替换应用；配对配置、会话与采集记录仍保存在原位置。

## 首次连接

1. 给充电器通电，在米家 App 中绑定设备。
2. 打开 CukControl 的「发现与配对」，允许系统蓝牙权限；附近设备显示真实广播地址和信号强度。
3. 点击「使用米家扫码配对」，使用绑定充电器的米家账号扫码，在手机上确认登录，再选择设备。二维码显示剩余秒数，过期后隐藏，可重新生成。
4. 退出手机上的充电器控制页，等待蓝牙连接释放；认证成功后显示实时功率。

已有原项目凭据时，可在「手动输入凭据」填写蓝牙地址和 24 位十六进制 TokenHex。凭据有效性以设备认证结果为准。应用重新编译和签名后，macOS 可能再次询问蓝牙权限。

## 界面与功能

- **实时监测**：总功率、四路电压、电流、功率及行内供电开关；展开端口可查看状态并开始采集。右上角切换 AI、数码生态、单口、均衡四种模式。
- **多设备**：每台充电器独立配对、蓝牙连接、读数、曲线和采集；可从菜单栏切换、改名、停用或移除。
- **本机定时关闭**：按 Mac 本地钟点一次性或每日关闭单口／全部端口；错过两小时内补执行，设备离线时最多等待五分钟，写入失败不重试。与充电器自己执行的分钟倒计时分开。
- **功率曲线**：最近 1、5、15、30 分钟，可筛选端口、悬停查看真实采样，并查看区间峰值、均值、最低值和采样数量；用平滑单调曲线连接连续采样，缺测时断开。
- **采集记录**：按端口筛选本地记录，重启后可继续查看。详情包含电量与电气统计、功率／电压／电流曲线、独立滚动的逐秒读数表和 CSV 导出。
- **设备设置**：息屏、方向锁、USB-A 小电流、快充协议、定时断电和屏幕语言。
- **菜单栏面板**：左键显示紧凑读数，右键访问设置、配对、日志和更新；支持固定面板、菜单栏固定宽度。
- **快捷键**：⌘1 打开监测窗口，⌘R 重新连接，⌘, 打开设置。

C1、C2、C3、A 使用青、蓝、橙、紫四种颜色。C3 与 A 共用功率计时显示为 C3+A，总功率只计一次；A 行提示共用读数。未连接时显示破折号。

电量采集每秒读取一次，使用分段积分；蓝牙断开、连续 30 秒无输出或无读数时结束。结束后自动保存本地记录，CSV 由用户选择保存位置。

## 本机数据

配置与原 macOS 实现兼容，位于 `~/Library/Application Support/CuktechTray/`：

- `config.json`：设备地址、设备密钥、选中设备、本机定时规则和显示偏好。
- `session.json`：米家登录会话。
- `tray.log`：运行与连接日志。
- `Captures/`：已结束的采集记录，保存为 JSON，包含统计和逐秒读数。

账号密码和手机确认在米家中完成。实时曲线保存在内存，默认保留 30 分钟；采集记录保存在本机。首次扫码访问小米云；更新操作访问 GitHub；设备读数通过蓝牙在本地传输。配置、会话和采集记录不可提交到 Git。

## 源码

源码按目标与功能目录组织：`Sources/CuktechCore/` 负责账号、设备模型、协议与采集算法；`Sources/CuktechBle/` 负责 CoreBluetooth 扫描、连接和设备会话；`Sources/CuktechTray/` 按应用、设备、配对、设置、监测和采集界面划分。完整的[系统架构](../../docs/00-总览/工程架构.md)、[需求](../../docs/10-需求/产品需求索引.md)与[需求—源码映射](../../docs/20-源码实现/需求与源码映射.md)见[文档索引](../../docs/README.md)。

本地界面参考 [iStat Menus](https://bjango.com/mac/istatmenus/) 与 [Stats](https://github.com/exelban/stats) 的信息密度和菜单栏交互。上游协议、原 macOS 实现及贡献者信息见 [原仓库](https://github.com/Blank2007/cuktech-ultra-tray) 和 [NOTICE](../../NOTICE)。

## 许可证

沿用 [MIT](../../LICENSE)。本项目是第三方工具。
