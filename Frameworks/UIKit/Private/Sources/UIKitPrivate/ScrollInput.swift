import Foundation

/// Scrolling from a wheel or trackpad, summed up as the pan it stands for.
public struct ScrollInput: Sendable {
    /// How long after the last step of a wheel its scroll is over, in seconds: a wheel does not say when it stops.
    public static let wheelRest = 0.1

    /// How far the scroll has gone.
    public private(set) var translation = CGPoint.zero
    /// How fast it goes, in points a second.
    public private(set) var velocity = CGPoint.zero
    private var latest: Double?

    /// Starts at rest.
    public init() {}

    /// Whether a mask of scroll kinds, as in `UIScrollTypeMask`, takes a scroll that comes in steps (a wheel's) or
    /// smoothly (a trackpad's).
    public static func mask(_ mask: Int, takes discrete: Bool) -> Bool { mask & (discrete ? 1 : 2) != 0 }

    /// Adds a step of the scroll.
    public mutating func move(by delta: CGPoint, at time: Double) {
        translation.x += delta.x
        translation.y += delta.y
        if let latest, time > latest {
            velocity = CGPoint(x: delta.x / (time - latest), y: delta.y / (time - latest))
        }
        latest = time
    }
}
