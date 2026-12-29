# `AnimatedWindowTransition.swift`

源码：`src/macos/Sources/CuktechTray/Shared/AnimatedWindowTransition.swift`

独立原生 `NSWindow`（如配对向导、更新提示弹窗）统一的弹出与关闭过渡辅助，通过 Core Animation 内容层中心缩放与 `NSAnimationContext` 透明度协同驱动，并在 `windowShouldClose` 拦截关闭后完成安全退场。
