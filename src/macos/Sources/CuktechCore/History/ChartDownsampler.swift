import Foundation

public enum ChartDownsampler {
    private struct Bucket {
        var first: PowerChartReading
        var last: PowerChartReading
        var minimum: PowerChartReading
        var maximum: PowerChartReading
    }

    public static func downsample(_ readings: [PowerChartReading], plotWidth: Double,
                                  window: ClosedRange<Double>, alreadyOrdered: Bool = false) -> [PowerChartReading] {
        var orderedReadings = readings
        if !alreadyOrdered && !isOrdered(orderedReadings) { orderedReadings.sort(by: ordered) }
        guard plotWidth.isFinite, plotWidth > 0 else {
            return uniqueByTime(orderedReadings, alreadyOrdered: true)
        }
        let bucketCount = max(1, Int(floor(plotWidth / 2)))
        let budget = bucketCount * 4
        var output: [PowerChartReading] = []
        output.reserveCapacity(min(orderedReadings.count, budget))
        let span = window.upperBound - window.lowerBound
        var bucketed = false
        var start = 0
        while start < orderedReadings.count {
            let segment = orderedReadings[start].segment
            var end = start + 1
            while end < orderedReadings.count && orderedReadings[end].segment == segment { end += 1 }
            let count = end - start
            if count < budget || span <= 0 {
                output.append(contentsOf: orderedReadings[start..<end])
            } else {
                bucketed = true
                var buckets = Array<Bucket?>(repeating: nil, count: bucketCount)
                for point in orderedReadings[start..<end] {
                    let position = (point.time - window.lowerBound) / span
                    let index = min(bucketCount - 1, max(0, Int(position * Double(bucketCount))))
                    if var bucket = buckets[index] {
                        bucket.last = point
                        if point.value < bucket.minimum.value { bucket.minimum = point }
                        if point.value > bucket.maximum.value { bucket.maximum = point }
                        buckets[index] = bucket
                    } else {
                        buckets[index] = Bucket(first: point, last: point, minimum: point, maximum: point)
                    }
                }
                for bucket in buckets.compactMap({ $0 }) {
                    output.append(bucket.first)
                    output.append(bucket.minimum)
                    output.append(bucket.maximum)
                    output.append(bucket.last)
                }
            }
            start = end
        }
        if bucketed { output.sort(by: ordered) }
        return uniqueByTime(output, alreadyOrdered: true)
    }

    private static func uniqueByTime(_ points: [PowerChartReading], alreadyOrdered: Bool = false) -> [PowerChartReading] {
        let sorted = alreadyOrdered ? points : points.sorted(by: ordered)
        var result: [PowerChartReading] = []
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
