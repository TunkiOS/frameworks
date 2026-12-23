/// Which of the items is shown.
public struct PreviewSelection: Equatable, Sendable {
    public private(set) var count = 0
    /// QUIRK: an index can be chosen that there is no item for, and stays. Observed on macOS 27.0, and pinned by the public tests
    /// ("choosing").
    public var index = 0
    public init() {}

    /// The index if there is an item for it.
    public var current: Int? { index >= 0 && index < count ? index : nil }

    public mutating func setCount(_ count: Int) { self.count = max(count, 0) }

    /// Takes a new number of items, after they were loaded again. The first one is shown if the one that was shown is gone.
    // QUIRK: it isn't the last one. Observed on macOS 27.0, and pinned by the public tests ("choosing").
    public mutating func reload(count: Int) {
        setCount(count)
        if current == nil { index = 0 }
    }

    /// The index of the item before or after the current one, from the last one on to the first one.
    public func step(_ step: Int) -> Int? {
        guard count > 1, let current else { return nil }
        return ((current + step) % count + count) % count
    }
}

/// How large a panel's content is.
public enum PreviewSize {
    /// The size of a picture or a page, made smaller until it takes no more than most of the screen, and not smaller than a panel
    /// can be.
    public static func fitted(width: Double, height: Double, screenWidth: Double, screenHeight: Double) -> (width: Double, height: Double) {
        guard width > 0, height > 0, screenWidth > 0, screenHeight > 0 else { return (800, 500) }
        let scale = min(1, screenWidth * 0.8 / width, screenHeight * 0.8 / height)
        return (max((width * scale).rounded(), 200), max((height * scale).rounded(), 150))
    }
}
