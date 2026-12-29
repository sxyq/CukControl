# 开发与维护

版本 0.3.1。历次安装使用的提交、签名、编译耗时、启动 PID、BLE 与窗口实测见[工程运行记录](工程运行记录.md)。

## 本地构建和安装

仓库根目录运行 `bash scripts/macos/build_and_run.sh --verify --universal` 执行 Universal Release 构建、应用组装、签名校验、安装及启动；安装目标为 `/Applications/CukControl.app`。`scripts/macos/build-universal.sh src/macos` 单独生成双架构 SwiftPM 可执行文件；`scripts/macos/package.sh` 用于显式生成发行 ZIP／DMG，本轮不制作发行包。

脚本默认 SwiftPM 单作业和编译器单线程，签名身份从当前本机环境读取，实际版本、源码修订和签名结果以安装后 Info.plist 与 `codesign` 输出为准。

[工程结构、测试、资源与脚本参数](../20-源码实现/macOS/工程与测试.md) · [模块和源码导航](../20-源码实现/macOS/README.md)

应用配置与 BLE 会话位于用户 `~/Library/Application Support/CuktechTray/`；不得纳入 Git。

## 已知构建条件

当前本机 Command Line Tools 的 XCTest 导入曾缺失，历史 `swift test` 记录失败；该记录不替代 Release 构建。签名身份 `FrsetDev` 不提供 Apple Developer ID 公证。

## 维护交接

- [当前任务](../20-源码实现/macOS/当前任务.md) 按 ID 维护进度。窗口外观、模型交互、重开后的历史连续性和同负载长时数据仍待实测。
- 安装记录使用应用内 `CukControlSourceRevision`，保留工作树标记、签名结果和进程身份。按进程关联[性能样本及采样条件](../30-性能/README.md)。
- 源码定稿后再用 [function_index.py](../../tools/indexing/function_index.py) 更新[源码数据表](../00-总览/数据表/README.md)，并执行 `codegraph sync .` 同步 `.codegraph/` 符号调用图。`--check-links` 只核对 Markdown 目标路径；`--check` 同时核对符号、函数锚点和审阅状态。
