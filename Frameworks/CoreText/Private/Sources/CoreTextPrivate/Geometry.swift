import SwiftText

/// The part of an affine transform that a font has: how its glyphs are stretched, turned and slanted.
public struct FontMatrix: Hashable, Sendable {
    /// x' = ax + cy and y' = bx + dy.
    public var a: Double, b: Double, c: Double, d: Double

    /// A matrix of those values.
    public init(a: Double = 1, b: Double = 0, c: Double = 0, d: Double = 1) { (self.a, self.b, self.c, self.d) = (a, b, c, d) }

    /// The matrix that changes nothing.
    public static let identity = FontMatrix()

    func callAsFunction(_ x: Double, _ y: Double) -> Point { Point(x: a * x + c * y, y: b * x + d * y) }
}

extension GlyphBounds {
    /// How wide it is.
    public var width: Double { right - left }
    /// How tall it is.
    public var height: Double { top - bottom }

    func scaled(by scale: Double) -> GlyphBounds { GlyphBounds(left: left * scale, bottom: bottom * scale, right: right * scale, top: top * scale) }

    func moved(x: Double, y: Double) -> GlyphBounds { GlyphBounds(left: left + x, bottom: bottom + y, right: right + x, top: top + y) }

    /// The box around its corners, once they are moved.
    func applying(_ matrix: FontMatrix) -> GlyphBounds {
        let corners = [matrix(left, bottom), matrix(right, bottom), matrix(left, top), matrix(right, top)], xs = corners.map(\.x), ys = corners.map(\.y)
        return GlyphBounds(left: xs.min()!, bottom: ys.min()!, right: xs.max()!, top: ys.max()!)
    }

    /// The box around this one and another.
    public func union(_ other: GlyphBounds) -> GlyphBounds {
        GlyphBounds(left: min(left, other.left), bottom: min(bottom, other.bottom), right: max(right, other.right), top: max(top, other.top))
    }
}

extension PathElement {
    func applying(_ matrix: FontMatrix) -> PathElement {
        func moved(_ point: Point) -> Point { matrix(point.x, point.y) }
        return switch self {
        case .move(let to): .move(to: moved(to))
        case .line(let to): .line(to: moved(to))
        case .quadCurve(let to, let control): .quadCurve(to: moved(to), control: moved(control))
        case .curve(let to, let first, let second): .curve(to: moved(to), control1: moved(first), control2: moved(second))
        case .close: .close
        }
    }
}
