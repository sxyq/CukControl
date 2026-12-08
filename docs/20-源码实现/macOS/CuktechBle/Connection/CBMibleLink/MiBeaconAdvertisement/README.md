# `MiBeaconAdvertisement`

源码：[CBMibleLink.swift:9–37](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L9-L37)

MiBeacon (0xFE95) 广播里的身份信息。macOS 不给 BD_ADDR， 但小米的广播里自带 MAC，所以匹配设备靠它（这是 kairui1108/cuktech-ble-server darwin 分支的做法，也是 mac-plan.md §1 里写的那条）。

## 属性
- `mac`
- `productId`
- `frameCounter`
- `macString`

## 实现入口
- [macString](macstring.md#sym-cbmiblelink-mibeaconadvertisement-macstring-getter-sig1)
- [parse(serviceData:)](parse-servicedata.md#sym-cbmiblelink-mibeaconadvertisement-parse-servicedata-method-sig1)
