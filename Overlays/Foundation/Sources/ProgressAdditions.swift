// NSProgress's Swift API: its optional numbers as Swift ones, and work that is
// counted by what it returns or throws.

extension Progress {
    /// The seconds the work is expected to take still; nil when it isn't known.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var estimatedTimeRemaining: TimeInterval? {
        get { __estimatedTimeRemaining?.doubleValue }
        set { __estimatedTimeRemaining = newValue.map { NSNumber(value: $0) } }
    }

    /// How fast the work goes, in bytes a second; nil when it isn't known.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var throughput: Int? {
        get { __throughput?.intValue }
        set { __throughput = newValue.map { NSNumber(value: $0) } }
    }

    /// How many files the work is on; nil when it isn't on files.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var fileTotalCount: Int? {
        get { __fileTotalCount?.intValue }
        set { __fileTotalCount = newValue.map { NSNumber(value: $0) } }
    }

    /// How many of the files are done; nil when the work isn't on files.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var fileCompletedCount: Int? {
        get { __fileCompletedCount?.intValue }
        set { __fileCompletedCount = newValue.map { NSNumber(value: $0) } }
    }

    /// Does work whose own progress counts for so many of this one's units.
    /// They are complete after it, also when it throws.
    public func performAsCurrent<ReturnType>(withPendingUnitCount unitCount: Int64, using work: () throws -> ReturnType) rethrows -> ReturnType {
        becomeCurrent(withPendingUnitCount: unitCount)
        defer { resignCurrent() }
        return try work()
    }
}
