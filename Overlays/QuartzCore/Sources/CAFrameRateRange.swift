// The C struct stores 0 for "no preferred rate"; Swift sees that as nil.

@available(macOS 12.0, iOS 15.0, tvOS 15.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension CAFrameRateRange {
    /// Creates a range from its bounds and an optional preferred rate.
    public init(minimum: Float, maximum: Float, preferred: Float? = nil) {
        self.init()
        self.minimum = minimum
        self.maximum = maximum
        self.__preferred = preferred ?? 0
    }

    /// The preferred frame rate, or `nil` when there is no preference.
    public var preferred: Float? {
        get { __preferred == 0 ? nil : __preferred }
        set(rate) { __preferred = rate ?? 0 }
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension CAFrameRateRange: Equatable {
    /// Returns whether two ranges have the same minimum, maximum and preferred rate.
    public static func == (lhs: CAFrameRateRange, rhs: CAFrameRateRange) -> Bool {
        __CAFrameRateRangeIsEqualToRange(lhs, rhs)
    }
}
