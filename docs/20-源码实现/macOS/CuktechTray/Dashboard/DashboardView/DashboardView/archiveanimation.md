<a id="sym-dashboardview-dashboardview-archiveanimation-getter-sig1"></a>
# `DashboardView.archiveAnimation`

**签名：** `private var archiveAnimation: Animation? { get }`<br>
**源码：** [DashboardView.swift:30–32](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L30-L32)

**职责：** 读取减动偏好并提供归档列表动画。
**结果：** Animation?；reduceMotion 时 nil，否则 easeInOut 0.18 秒。

**流程：** 根据 accessibilityReduceMotion 分支。
**边界：** 尊重系统减动偏好。
