// Seconds since the start of 1904, and since the start of 2001.

public enum DateSeconds {

    /// From the start of 1904 to that of 2001.
    public static let from1904To2001 = 3_061_152_000.0

    public static func time(_ seconds: Int64) -> Double { Double(seconds) - from1904To2001 }

    public static func time(_ utc: UTCSeconds) -> Double {
        Double(UInt64(utc.high) << 32 | UInt64(utc.low)) - from1904To2001 + Double(utc.fraction) / 65536
    }

    /// Whole seconds since 1904, rounded to the nearest 65536th of a second first and then down.
    public static func whole(_ time: Double) -> Int64 {
        let seconds = ((time + from1904To2001) * 65536).rounded() / 65536
        guard !seconds.isNaN else { return 0 }
        guard seconds.magnitude < 9.2e18 else { return seconds < 0 ? .min : .max }
        return Int64(seconds.rounded(.down))
    }
}

/// A UTCDateTime: 48 bits of seconds since 1904, and 65536ths of a second.
public struct UTCSeconds: Equatable, Sendable {

    public var high: UInt16
    public var low: UInt32
    public var fraction: UInt16

    public init(high: UInt16, low: UInt32, fraction: UInt16) {
        self.high = high
        self.low = low
        self.fraction = fraction
    }

    /// The nearest there is to a time since 2001.
    public init(_ time: Double) {
        let units = ((time + DateSeconds.from1904To2001) * 65536).rounded()
        guard units < 18_446_744_073_709_551_615 else { self.init(high: .max, low: .max, fraction: .max); return }
        let value = units > 0 ? UInt64(units) : 0
        self.init(high: UInt16(value >> 48), low: UInt32(truncatingIfNeeded: value >> 16), fraction: UInt16(truncatingIfNeeded: value))
    }
}
