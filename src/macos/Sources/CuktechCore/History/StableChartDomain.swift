import Foundation

public struct StableChartDomain: Equatable, Sendable {
    public let lower: Double
    public let upper: Double
    public let step: Double

    public init(values: [Double], minimumRange: Double) {
        var low = Double.infinity
        var high = -Double.infinity
        var positiveLow = Double.infinity
        var positiveHigh = -Double.infinity
        for value in values where value.isFinite && value >= 0 {
            low = min(low, value)
            high = max(high, value)
            if value > 0 {
                positiveLow = min(positiveLow, value)
                positiveHigh = max(positiveHigh, value)
            }
        }
        self.init(minimum: positiveHigh.isFinite ? positiveLow : low,
                  maximum: positiveHigh.isFinite ? positiveHigh : high,
                  minimumRange: minimumRange)
    }

    public init<T>(tracks: [[T]], ports: [Int], window: ClosedRange<Double>, minimumRange: Double,
                   reading: (T) -> (time: Double, value: Double)) {
        var low = Double.infinity
        var high = -Double.infinity
        var positiveLow = Double.infinity
        var positiveHigh = -Double.infinity
        for port in ports {
            for point in tracks[port] {
                let (time, value) = reading(point)
                guard window.contains(time), value.isFinite, value >= 0 else { continue }
                low = min(low, value)
                high = max(high, value)
                if value > 0 {
                    positiveLow = min(positiveLow, value)
                    positiveHigh = max(positiveHigh, value)
                }
            }
        }
        self.init(minimum: positiveHigh.isFinite ? positiveLow : low,
                  maximum: positiveHigh.isFinite ? positiveHigh : high,
                  minimumRange: minimumRange)
    }

    private init(minimum low: Double, maximum high: Double, minimumRange requestedRange: Double) {
        let minimumRange = max(requestedRange.isFinite ? requestedRange : 0.01, 0.000001)
        guard high.isFinite else {
            let step = Self.niceStep(minimumRange / 4)
            lower = 0
            upper = ceil(minimumRange / step) * step
            self.step = step
            return
        }

        let center = low + (high - low) / 2
        let span = max(high - low, abs(center) * 0.06, minimumRange)
        let half = span / 2
        let padding = span * 0.12
        var paddedLow = center - half - padding
        var paddedHigh = center + half + padding
        if paddedLow < 0 {
            paddedHigh -= paddedLow
            paddedLow = 0
        }
        let step = Self.niceStep(max((paddedHigh - paddedLow) / 4, minimumRange / 4))
        let lower = max(0, floor(paddedLow / step) * step)
        var upper = max(lower + step, ceil(paddedHigh / step) * step)
        if upper - lower < minimumRange {
            upper = lower + ceil(minimumRange / step) * step
        }
        self.lower = lower
        self.upper = upper
        self.step = step
    }

    private static func niceStep(_ raw: Double) -> Double {
        let magnitude = pow(10.0, floor(log10(raw)))
        return [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= raw }! * magnitude
    }
}
