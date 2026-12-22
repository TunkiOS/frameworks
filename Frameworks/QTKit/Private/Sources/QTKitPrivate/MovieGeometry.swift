/// A size in points, which need not be whole.
@frozen public struct MovieSize: Equatable, Hashable, Sendable {
    public var width: Double
    public var height: Double

    public static let zero = MovieSize(width: 0, height: 0)

    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    public var isEmpty: Bool { !(width > 0 && height > 0) }
}

/// A rectangle, measured from the top left.
@frozen public struct MovieRect: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public var size: MovieSize { MovieSize(width: width, height: height) }

    /// Whether a point is inside, or on the left or top edge.
    public func contains(x: Double, y: Double) -> Bool { x >= self.x && x < self.x + width && y >= self.y && y < self.y + height }

    /// The largest rectangle in the shape of a size that fits in this one, in its middle, to
    /// whole points. A size with no shape takes it all.
    public func fitting(_ size: MovieSize) -> MovieRect {
        guard !size.isEmpty, width > 0, height > 0 else { return self }
        let scale = min(width / size.width, height / size.height)
        let fitWidth = min((size.width * scale).rounded(), width), fitHeight = min((size.height * scale).rounded(), height)
        return MovieRect(x: x + ((width - fitWidth) / 2).rounded(.down), y: y + ((height - fitHeight) / 2).rounded(.down), width: fitWidth, height: fitHeight)
    }

    func union(_ other: MovieRect) -> MovieRect {
        let left = min(x, other.x), top = min(y, other.y)
        return MovieRect(x: left, y: top, width: max(x + width, other.x + other.width) - left, height: max(y + height, other.y + other.height) - top)
    }
}

/// How a track is placed in its movie: a point (x, y) goes to (ax + cy + x0, bx + dy + y0).
struct MovieMatrix: Equatable, Sendable {
    var a, b, c, d, x, y: Double

    static let identity = MovieMatrix(a: 1, b: 0, c: 0, d: 1, x: 0, y: 0)

    func point(_ px: Double, _ py: Double) -> (Double, Double) { (a * px + c * py + x, b * px + d * py + y) }

    /// The upright box around a size placed by it.
    func bounds(of size: MovieSize) -> MovieRect {
        let corners = [point(0, 0), point(size.width, 0), point(0, size.height), point(size.width, size.height)]
        let left = corners.map(\.0).min()!, top = corners.map(\.1).min()!
        return MovieRect(x: left, y: top, width: corners.map(\.0).max()! - left, height: corners.map(\.1).max()! - top)
    }

    /// What takes the points back; nil when it flattens them.
    var inverse: MovieMatrix? {
        let determinant = a * d - b * c
        guard abs(determinant) > 1e-9 else { return nil }
        let (ia, ib, ic, id) = (d / determinant, -b / determinant, -c / determinant, a / determinant)
        return MovieMatrix(a: ia, b: ib, c: ic, d: id, x: -(ia * x + ic * y), y: -(ib * x + id * y))
    }

    /// This one, then a scale and a move.
    func scaled(_ sx: Double, _ sy: Double, movedBy mx: Double = 0, _ my: Double = 0) -> MovieMatrix {
        MovieMatrix(a: a * sx, b: b * sy, c: c * sx, d: d * sy, x: x * sx + mx, y: y * sy + my)
    }
}

/// How the shape of the pixels and the edges of the picture are treated.
public enum MovieApertureMode: Hashable, Sendable {
    /// Tracks have the dimensions they were given.
    case classic
    /// Pixels in their right shape, cropped to the clean aperture.
    case clean
    /// Pixels in their right shape, uncropped.
    case production
    /// Pixels as they are coded.
    case encodedPixels
}
