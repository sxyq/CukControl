import Foundation

public enum ChartDownsampler {
    private struct Series: Hashable {
        let port: Int
        let segment: Int
    }

    private struct Bucket {
        var first: PowerChartReading
        var last: PowerChartReading
        var minimum: PowerChartReading
        var maximum: PowerChartReading
    }

    public static func downsample(_ readings: [PowerChartReading], plotWidth: Double,
                                  window: ClosedRange<Double>) -> [PowerChartReading] {
        guard plotWidth.isFinite, plotWidth > 0 else { return uniqueByTime(readings) }
        let bucketCount = max(1, Int(floor(plotWidth / 2)))
        let budget = bucketCount * 4
        var series: [Series: [PowerChartReading]] = [:]
        for reading in readings {
            series[Series(port: reading.port, segment: reading.segment), default: []].append(reading)
        }

        var output: [PowerChartReading] = []
        let span = window.upperBound - window.lowerBound
        for key in series.keys.sorted(by: {
            $0.port == $1.port ? $0.segment < $1.segment : $0.port < $1.port
        }) {
            let points = series[key]!.sorted(by: ordered)
            if points.count < budget || span <= 0 {
                output.append(contentsOf: uniqueByTime(points))
                continue
            }

            var buckets: [Int: Bucket] = [:]
            for point in points {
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
            output.append(contentsOf: uniqueByTime(buckets.keys.sorted().flatMap { index in
                let bucket = buckets[index]!
                return [bucket.first, bucket.minimum, bucket.maximum, bucket.last]
            }))
        }
        return output.sorted(by: ordered)
    }

    private static func uniqueByTime(_ points: [PowerChartReading]) -> [PowerChartReading] {
        let sorted = points.sorted(by: ordered)
        var result: [PowerChartReading] = []
        for point in sorted {
            if let previous = result.last, previous.time == point.time {
                if point.value > previous.value || (point.value == previous.value && point.id.sequence > previous.id.sequence) {
                    result[result.count - 1] = point
                }
            } else {
                result.append(point)
            }
        }
        return result
    }

    private static func ordered(_ lhs: PowerChartReading, _ rhs: PowerChartReading) -> Bool {
        if lhs.time != rhs.time { return lhs.time < rhs.time }
        if lhs.port != rhs.port { return lhs.port < rhs.port }
        if lhs.segment != rhs.segment { return lhs.segment < rhs.segment }
        return lhs.id.sequence < rhs.id.sequence
    }
}
