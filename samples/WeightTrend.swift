// Excerpt: turning noisy daily weigh-ins into a trend.
    // MARK: - Trend

    /// Centered moving average over `window` days.
    ///
    /// Daily weight swings by a kilo on water and food in the gut alone. The
    /// raw line is noise; this is the line worth looking at.
    static func movingAverage(of points: [TrendPoint], window: Int = 7) -> [TrendPoint] {
        guard points.count > 1 else { return points }
        let sorted = points.sorted { $0.day < $1.day }
        let half = window / 2

        return sorted.indices.map { index in
            let lower = max(0, index - half)
            let upper = min(sorted.count - 1, index + half)
            let slice = sorted[lower...upper]
            let average = slice.reduce(0.0) { $0 + $1.value } / Double(slice.count)
            return TrendPoint(day: sorted[index].day, value: average)
        }
    }

    /// Least-squares slope in units per day, over the given points.
    /// Returns nil when there is not enough spread to fit a line.
    static func dailySlope(of points: [TrendPoint]) -> Double? {
        guard points.count >= 2 else { return nil }
        let sorted = points.sorted { $0.day < $1.day }
        guard let first = sorted.first else { return nil }

        let xs = sorted.map { $0.day.timeIntervalSince(first.day) / 86400 }
        let ys = sorted.map { $0.value }
        let n = Double(xs.count)

        let meanX = xs.reduce(0, +) / n
        let meanY = ys.reduce(0, +) / n

        var numerator = 0.0
        var denominator = 0.0
        for (x, y) in zip(xs, ys) {
            numerator += (x - meanX) * (y - meanY)
            denominator += (x - meanX) * (x - meanX)
        }
        guard denominator > 0 else { return nil }
        return numerator / denominator
    }
