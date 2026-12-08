<a id="sym-panelview-panelmodel-init-capturesdirectory-initializer-sig1"></a>
# `PanelModel.init(capturesDirectory:)`

**签名：** `init(capturesDirectory: URL = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true))`<br>
**源码：** [PanelView.swift:53–55](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L53-L55)

**职责：** 设置采集目录；建立串行 utility 文件队列和图表缓存。
**结果：** PanelModel；不抛错。

**流程：** 保存 capturesDirectory。
**状态 / 副作用：** 初始化内存队列和 PowerChartProjectionCache。
**边界：** 允许调用方提供目录。
