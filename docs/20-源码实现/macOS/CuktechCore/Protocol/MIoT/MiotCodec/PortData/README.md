# `PortData`

源码：[MiotCodec.swift:194–220](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L194-L220)

端口数据（SIID=2, PIID 1..4 = C1/C2/C3/A），四字节布局： [0]=状态 0x00 空闲 / 0x01 单口 / 0x11 C3+A 合并, [1]=code（PDO 档位/硬件状态码）, [2]=电流 ×0.1A, [3]=电压 ×0.1V

## 属性
- `state`
- `code`
- `current`
- `voltage`
- `power`
- `isIdle`

## 实现入口
- [init(state:code:current:voltage:)](init-state-code-current-voltage.md#sym-miotcodec-portdata-init-state-code-current-voltage-initializer-sig1)
- [power](power.md#sym-miotcodec-portdata-power-getter-sig1)
- [isIdle](isidle.md#sym-miotcodec-portdata-isidle-getter-sig1)
- [parse(_:)](parse.md#sym-miotcodec-portdata-parse-method-sig1)
- [portName(_:)](portname.md#sym-miotcodec-portdata-portname-method-sig1)
