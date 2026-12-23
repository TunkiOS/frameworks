/// A clock with hands: how large its parts are, and where the hands point.
public struct ClockFace: Equatable, Sendable {
    public struct Hand: Equatable, Sendable {
        public var length: Double
        public var width: Double
        /// How much of the length is behind the middle.
        public var overhang: Double
    }
    public var size: Double
    public var hour, minute, second: Hand
    /// How far the middle of a number is from the edge, and how large it is.
    public var numeralInset, numeralSize: Double
    /// The dots in the middle, over the hour's and the second's hand.
    public var hourDot, secondDot: Double

    /// The style for cells.
    public static let cell = ClockFace(size: 120, hour: Hand(length: 31.68, width: 2.5, overhang: 0), minute: Hand(length: 54.72, width: 2.5, overhang: 0),
                                       second: Hand(length: 60.76, width: 1, overhang: 7), numeralInset: 11.5, numeralSize: 14, hourDot: 6, secondDot: 3)

    /// It is dark before 6 and from 18 on.
    public static func isNight(hour: Int) -> Bool { !(6..<18).contains(hour) }

    /// Where the hands point, as parts of a turn. The one for minutes jumps, and the one for hours moves with each minute.
    public static func turns(hour: Int, minute: Int, second: Double) -> (hour: Double, minute: Double, second: Double) {
        (Double(hour % 12 * 60 + minute) / 720, Double(minute) / 60, second / 60)
    }

    /// Where the number `numeral` of 12 is, from the upper left corner.
    public func center(of numeral: Int, sine: (Double) -> Double, cosine: (Double) -> Double) -> (x: Double, y: Double) {
        let angle = Double(numeral) / 6 * Double.pi, radius = size / 2 - numeralInset
        return (size / 2 + radius * sine(angle), size / 2 - radius * cosine(angle))
    }
}
