import Foundation
import MediaCore

extension MovieTime {
    /// A time of the engine's. One that isn't a number is indefinite.
    init(_ time: MediaTime) {
        self = time.isNumeric ? MovieTime(value: time.value, scale: Int64(time.timescale)) : .indefinite
    }

    /// The time as the engine counts it, whose scales are 32 bits wide.
    var mediaTime: MediaTime {
        guard isNumeric else { return .indefinite }
        guard let scale = Int32(exactly: scale) else { return scaled(to: Int64(Int32.max)).mediaTime }
        return MediaTime(value: value, timescale: scale)
    }

    /// The nearest time in a range.
    func clamped(from first: MovieTime, to last: MovieTime) -> MovieTime {
        isNumeric ? max(first, min(self, last)) : last
    }
}

extension MovieTimeRange {
    var mediaRange: MediaTimeRange { MediaTimeRange(start: start.mediaTime, duration: duration.mediaTime) }

    public var isEmpty: Bool { !duration.isNumeric || duration.value <= 0 }

    /// The part inside a movie that lasts `duration`, in units of `scale`.
    func clamped(to duration: MovieTime, scale: Int64) -> MovieTimeRange {
        let first = start.clamped(from: .zero, to: duration).scaled(to: scale)
        let last = end.clamped(from: first, to: duration).scaled(to: scale)
        return MovieTimeRange(start: first, duration: last - first)
    }
}

extension Date {
    /// Seconds from 1 January 1904, when QuickTime files start counting, to 2001.
    private static let quickTimeEpoch = 3_061_152_000.0

    /// A time as a QuickTime file stores it. Zero says none was set.
    init?(quickTimeSeconds seconds: UInt64) {
        guard seconds > 0 else { return nil }
        self.init(timeIntervalSinceReferenceDate: Double(seconds) - Self.quickTimeEpoch)
    }

    var quickTimeSeconds: UInt64 {
        UInt64(min(max((timeIntervalSinceReferenceDate + Self.quickTimeEpoch).rounded(), 0), 4e18))
    }
}
