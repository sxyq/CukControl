# `WizardWindow.swift`

源码：`src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift`

本页覆盖 69 个当前索引实现体。
## 文件职责与配对流程
WizardModel 管理 welcome/login/pick/done 四步、XiaomiClient 登录任务和 BleScanner 附近扫描。米家设备选择须有 24 位 token 与有效 MAC；手动入口同样通过 DeviceProfile 校验。WizardController 复用单个窗口；关闭或切换目标时取消任务并清理临时凭据。

## 类型
- [WizardView](WizardView/README.md)
- [WizardController](WizardController/README.md)
- [WizardModel](WizardModel/README.md)
