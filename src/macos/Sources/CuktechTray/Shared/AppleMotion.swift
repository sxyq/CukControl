#if os(macOS)
import QuartzCore
import SwiftUI

/// 对标主页「单口 / 展开预览」页面级从容节奏（~0.60s 平滑无过冲弹簧）的全局动效令牌，
/// 确保弹窗、分段滑块、菜单栏浮窗展开与曲线揭幕全部流畅从容。
enum AppleMotion {
    static let disclosureOpenDuration: Double = 0.60
    static let disclosureCloseDuration: Double = 0.50
    static let panelCloseDuration: CFTimeInterval = 0.44
    static let navigationDuration: Double = 0.60
    static let chartCurveDuration: Double = 0.78
    static let chartBarDuration: Double = 0.68

    /// 指针悬停微反馈
    static func hover(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.22)
    }

    /// 按钮与滑块按压回弹
    static func press(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: 0.36, extraBounce: 0)
    }

    /// 控件状态切换、分段滑块与选中指示器（与首页过渡同频 0.58s）
    static func control(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: 0.58, extraBounce: 0)
    }

    /// 浮窗、卡片、侧栏、弹层与局部视图显现（与首页过渡同频 0.60s）
    static func surface(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: 0.60, extraBounce: 0)
    }

    /// 折叠容器展开与收起
    static func disclosureOpen(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: disclosureOpenDuration, extraBounce: 0)
    }

    static func disclosureClose(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: disclosureCloseDuration, extraBounce: 0)
    }

    /// 页面推拉、向导步骤与主内容导航切换（0.60s）
    static func navigation(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .smooth(duration: navigationDuration, extraBounce: 0)
    }

    /// 配对与蓝牙连接成功确认反馈（轻回弹）
    static func celebration(_ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .bouncy(duration: 0.62, extraBounce: 0.05)
    }

    /// 图表从左到右 / 由下向上均匀流淌揭幕曲线
    static func chartReveal(duration: Double) -> Animation {
        .timingCurve(0.32, 0.0, 0.20, 1.0, duration: duration)
    }

    /// 浮窗关闭 Core Animation 退场曲线
    static var panelCloseTiming: CAMediaTimingFunction {
        CAMediaTimingFunction(controlPoints: 0.40, 0.0, 0.20, 1.0)
    }
}
#endif
