# `Negotiation`

源码：[DeviceSettings.swift:88–118](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L88-L118)

设备当前协商到的快充协议（PIID 17 = C1/C2，PIID 18 = C3/A）。  一个 u32 塞两路：`[高口协议][高口功率W][低口协议][低口功率W]`。 协议号是米家那套（0 空闲、7 PD、8/9 PPS、10 UFCS…），C3/A 偶尔直接给 MiOT 原始码（0x70 QC、0x80 PD），`ChargeProtocol.name` 一并映射。

## 属性
- `code`
- `watts`
- `isEmpty`
- `text`

## 实现入口
- [init(code:watts:)](init-code-watts.md#sym-devicesettings-negotiation-init-code-watts-initializer-sig1)
- [isEmpty](isempty.md#sym-devicesettings-negotiation-isempty-getter-sig1)
- [text](text.md#sym-devicesettings-negotiation-text-getter-sig1)
- [split(_:)](split.md#sym-devicesettings-negotiation-split-method-sig1)
