/// The slide that shows another controller of a navigation stack: the upper view comes in from the trailing edge or
/// leaves over it, and the lower one follows it by part of the way.
public struct NavigationSlide: Equatable, Sendable {
    /// How long the whole way takes, in seconds.
    public static let duration = 0.35
    /// The part of the width the lower view moves by.
    static let follow = 0.3

    public var width: Double
    /// Whether the upper view leaves.
    public var isPop: Bool
    public var rightToLeft: Bool

    public init(width: Double, isPop: Bool, rightToLeft: Bool = false) {
        self.width = width
        self.isPop = isPop
        self.rightToLeft = rightToLeft
    }

    /// Where the left edges of the two views are when the slide has gone a part of its way, from 0 to 1.
    public func offsets(at fraction: Double) -> (upper: Double, lower: Double) {
        let gone = min(max(fraction, 0), 1)
        // How far the upper view covers the lower one.
        let covers = isPop ? 1 - gone : gone
        let sign = rightToLeft ? -1.0 : 1.0
        return (sign * width * (1 - covers), -sign * width * Self.follow * covers)
    }

    /// The part of the way a finger that moved right by a distance has taken a pop.
    public func fraction(moved distance: Double) -> Double {
        guard width > 0 else { return 0 }
        return min(max((rightToLeft ? -distance : distance) / width, 0), 1)
    }

    /// Whether a pop goes on when the finger lifts: when it moves on fast enough, or is over the middle and does not
    /// move back.
    public func finishes(moved distance: Double, velocity: Double) -> Bool {
        let speed = rightToLeft ? -velocity : velocity
        if abs(speed) > 300 { return speed > 0 }
        return fraction(moved: distance) > 0.5
    }

    /// How long the rest of the way takes.
    public static func duration(from fraction: Double, finishing: Bool) -> Double {
        max(duration * (finishing ? 1 - fraction : fraction), 0.1)
    }
}
