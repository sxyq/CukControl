#if os(macOS)
import QuartzCore
import SwiftUI

/// 对标 Apple Human Interface Guidelines（WWDC23 物理弹簧默认体系：`.smooth` / `.snappy` / `.bouncy`）
/// 的全局统一动效节奏与时长令牌，确保全应用展开、弹出、切换、导航与图表揭幕速度一致且从容优雅。
enum AppleMotion {
    static let disclosureOpenDuration: Double = 0.50
    static let disclosureCloseDuration: Double = 0.42
    static let panelCloseDuration: CFTimeInterval = 0.32
    static let navigationDuration: Double = 0.52
    static let chartCurveDuration: Double = 0.58
    static let chartBarDuration: Double = 0.52

    /// 指针悬停微反馈（轻量淡入，避免过快闪烁）
    static func hover(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.18)
    }

    /// 按钮与滑块按压回弹（Apple `.snappy`）
    static func press(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .snappy(duration: 0.34, extraBounce: 0.04)
    }

    /// 控件状态切换、分段滑块与选中指示器（Apple `.snappy` 0.44s）
    static func control(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .snappy(duration: 0.44, extraBounce: 0.04)
    }

    /// 浮窗、卡片、侧栏、弹层与局部视图显现（Apple 官方默认 `.smooth` 0.50s 无过冲弹簧）
    static func surface(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: 0.50, extraBounce: 0)
    }

    /// 折叠容器展开与收起
    static func disclosureOpen(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: disclosureOpenDuration, extraBounce: 0)
    }

    static func disclosureClose(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: disclosureCloseDuration, extraBounce: 0)
    }

    /// 页面推拉、向导步骤与主内容导航切换（Apple `.smooth` 0.52s）
    static func navigation(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: navigationDuration, extraBounce: 0)
    }

    /// 配对与蓝牙连接成功确认反馈（Apple `.bouncy` 0.54s 轻回弹）
    static func celebration(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .bouncy(duration: 0.54, extraBounce: 0.06)
    }

    /// 图表从左到右 / 由下向上绘制揭幕曲线
    static func chartReveal(duration: Double) -> Animation {
        .timingCurve(0.22, 1.0, 0.36, 1.0, duration: duration)
    }

    /// 浮窗关闭 Core Animation 退场曲线
    static var panelCloseTiming: CAMediaTimingFunction {
        CAMediaTimingFunction(controlPoints: 0.32, 0.0, 0.20, 1.0)
    }
}
#endif
