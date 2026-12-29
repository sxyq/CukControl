import Foundation

public enum ChartDownsampler {
    private struct Bucket {
        var minimum: PowerChartReading
        var maximum: PowerChartReading
    }

    public static func downsample(_ readings: [PowerChartReading], plotWidth: Double,
                                  window: ClosedRange<Double>, alreadyOrdered: Bool = false) -> [PowerChartReading] {
        var orderedReadings = readings
        if !alreadyOrdered && !isOrdered(orderedReadings) { orderedReadings.sort(by: ordered) }
        orderedReadings = compressFlatRuns(orderedReadings)
        guard plotWidth.isFinite, plotWidth > 0 else {
            return uniqueByTime(orderedReadings, alreadyOrdered: true)
        }
        let bucketCount = min(140, max(36, Int(floor(plotWidth / 5.5))))
        let budget = bucketCount * 2
        var output: [PowerChartReading] = []
        output.reserveCapacity(min(orderedReadings.count, budget + 8))
        let span = window.upperBound - window.lowerBound
        var bucketed = false
        var start = 0
        while start < orderedReadings.count {
            let segment = orderedReadings[start].segment
            var end = start + 1
            while end < orderedReadings.count && orderedReadings[end].segment == segment { end += 1 }
            let count = end - start
            if count <= budget || span <= 0 {
                output.append(contentsOf: orderedReadings[start..<end])
            } else {
                bucketed = true
                let firstPoint = orderedReadings[start]
                let lastPoint = orderedReadings[end - 1]
                let bucketWidth = span / Double(bucketCount)
                let baseBucket = Int(floor(window.lowerBound / bucketWidth))
                var buckets = Array<Bucket?>(repeating: nil, count: bucketCount + 2)
                for point in orderedReadings[start..<end] {
                    let rawKey = Int(floor(point.time / bucketWidth)) - baseBucket
                    let index = min(bucketCount + 1, max(0, rawKey))
                    if var bucket = buckets[index] {
                        if point.value < bucket.minimum.value { bucket.minimum = point }
                        if point.value > bucket.maximum.value { bucket.maximum = point }
                        buckets[index] = bucket
                    } else {
                        buckets[index] = Bucket(minimum: point, maximum: point)
                    }
                }
                output.append(firstPoint)
                for bucket in buckets.compactMap({ $0 }) {
                    if ordered(bucket.minimum, bucket.maximum) {
                        output.append(bucket.minimum)
                        if bucket.maximum.id != bucket.minimum.id { output.append(bucket.maximum) }
                    } else {
                        output.append(bucket.maximum)
                        if bucket.minimum.id != bucket.maximum.id { output.append(bucket.minimum) }
                    }
                }
                output.append(lastPoint)
            }
            start = end
        }
        if bucketed { output.sort(by: ordered) }
        return uniqueByTime(output, alreadyOrdered: true)
    }

    /// 同段内连续 3 点及以上相同读数（如长时间空载 `0.0 W` 或恒功率段）无损折叠为首尾两点。
    private static func compressFlatRuns(_ orderedPoints: [PowerChartReading]) -> [PowerChartReading] {
        guard orderedPoints.count >= 3 else { return orderedPoints }
        var result: [PowerChartReading] = []
        result.reserveCapacity(orderedPoints.count)
        var i = 0
        while i < orderedPoints.count {
            let head = orderedPoints[i]
            var j = i + 1
            while j < orderedPoints.count,
                  orderedPoints[j].segment == head.segment,
                  orderedPoints[j].port == head.port,
                  orderedPoints[j].value == head.value {
                j += 1
            }
            result.append(head)
            if j - i >= 2 {
                result.append(orderedPoints[j - 1])
            }
            i = j
        }
        return result
    }

    private static func uniqueByTime(_ points: [PowerChartReading], alreadyOrdered: Bool = false) -> [PowerChartReading] {
        let sorted = alreadyOrdered ? points : points.sorted(by: ordered)
        var result: [PowerChartReading] = []
        result.reserveCapacity(sorted.count)
        for point in sorted {
            if let previous = result.last,
               previous.time == point.time,
               previous.port == point.port,
               previous.segment == point.segment {
                if point.value > previous.value || (point.value == previous.value && point.id.sequence > previous.id.sequence) {
                    result[result.count - 1] = point
                }
            } else {
                result.append(point)
            }
        }
        return result
    }

    private static func isOrdered(_ points: [PowerChartReading]) -> Bool {
        guard points.count > 1 else { return true }
        for index in points.indices.dropFirst() where ordered(points[index], points[index - 1]) {
            return false
        }
        return true
    }

    private static func ordered(_ lhs: PowerChartReading, _ rhs: PowerChartReading) -> Bool {
        if lhs.time != rhs.time { return lhs.time < rhs.time }
        if lhs.port != rhs.port { return lhs.port < rhs.port }
        if lhs.segment != rhs.segment { return lhs.segment < rhs.segment }
        return lhs.id.sequence < rhs.id.sequence
    }
}
