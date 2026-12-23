/// When a display shows its next pictures, in the ticks of a clock.
public struct RefreshClock: Equatable, Sendable {
    /// The ticks from one picture to the next.
    public let period: Int64
    /// When one of them is shown.
    public let origin: UInt64

    /// - Parameter rate: The pictures of a second, or 0 if the display doesn't say.
    public init(rate: Double, frequency: Double, origin: UInt64) {
        let rate = rate.isFinite && rate >= 1 ? rate : 60
        period = max(Int64((frequency / rate).rounded()), 1)
        self.origin = origin
    }

    /// The first picture that is shown later than a time.
    public func refresh(after time: UInt64) -> UInt64 {
        guard time >= origin else { return origin }
        return origin + ((time - origin) / UInt64(period) + 1) * UInt64(period)
    }
}
