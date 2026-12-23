import Foundation

/// The arithmetic of a page control's progress: the range it is kept in, the time each page takes
/// under a timer, how far the timer has moved it, and which page comes next.
public struct PageProgressClock: Equatable, Sendable {
    /// The time a page takes unless it has one of its own.
    public var preferredDuration: Double
    /// The pages given a time of their own.
    public private(set) var durations: [Int: Double] = [:]

    /// Makes a clock; the preferred duration must be above zero.
    public init(preferredDuration: Double) {
        self.preferredDuration = preferredDuration
    }

    /// Whether a time can be a page's duration.
    public static func isValidDuration(_ duration: Double) -> Bool { duration > 0 && duration.isFinite }

    /// A progress kept within 0 and 1; not-a-number is 0.
    public static func clamped(_ progress: Float) -> Float {
        progress.isNaN ? 0 : min(max(progress, 0), 1)
    }

    /// Gives a page a time of its own; a time that is not above zero takes the page's own time away.
    public mutating func setDuration(_ duration: Double, forPage page: Int) {
        durations[page] = Self.isValidDuration(duration) ? duration : nil
    }

    /// The time a page takes.
    public func duration(forPage page: Int) -> Double { durations[page] ?? preferredDuration }

    /// The progress `elapsed` seconds after `progress` on a page, at most 1.
    public func advanced(_ progress: Float, by elapsed: Double, onPage page: Int) -> Float {
        let duration = duration(forPage: page)
        guard duration > 0 else { return 1 }
        return Self.clamped(progress + Float(elapsed / duration))
    }

    /// The page the timer moves to after `page` of `pages`: the next one, the first one after the
    /// last when the timer wraps, or nil when it stops.
    public static func page(after page: Int, of pages: Int, wraps: Bool) -> Int? {
        guard pages > 0 else { return nil }
        if page + 1 < pages { return page + 1 }
        return wraps ? 0 : nil
    }
}
