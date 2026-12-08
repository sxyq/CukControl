<a id="sym-cbmiblelink-mibeaconadvertisement-parse-servicedata-method-sig1"></a>
# `MiBeaconAdvertisement.parse(serviceData:)`

**签名：** `public static func parse(serviceData: Data) -> MiBeaconAdvertisement?`<br>
**源码：** [CBMibleLink.swift:21–36](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L21-L36)

**职责：** 解析FE95服务数据；兼容可选95 FE前缀，要求至少11字节及帧控制bit4，按小端取productId/counter并反转MAC。
**结果：** MiBeaconAdvertisement?；长度或MAC标志不符返回nil；不抛错。
**状态 / 副作用：** 无共享状态读写。
**边界：** 源码分支：if b.count >= 2 && b[0] == 0x95 && b[1] == 0xFE {；guard b.count >= 11 else { return nil }；guard (frameCtrl >> 4) & 1 == 1 else { return nil }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)](../CBMibleLink/centralmanager-diddiscover-advertisementdata-rssi.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1)
- 调用者：[BleScanner: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)](../../../Scanning/BleScanner/BleScanner/centralmanager-diddiscover-advertisementdata-rssi.md#sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDiscove..."]
    N0 --> THIS
    N1["BleScanner: CBCentralManagerDelegate.centralManager(_:didDiscover..."]
    N1 --> THIS
    THIS["MiBeaconAdvertisement.parse(serviceData:)"]
```
