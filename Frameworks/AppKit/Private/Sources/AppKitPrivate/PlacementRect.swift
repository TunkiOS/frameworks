/// A rectangle for placing menus and popovers, with y increasing upwards, as
/// window and screen coordinates run.
public struct PlacementRect: Equatable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        (self.x, self.y, self.width, self.height) = (x, y, width, height)
    }

    public static let zero = PlacementRect(x: 0, y: 0, width: 0, height: 0)

    public var minX: Double { x }
    public var maxX: Double { x + width }
    public var midX: Double { x + width / 2 }
    public var minY: Double { y }
    public var maxY: Double { y + height }
    public var midY: Double { y + height / 2 }

    /// Whether the point is inside, the left and bottom edges included.
    public func contains(x px: Double, y py: Double) -> Bool { px >= minX && px < maxX && py >= minY && py < maxY }

    /// The rectangle moved in by the amounts on each side.
    public func insetBy(dx: Double, dy: Double) -> PlacementRect {
        PlacementRect(x: x + dx, y: y + dy, width: width - 2 * dx, height: height - 2 * dy)
    }
}
