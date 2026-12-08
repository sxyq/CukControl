<a id="sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1"></a>
# `BleScanner: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)`

**签名：** `public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)`<br>
**源码：** [BleScanner.swift:179–197](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L179-L197)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**状态 / 副作用：** 按MAC写devices；复制handler/列表快照并在解锁后回调。
**边界：** 只读FE95 serviceData；不按产品号筛设备；缺name时保存空串。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 被调者：[MiBeaconAdvertisement.parse(serviceData:)](../../../Connection/CBMibleLink/MiBeaconAdvertisement/parse-servicedata.md#sym-cbmiblelink-mibeaconadvertisement-parse-servicedata-method-sig1)
