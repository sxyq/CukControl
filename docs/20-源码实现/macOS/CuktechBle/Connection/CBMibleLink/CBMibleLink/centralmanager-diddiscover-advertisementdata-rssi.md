<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1"></a>
# `CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)`

**签名：** `public func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber)`<br>
**源码：** [CBMibleLink.swift:607–630](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L607-L630)

**职责：** 遍历 serviceData payload 并解析；匹配 targetMAC 时保存 peripheral，命中后记 product/RSSI。
**状态 / 副作用：** 写入/清理字段：found。
**边界：** 源码分支：guard let sd = advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] else { return }；if let parsed = MiBeaconAdvertisement.parse(serviceData: data) { adv = parsed; break }；guard let a = adv else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 被调者：[MiBeaconAdvertisement.parse(serviceData:)](../MiBeaconAdvertisement/parse-servicedata.md#sym-cbmiblelink-mibeaconadvertisement-parse-servicedata-method-sig1)
