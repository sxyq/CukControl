# `BleScanner`

源码：[BleScanner.swift:35–166](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L35-L166)

只负责「看看附近有哪些设备」，连上去不归它管（那是 CBMibleLink）。 配对向导用它把列表显示出来，让用户点选。

## 属性
- `serviceUUID`
- `queue`
- `lock`
- `central`
- `managerState`
- `devices`
- `continuation`
- `finished`
- `updateHandler`

## 实现入口
- [init()](init.md#sym-blescanner-blescanner-init-initializer-sig1)
- [scan(timeout:onUpdate:)](scan-timeout-onupdate.md#sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1)
- [stop()](stop.md#sym-blescanner-blescanner-stop-method-sig1)
- [waitUntilPoweredOn()](waituntilpoweredon.md#sym-blescanner-blescanner-waituntilpoweredon-method-sig1)
- [readState()](readstate.md#sym-blescanner-blescanner-readstate-method-sig1)
- [sortedDevices()](sorteddevices.md#sym-blescanner-blescanner-sorteddevices-method-sig1)
- [finish(error:)](finish-error.md#sym-blescanner-blescanner-finish-error-method-sig1)
- [scanError(for:)](scanerror-for.md#sym-blescanner-blescanner-scanerror-for-method-sig1)
- [centralManagerDidUpdateState(_:)](centralmanagerdidupdatestate.md#sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanagerdidupdatestate-method-sig1)
- [centralManager(_:didDiscover:advertisementData:rssi:)](centralmanager-diddiscover-advertisementdata-rssi.md#sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanager-diddiscover-advertisementdata-rssi-method-sig1)
