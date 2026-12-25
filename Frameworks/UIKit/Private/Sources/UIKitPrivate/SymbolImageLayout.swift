import CacaoSymbols

/// The size, padding, baseline and stroke of a system symbol image, from
/// its configuration's point size, scale and weight.
///
/// A symbol is drawn in a square, padded on every side, at the screen's
/// scale. The measurements follow what the system's symbol images show for
/// square-ish symbols such as `star` and `gearshape`; a symbol's own shape
/// does not change them, because the drawings here are all square.
public struct SymbolImageLayout: Hashable, Sendable {

    /// The point size the symbol is sized for.
    public var pointSize: Double

    /// `UIImageSymbolScale`: small 1, medium 2, large 3; anything else is
    /// medium.
    public var scale: Int

    /// `UIImageSymbolWeight`: ultra light 1 to black 9; anything else is
    /// regular.
    public var weight: Int

    /// The point size of a configuration that sets none: the body text
    /// style's size at the default content size.
    public static let defaultPointSize = 17.0

    /// A layout for a point size, scale and weight.
    public init(pointSize: Double, scale: Int, weight: Int) {
        self.pointSize = pointSize > 0 ? pointSize : Self.defaultPointSize
        self.scale = scale
        self.weight = weight
    }

    /// The weight, with anything unset or out of range as regular.
    public var resolvedWeight: Int { (1...9).contains(weight) ? weight : 4 }

    /// How much the scale enlarges the symbol over medium.
    ///
    /// QUIRK: small symbols come out about 0.79 times as tall as medium ones,
    /// and large ones about 1.29 times; observed for `star` on Mac Catalyst
    /// 27.0, pinned by runSymbolImageTests.
    public var scaleFactor: Double {
        switch scale {
        case 1: 0.79
        case 3: 1.29
        default: 1
        }
    }

    /// How much the weight enlarges the symbol over regular.
    ///
    /// QUIRK: heavier symbols come out a little larger, about 4% from regular
    /// to ultra light or bold; observed for `star` on Mac Catalyst 27.0,
    /// pinned by runSymbolImageTests.
    public var weightFactor: Double { 1 + Double(resolvedWeight - 4) * 0.0125 }

    /// The side of the square the symbol is drawn in, in points.
    public var drawingSide: Double { pointSize * scaleFactor * weightFactor * 1.06 }

    /// The padding on each side of the drawing, in points.
    public var padding: Double { drawingSide * 0.083 }

    /// The side of the whole image, padding included, in points, to the
    /// nearest half point.
    ///
    /// QUIRK: a square-ish symbol's image is about 1.24 times its point size,
    /// and its sides are whole or half points; observed on Mac Catalyst 27.0,
    /// pinned by runSymbolImageTests.
    public var imageSide: Double { ((drawingSide + 2 * padding) * 2).rounded() / 2 }

    /// The distance from the image's bottom to the text baseline it sits on,
    /// for a font whose cap height is given: the symbol is centered on the
    /// middle of the capitals.
    ///
    /// QUIRK: a symbol's baseline is about half its height less half the
    /// font's cap height; observed on Mac Catalyst 27.0, pinned by
    /// runSymbolImageTests.
    public func baselineOffset(capHeight: Double) -> Double {
        max(((imageSide - capHeight) / 2 * 2).rounded() / 2, 0)
    }

    /// The width of the symbol's strokes, in its drawing's unit square.
    public var lineWidth: Double { SystemSymbols.lineWidth(weight: resolvedWeight * 100) }

    /// The shapes of the symbol with a name, in drawing order, or nil for a
    /// name without a drawing.
    public static func shapes(named name: String) -> [SymbolShape]? {
        SystemSymbols.parts(named: name)?.map(SymbolShape.init) ?? composedShapes(named: name)
    }

    /// The symbols the symbol library has no drawing for, put together here
    /// from ones it has: `apple.writing.tools`, the picture of the Writing
    /// Tools bar button item, is a pencil with a spark at its upper left.
    private static func composedShapes(named name: String) -> [SymbolShape]? {
        guard name == "apple.writing.tools", let pencil = SystemSymbols.parts(named: "pencil") else { return nil }
        let x = 0.22, y = 0.22, reach = 0.2
        let spark = SymbolShape(steps: [
            .move(x: x, y: y - reach),
            .quadCurve(x: x + reach, y: y, controlX: x, controlY: y),
            .quadCurve(x: x, y: y + reach, controlX: x, controlY: y),
            .quadCurve(x: x - reach, y: y, controlX: x, controlY: y),
            .quadCurve(x: x, y: y - reach, controlX: x, controlY: y),
            .close,
        ], isFilled: true, isKnockout: false)
        return pencil.map { SymbolShape($0).scaled(by: 0.8, towardX: 1, y: 1) } + [spark]
    }
}

/// One shape of a symbol, in its drawing's unit square with y growing down:
/// stroked or filled in the symbol's color, or cleared from the shapes
/// before it.
public struct SymbolShape: Hashable, Sendable {

    /// One step of the shape's outline.
    public enum Step: Hashable, Sendable {
        /// Starts a subpath at a point.
        case move(x: Double, y: Double)
        /// A line to a point.
        case line(x: Double, y: Double)
        /// A quadratic Bézier curve to a point.
        case quadCurve(x: Double, y: Double, controlX: Double, controlY: Double)
        /// A cubic Bézier curve to a point.
        case curve(x: Double, y: Double, control1X: Double, control1Y: Double, control2X: Double, control2Y: Double)
        /// Closes the subpath.
        case close
    }

    /// The outline, in order.
    public var steps: [Step]

    /// Whether the outline is filled; otherwise it is stroked with round caps
    /// and joins.
    public var isFilled: Bool

    /// Whether the shape is cleared from the shapes before it.
    public var isKnockout: Bool

    init(steps: [Step], isFilled: Bool, isKnockout: Bool) {
        self.steps = steps
        self.isFilled = isFilled
        self.isKnockout = isKnockout
    }

    /// The shape made smaller or larger, a point of the unit square staying where it is.
    func scaled(by factor: Double, towardX fixedX: Double, y fixedY: Double) -> SymbolShape {
        func placed(_ x: Double, _ y: Double) -> (x: Double, y: Double) {
            (fixedX + (x - fixedX) * factor, fixedY + (y - fixedY) * factor)
        }
        var shape = self
        shape.steps = steps.map { step in
            switch step {
            case let .move(x, y):
                let to = placed(x, y)
                return .move(x: to.x, y: to.y)
            case let .line(x, y):
                let to = placed(x, y)
                return .line(x: to.x, y: to.y)
            case let .quadCurve(x, y, controlX, controlY):
                let to = placed(x, y), control = placed(controlX, controlY)
                return .quadCurve(x: to.x, y: to.y, controlX: control.x, controlY: control.y)
            case let .curve(x, y, control1X, control1Y, control2X, control2Y):
                let to = placed(x, y), first = placed(control1X, control1Y), second = placed(control2X, control2Y)
                return .curve(x: to.x, y: to.y, control1X: first.x, control1Y: first.y, control2X: second.x, control2Y: second.y)
            case .close:
                return .close
            }
        }
        return shape
    }

    init(_ part: SymbolPart) {
        isFilled = part.isFilled
        isKnockout = part.isKnockout
        steps = part.path.elements.map { element in
            switch element {
            case let .move(to): .move(x: to.x, y: to.y)
            case let .line(to): .line(x: to.x, y: to.y)
            case let .quadCurve(to, control): .quadCurve(x: to.x, y: to.y, controlX: control.x, controlY: control.y)
            case let .curve(to, c1, c2): .curve(x: to.x, y: to.y, control1X: c1.x, control1Y: c1.y, control2X: c2.x, control2Y: c2.y)
            case .closeSubpath: .close
            }
        }
    }
}
