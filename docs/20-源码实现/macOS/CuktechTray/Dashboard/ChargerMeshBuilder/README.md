# ChargerMeshBuilder

当前本地版本 0.3.1，插脚网格提交 `53184f5`，槽内壁提交 `91e46cc`，更新于 2026-12-20。

源码位于 `src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift`。RealityKit 网格仅在实体创建时生成，静态弱引用缓存由使用网格的实体维持生命周期。

| 函数及起始行 | 实现职责 |
| --- | --- |
| `body`，32 | 复用连续外壳网格 |
| `portOpening`，39 | 按端口复用开孔内壁网格 |
| `prongRecess`，47 | 复用两条插脚槽网格 |
| `prongMetal`，55 | 创建带收窄埋入段、圆弧尖端与厚度倒角的金属片，中心原点、尖端朝 −Z |
| `prongInsulator`，77 | 创建独立护套网格，与金属片内部搭接 |
| `makeProng`，93 | 沿二维圆角轮廓生成侧壁、四分之一圆倒角及宽面，使用连续切线法线 |
| `makeBody`，166 | 按截面与纵向环生成外壳，跳过端口和插脚槽开口，保留连续曲面及端面纹理坐标 |
| `makeProngRecess`，221 | 由几何参数生成实际槽底和四壁，247–254 行的四壁绕序及法线朝向槽内 |
| `makePortOpening`，265 | 生成接口圆角内壁 |
| `crossSection`，298 | 生成带圆角与槽口边界的截面点 |
| `longitudinalRings`，367 | 生成曲面、接缝和槽口的纵向环 |
| `isProngRecessOpening`，453 | 识别外壳三角面对应的真实收纳槽开口 |
| `surfaceMaterial`，475 | 选择已有金属、底壳、接缝和肋纹材质索引 |

金属、护套、外壳、槽和接口均使用弱引用网格缓存，插脚运动只改变 pivot transform。网格由当前模型实体持有，窗口销毁后随实体释放。构建和运行结果见[工程与运行记录](../../../../../40-开发维护/工程运行记录.md)。
