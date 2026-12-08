# CUKTECH 10 Ultra BLE 与 MIoT 协议

本文整理 CukControl macOS 版使用的设备身份、蓝牙认证、消息格式和读数语义。设备控制属性的实测值见[控制指令记录](control-protocol.md)。

## 设备身份

| 项目 | 值 |
| --- | --- |
| 型号 | 酷态科 10 号 Ultra 屏幕版 AD1204U |
| MIoT product ID | <code>0x660E</code> |
| BLE service | <code>0xFE95</code> |
| 固件版本 | 从特征 <code>0x0004</code> 读取 |
| 认证凭据 | 12 字节设备 token |

## 连接与认证

应用通过 CoreBluetooth 扫描、连接充电器的 GATT 特征。米家扫码登录从账户中取得设备地址和 token；账号密码由米家 App 处理。

认证使用 HKDF-SHA256 派生会话密钥，输入为 token，盐由双方随机数组成，信息字段为 <code>mible-login-info</code>。连接数据使用 AES-CCM 加密，认证标签长度为 4 字节。

MIoT 命令、读数和控制均在认证后的 BLE 通道传输。首次扫码和应用更新需要网络；设备运行期间的数据连接走本机蓝牙。

## 消息格式

MIoT 属性消息使用 TLV 编码。常见操作码为：

| 操作码 | 用途 |
| --- | --- |
| <code>0x00</code> | SET 属性 |
| <code>0x02</code> | GET 属性 |
| <code>0x03</code> | GET 响应 |
| <code>0x04</code> | 设备推送 |

AES-CCM nonce 由会话 IV、保留字节和小端序消息计数器组成。计数器用于区分同一会话中的消息。

## 读数语义

- C1、C2 的功率状态可由设备主动推送；C3、A 的读数由属性读取补充。
- 电压和电流以 0.1 V、0.1 A 为单位编码；功率由电压与电流计算。
- C3 与 A 共用计量电路。固件报告合并状态时，应用显示 C3+A，避免重复累计。
- 断开、空载与合并端口是不同状态；缺测点不作为零功率写入曲线。

## 实现位置

- <code>src/macos/Sources/CuktechCore/Protocol/Crypto/</code>：AES、CCM、会话认证与小米云加密。
- <code>src/macos/Sources/CuktechCore/Protocol/MIoT/</code>：属性模型、帧编解码和读数解析。
- <code>src/macos/Sources/CuktechBle/</code>：CoreBluetooth 扫描、GATT 与连接生命周期。

## 参考资料

- [cuktech-ble-ha](https://github.com/kairui1108/cuktech-ble-ha)：同型号设备的协议研究。
- [cuktech-ble-esp32](https://github.com/kairui1108/cuktech-ble-esp32)：独立的 BLE 与认证实现。
- [小米 MIoT BLE 相关实现](https://github.com/rytilahti/python-miio)：消息与加密格式参考。
