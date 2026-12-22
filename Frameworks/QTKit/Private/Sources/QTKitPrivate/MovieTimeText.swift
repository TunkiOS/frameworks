import Foundation

// The text form of times: `days:hours:minutes:seconds.units/scale`, with `-` in front of
// a time before zero, and `~` between the two times of a range.

extension MovieTime {
    /// The time as text, or nil for one with no value.
    public var text: String? {
        guard !isIndefinite, scale > 0 else { return nil }
        let units = value.magnitude, perSecond = scale.magnitude
        let seconds = units / perSecond
        func two(_ number: UInt64) -> String { number < 10 ? "0\(number)" : "\(number)" }
        let clock = "\(seconds / 86400):\(two(seconds / 3600 % 24)):\(two(seconds / 60 % 60)):\(two(seconds % 60))"
        return "\(value < 0 ? "-" : "")\(clock).\(two(units % perSecond))/\(scale)"
    }

    /// Reads the text form. Nothing in it may be left out.
    public init?(text: String) {
        var body = Substring(text.trimmingCharacters(in: .whitespaces))
        let isNegative = body.hasPrefix("-")
        if isNegative { body.removeFirst() }
        let fields = body.split(separator: ":", omittingEmptySubsequences: false)
        guard fields.count == 4 else { return nil }
        let last = fields[3].split(separator: "/", omittingEmptySubsequences: false)
        guard last.count == 2 else { return nil }
        let seconds = last[0].split(separator: ".", omittingEmptySubsequences: false)
        guard seconds.count == 2 else { return nil }
        var numbers: [Int128] = []
        for field in fields[0..<3] + seconds + [last[1]] {
            guard field.allSatisfy({ $0.isASCII && $0.isNumber }), let number = Int64(field) else { return nil }
            numbers.append(Int128(number))
        }
        let scale = numbers[5]
        guard scale > 0 else { return nil }
        let whole = ((numbers[0] * 24 + numbers[1]) * 60 + numbers[2]) * 60 + numbers[3]
        let (units, overflow) = whole.multipliedReportingOverflow(by: scale)
        guard !overflow, let value = Int64(exactly: units + numbers[4]) else { return nil }
        self.init(value: isNegative ? -value : value, scale: Int64(scale))
    }
}

extension MovieTimeRange {
    /// The range as text, or nil when either of its times has no value.
    public var text: String? {
        guard let start = start.text, let duration = duration.text else { return nil }
        return "\(start)~\(duration)"
    }

    /// Reads the text form. A single time is where a range of no length starts.
    public init?(text: String) {
        let parts = text.split(separator: "~", omittingEmptySubsequences: false)
        guard let first = parts.first, parts.count <= 2, let start = MovieTime(text: String(first)) else { return nil }
        guard parts.count == 2 else { self.init(start: start, duration: .zero); return }
        guard let duration = MovieTime(text: String(parts[1])) else { return nil }
        self.init(start: start, duration: duration)
    }
}

/// The text form of an SMPTE time: two digits each, with a semicolon before the frames
/// when the count drops frames.
public func timecodeText(hours: Int, minutes: Int, seconds: Int, frames: Int, dropsFrames: Bool) -> String {
    func two(_ number: Int) -> String { (0..<10).contains(number) ? "0\(number)" : "\(number)" }
    return "\(two(hours)):\(two(minutes)):\(two(seconds))\(dropsFrames ? ";" : ":")\(two(frames))"
}
