/// Where the tabs of a paragraph end.
public struct TabStops: Equatable, Sendable {
    /// The stops of the paragraph from the start of its lines.
    /// QUIRK: a tab goes to the first of them that is past it, in the order they are given in, which is that of the places only
    /// where they were given so; observed on Mac Catalyst 27.0, pinned by runTabStopTests.
    public let locations: [Double]
    /// The distance of the stops after those, 0 for none.
    public let interval: Double
    /// Whether that distance is measured from the last of the stops, and not from the start of the line.
    /// QUIRK: after a stop at 40 an interval of 30 has stops at 60 and 90 in TextKit 1, and at 70 and 100 in Core Text, string
    /// drawing and TextKit 2. Observed with `location(forGlyphAt:)` and by drawing on Mac Catalyst 27.0, pinned by
    /// runTabStopTests.
    public let measuresFromLast: Bool

    /// Stops at some places, and more at an interval after them.
    public init(locations: [Double], interval: Double, measuresFromLast: Bool) {
        self.locations = locations
        self.interval = max(interval, 0)
        self.measuresFromLast = measuresFromLast
    }

    /// The stop a tab at a place goes to, nil where there is none left.
    public func next(after place: Double) -> Double? {
        if let set = locations.first(where: { $0 > place }) { return set }
        guard interval > 0 else { return nil }
        let start = measuresFromLast ? locations.last ?? 0 : 0
        return start + (((place - start) / interval).rounded(.down) + 1) * interval
    }

    /// The first stop the interval makes, nil without one.
    public var firstMade: Double? { interval > 0 ? next(after: locations.last ?? 0) : nil }
}
