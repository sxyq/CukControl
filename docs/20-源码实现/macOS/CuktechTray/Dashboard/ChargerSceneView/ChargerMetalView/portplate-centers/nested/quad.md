<a id="sym-chargersceneview-chargermetalview-portplate-centers-quad-nested-function-sig1"></a>
# `ChargerMetalView.portPlate(centers:).quad(_:_:_:_:)`

**签名：** `func quad(_ x0: Float, _ x1: Float, _ z0: Float, _ z1: Float)`<br>
**源码：** [ChargerSceneView.swift:717–721](../../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L717-L721)

**职责：** 向 portPlate 的顶点和索引数组追加一个矩形。

**流程：** 用当前位置作为 UInt32 起点；追加四个顶点和两个三角形。
**状态 / 副作用：** 修改捕获的 positions、indices。
**边界：** 坐标顺序由调用点提供。
