# `BleFoundDevice`

源码：[BleScanner.swift:8–31](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L8-L31)

扫描时看到的一台设备。macOS 拿不到 BD_ADDR，这里的 mac 是从 MiBeacon 广播的 FE95 服务数据里解出来的（与 CBMibleLink 同一套解析）。

## 属性
- `mac`
- `name`
- `rssi`
- `productId`
- `macString`
- `id`
- `productIdHex`
- `isCuktechCharger`

## 实现入口
- [macString](macstring.md#sym-blescanner-blefounddevice-macstring-getter-sig1)
- [id](id.md#sym-blescanner-blefounddevice-id-getter-sig1)
- [productIdHex](productidhex.md#sym-blescanner-blefounddevice-productidhex-getter-sig1)
- [isCuktechCharger](iscuktechcharger.md#sym-blescanner-blefounddevice-iscuktechcharger-getter-sig1)
- [init(mac:name:rssi:productId:)](init-mac-name-rssi-productid.md#sym-blescanner-blefounddevice-init-mac-name-rssi-productid-initializer-sig1)
