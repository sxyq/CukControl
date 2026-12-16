# `WizardWindow.swift`

源码：`src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift`

本页覆盖 69 个当前索引实现体。
## 文件职责与配对流程
WizardModel 管理 welcome/login/pick/done 四步、XiaomiClient 登录任务和 BleScanner 附近扫描。米家设备选择须有 24 位 token 与有效 MAC；手动入口同样通过 DeviceProfile 校验。关闭窗口会取消登录及扫描任务、清除临时凭据与设备列表，并解除 HostingView；已保存的设备配置不受影响。

## 类型
- [WizardView](WizardView/README.md)
- [WizardController](WizardController/README.md)
- [WizardModel](WizardModel/README.md)
