# `ProtocolCap`

源码：[DeviceSettings.swift:41–81](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L41-L81)

PIID 21 的协议开关位（32 位位掩码）。  C1 = bit0 PD | bit1 PPS | bit2 UFCS | bit3 保留 C2 = bit8 PD | bit9 PPS | bit10 UFCS | bit11 保留 C3 = bit16 UFCS | bit17 SCP A  = bit24 UFCS | bit25 SCP  保留位（bit3 / bit11）固件固定为 1，读写时一律「读-改-写」，不自己造值。

## 属性
- `label`

## 实现入口
- [label](label.md#sym-devicesettings-protocolcap-label-getter-sig1)
- [available(onPort:)](available-onport.md#sym-devicesettings-protocolcap-available-onport-method-sig1)
- [bit(port:)](bit-port.md#sym-devicesettings-protocolcap-bit-port-method-sig1)
