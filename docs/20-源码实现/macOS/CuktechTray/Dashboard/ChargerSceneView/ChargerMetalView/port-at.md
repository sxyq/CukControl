<a id="sym-chargersceneview-chargermetalview-port-at-method-sig1"></a>
# `ChargerMetalView.port(at:)`

**签名：** `private func port(at point: CGPoint) -> Int?`<br>
**源码：** [ChargerSceneView.swift:448–467](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L448-L467)

**职责：** 在相机射线与旋转后的接口面相交处命中端口。
**结果：** 命中端口 1...4，否则 nil；无错误。
**边界：** 背面不可见、射线方向不对或点击落在口区外均返回 nil；USB-A 使用独立尺寸。

```mermaid
flowchart TD
    N0["由视场角/长宽比构造相机射线"]
    N1["变换到机身局部坐标"]
    N2["验证相机位于接口外侧且射线朝向接口"]
    N3["求交点并按各口尺寸匹配"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.mouseMoved(with:)](mousemoved-with.md#sym-chargersceneview-chargermetalview-mousemoved-with-method-sig1)
- 调用者：[ChargerMetalView.mouseUp(with:)](mouseup-with.md#sym-chargersceneview-chargermetalview-mouseup-with-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.mouseMoved(with:)"]
    N0 --> THIS
    N1["ChargerMetalView.mouseUp(with:)"]
    N1 --> THIS
    THIS["ChargerMetalView.port(at:)"]
```
