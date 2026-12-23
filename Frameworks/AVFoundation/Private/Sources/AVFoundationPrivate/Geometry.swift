/// A rectangle, wherever its numbers come from.
public struct Frame: Equatable, Sendable {
    public var x, y, width, height: Double
    public init(x: Double, y: Double, width: Double, height: Double) { (self.x, self.y, self.width, self.height) = (x, y, width, height) }

    /// How a picture fills the place it is shown in.
    public enum Gravity: Sendable { case fit, fill, stretch }

    /// Where a picture of some shape goes in the middle of this one: as large as fits, or as small as covers it.
    public func placing(width shapeWidth: Double, height shapeHeight: Double, _ gravity: Gravity = .fit) -> Frame {
        guard gravity != .stretch else { return self }
        let across = width / shapeWidth, down = height / shapeHeight
        // The side that limits it is taken as it is, so that no rounding shows.
        let isLimitedAcross = gravity == .fit ? across < down : across > down
        let size = isLimitedAcross ? (width, shapeHeight * across) : (shapeWidth * down, height)
        return Frame(x: x + (width - size.0) / 2, y: y + (height - size.1) / 2, width: size.0, height: size.1)
    }
}

/// How large a picture is made to fit into the largest size asked for, where a side of zero has no limit. It is never made larger.
public func limitedSize(width: Int, height: Int, maximum: (width: Double, height: Double)) -> (width: Int, height: Int) {
    var scale = 1.0
    if maximum.width > 0 { scale = min(scale, maximum.width / Double(width)) }
    if maximum.height > 0 { scale = min(scale, maximum.height / Double(height)) }
    return (max(1, Int((Double(width) * scale).rounded())), max(1, Int((Double(height) * scale).rounded())))
}
