# `DeviceProfile.bytes(_:count:)` 的简单闭包

<a id="sym-appsettings-deviceprofile-bytes-count-closure-chars-allsatisfy-closure-sig1"></a>
### `chars allsatisfy`

**源码：** [AppSettings.swift:27–27](../../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L27-L27)
**触发：** 长度校验通过后执行。<br>
**行为：** 确认 UTF-8 字节均为十六进制数字或字母。
**捕获：** 无外层局部值。

<a id="sym-appsettings-deviceprofile-bytes-count-closure-let-pairs-stride-from-0-to-chars-count-by-2-compactmap-closure-sig1"></a>
### `let pairs stride from 0 to chars count by 2 compactmap`

**源码：** [AppSettings.swift:29–31](../../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L29-L31)
**触发：** 完成长度/字符校验后，对每个偶数偏移调用。<br>
**行为：** 将每对十六进制字符转成一个 UInt8。
**捕获：** chars。
