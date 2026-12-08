# `DeviceSettings`

源码：[DeviceSettings.swift:162–205](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L162-L205)

从设备读回来的一整份设置。  全部用 optional：这些属性不是每个固件都答得上来（尤其倒计时）， 读不到就留 nil，界面上显示「—」并禁用，**绝不**按 0 兜底 —— 把「读不到」当成「关着」，用户一点就不知道写进去了什么。

## 属性
- `screenTimeout`
- `idleScreenOff`
- `screenLock`
- `usbALowCurrent`
- `language`
- `protocolFlags`
- `countdowns`
- `negotiations`
- `at`
- `loadedCount`
- `screenTimeoutCase`
- `languageName`

## 实现入口
- [init()](init.md#sym-devicesettings-devicesettings-init-initializer-sig1)
- [loadedCount](loadedcount.md#sym-devicesettings-devicesettings-loadedcount-getter-sig1)
- [protocolOn(_:port:)](protocolon-port.md#sym-devicesettings-devicesettings-protocolon-port-method-sig1)
- [screenTimeoutCase](screentimeoutcase.md#sym-devicesettings-devicesettings-screentimeoutcase-getter-sig1)
- [languageName](languagename.md#sym-devicesettings-devicesettings-languagename-getter-sig1)
