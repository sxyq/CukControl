# ChargerMeshBuilder

当前版本 0.3.1，对应源码标签 `macos-v0.3.1`，更新于 2026-12-19。

源码位于 `src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift`。RealityKit 网格仅在实体创建时生成，静态弱引用缓存由使用网格的实体维持生命周期。

| 函数及起始行 | 实现职责 |
| --- | --- |
| `body`，30 | 复用连续外壳网格 |
| `portOpening`，37 | 按端口复用开孔内壁网格 |
| `prongRecess`，45 | 复用两条插脚槽网格 |
| `makeBody`，56 | 按截面与纵向环生成外壳，跳过端口和插脚槽开口，保留连续曲面及端面纹理坐标 |
| `makeProngRecess`，111 | 由几何参数生成实际槽底和四壁 |
| `makePortOpening`，155 | 生成接口圆角内壁 |
| `crossSection`，188 | 生成带圆角与槽口边界的截面点 |
| `longitudinalRings`，257 | 生成曲面、接缝和槽口的纵向环 |
| `isProngRecessOpening`，343 | 识别外壳三角面对应的真实收纳槽开口 |
| `surfaceMaterial`，365 | 选择已有金属、底壳、接缝和肋纹材质索引 |

插脚运动只改变场景内 pivot transform。外壳、槽和接口缓存不持有实体，也不维持独立渲染循环。Release 编译及插脚开合已观察，具体驱动图形分配归属仍未知，见[工程与运行记录](../../../工程与测试.md)。
