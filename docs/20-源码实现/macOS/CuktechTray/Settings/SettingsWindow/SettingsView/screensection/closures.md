# `SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue` 的简单闭包

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-vstack-alignment-leading-spacing-5-closure-hstack-spacing-5-closure-foreach-screentimeout-allcases-id-rawvalue-closure-enabled-enabled-s-screentimeout-nil-closure-sig1"></a>
### `enabled enabled s screentimeout nil`

**源码：** [SettingsWindow.swift:235–237](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L235-L237)
**触发：** 用户激活对应设置芯片/按钮时调用。<br>
**行为：** 点击息屏时长芯片时将 item.rawValue 传给 model.setScreenTimeout。
**捕获：** 读取 model 及当前 item、port 或 cap。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-value-s-idlescreenoff-enabled-enabled-s-idlescreenoff-nil-closure-sig1"></a>
### `value s idlescreenoff enabled enabled s idlescreenoff nil`

**源码：** [SettingsWindow.swift:243–245](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L243-L245)
**触发：** 用户激活对应设置芯片/按钮时调用。<br>
**行为：** 把空闲息屏 Bool 传给 model.setIdleScreenOff。
**捕获：** 读取 model 及当前 item、port 或 cap。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-value-s-screenlock-enabled-enabled-s-screenlock-nil-closure-sig1"></a>
### `value s screenlock enabled enabled s screenlock nil`

**源码：** [SettingsWindow.swift:247–249](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L247-L249)
**触发：** 用户激活对应设置芯片/按钮时调用。<br>
**行为：** 把方向锁 Bool 传给 model.setScreenLock。
**捕获：** 读取 model 及当前 item、port 或 cap。
