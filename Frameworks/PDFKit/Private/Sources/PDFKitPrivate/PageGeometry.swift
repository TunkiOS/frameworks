/// A rectangle whose y coordinates grow upwards, as in a PDF page.
public struct PageRect: Equatable, Sendable {
    public var x, y, width, height: Double
    public init(x: Double, y: Double, width: Double, height: Double) {
        (self.x, self.y, self.width, self.height) = (x, y, width, height)
    }

    public var maxX: Double { x + width }
    public var maxY: Double { y + height }

    func contains(_ point: (x: Double, y: Double)) -> Bool { point.x >= x && point.x < maxX && point.y >= y && point.y < maxY }
    /// The area that two rectangles share.
    func shared(with other: PageRect) -> Double {
        max(0, min(maxX, other.maxX) - max(x, other.x)) * max(0, min(maxY, other.maxY) - max(y, other.y))
    }
    /// The square of the distance to a point, which is 0 inside.
    func distance(to point: (x: Double, y: Double)) -> Double {
        let across = max(x - point.x, 0, point.x - maxX), up = max(y - point.y, 0, point.y - maxY)
        return across * across + up * up
    }
}

/// How a page is turned.
public enum PageRotation {
    /// One of 0, 90, 180 and 270. An angle between two of them is the next one.
    public static func normalized(_ degrees: Int) -> Int {
        let turn = (degrees % 360 + 360) % 360
        return (turn + 89) / 90 * 90 % 360
    }

    /// The transform from the coordinates of a page, a box of which is shown, to those of the turned box, whose corner is at 0:
    /// the values a, b, c, d, tx and ty of an affine transform.
    public static func transform(box: PageRect, rotation: Int) -> [Double] {
        switch normalized(rotation) {
        case 90: [0, -1, 1, 0, -box.y, box.maxX]
        case 180: [-1, 0, 0, -1, box.maxX, box.maxY]
        case 270: [0, 1, -1, 0, box.maxY, -box.x]
        default: [1, 0, 0, 1, -box.x, -box.y]
        }
    }
}
