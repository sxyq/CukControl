#if os(macOS)
import QuartzCore
import SwiftUI

/// 全局统一动效节奏令牌（已比此前提速约 1/3，兼顾跟手轻快与柔和缓冲）。
enum AppleMotion {
    static let disclosureOpenDuration: Double = 0.40
    static let disclosureCloseDuration: Double = 0.34
    static let panelCloseDuration: CFTimeInterval = 0.28
    static let navigationDuration: Double = 0.42
    static let chartCurveDuration: Double = 0.52
    static let chartBarDuration: Double = 0.46

    /// 指针悬停微反馈
    static let hover: Animation = .easeOut(duration: 0.15)

    /// 按钮与滑块按压回弹
    static let press: Animation = .smooth(duration: 0.24, extraBounce: 0)

    /// 控件状态切换、分段滑块与选中指示器（0.38s）
    static let control: Animation = .smooth(duration: 0.38, extraBounce: 0)

    /// 浮窗、卡片、侧栏、弹层与局部视图显现（0.40s）
    static let surface: Animation = .smooth(duration: 0.40, extraBounce: 0)

    /// 折叠容器展开与收起
    static let disclosureOpen: Animation = .smooth(duration: disclosureOpenDuration, extraBounce: 0)
    static let disclosureClose: Animation = .smooth(duration: disclosureCloseDuration, extraBounce: 0)

    /// 页面推拉、向导步骤与主内容导航切换（0.42s）
    static let navigation: Animation = .smooth(duration: navigationDuration, extraBounce: 0)

    /// 配对与蓝牙连接成功确认反馈（轻回弹）
    static let celebration: Animation = .bouncy(duration: 0.44, extraBounce: 0.05)

    /// 图表从左到右 / 由下向上均匀流淌揭幕曲线
    static func chartReveal(duration: Double) -> Animation {
        .timingCurve(0.28, 0.0, 0.20, 1.0, duration: duration)
    }

    /// 浮窗关闭 Core Animation 退场曲线
    static var panelCloseTiming: CAMediaTimingFunction {
        CAMediaTimingFunction(controlPoints: 0.36, 0.0, 0.20, 1.0)
    }
}
#endif
