<a id="sym-chargersceneview-chargerscreen-image-for-transparent-closure-let-image-nsimage-size-nssize-width-480-height-720-flipped-false-draw-numeric-nested-function-sig1"></a>
# `ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false.draw(_:_:_:_:_:numeric:)`

**签名：** `func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor, numeric: Bool = true)`<br>
**源码：** [ChargerSceneView.swift:52–58](../../../../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L52-L58)

**职责：** 在当前 NSImage 绘图上下文写一段文本。
**结果：** Void；无错误。

**流程：** 选择 DIN 数字字体或系统字体，调用 NSString.draw。
**状态 / 副作用：** 绘制到 NSImage 当前上下文。
**边界：** DIN 字体缺失时退回系统粗体。

**需求：** [R-16](../../../../../../../../../../10-需求/产品需求索引.md)
