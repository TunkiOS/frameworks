import GraphiteCore
import Graphite2D
import GraphiteAppearance

// HITheme draws in a Core Graphics context the caller owns. The theme's
// pieces are GraphiteAppearance's areas of flat color in whole pixels; this
// file turns them into the few context calls that paint them, as values a
// test can read and the public module replays on the context.

/// A rectangle in the context's own units.
public struct ThemeCanvasRect: Hashable, Sendable {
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
}

/// A call on the context.
public enum ThemeCanvasOperation: Hashable, Sendable {
    /// CGContextSaveGState.
    case saveState
    /// CGContextRestoreGState.
    case restoreState
    /// CGContextSetRGBFillColor.
    case setFillColor(Theme.Color)
    /// CGContextFillRects.
    case fillRects([ThemeCanvasRect])
    /// CGContextClipToRects.
    case clipToRects([ThemeCanvasRect])
}

/// The part of a context a piece is drawn in, and which way its rows go.
///
/// With `kHIThemeOrientationNormal` the context's y grows downward, as an
/// HIView's does, and a pixel row's top is its y. With
/// `kHIThemeOrientationInverted` y grows upward, as a bare Core Graphics
/// context's does, and the piece is turned over within the rectangle it is
/// drawn for, so it looks the same on screen.
public struct ThemeCanvas: Hashable, Sendable {
    /// The rectangle the piece is drawn for, in whole pixels.
    public var area: Rect
    public var isInverted: Bool

    public init(area: Rect, orientation: UInt32) {
        self.area = area
        isInverted = orientation == 1
    }

    /// The whole pixels a rectangle in the context's units covers: each
    /// edge rounded down, and clamped to QuickDraw's range.
    public static func pixels(x: Double, y: Double, width: Double, height: Double) -> Rect {
        func edge(_ value: Double) -> Int16 {
            guard value.isFinite else { return value > 0 ? .max : .min }
            let down = value.rounded(.down)
            return down >= Double(Int16.max) ? .max : down <= Double(Int16.min) ? .min : Int16(down)
        }
        return Rect(top: edge(y), left: edge(x), bottom: edge(y + height), right: edge(x + width))
    }

    /// A whole-pixel rectangle in the context's units, as the caller gave it.
    public static func rect(_ rect: Rect) -> ThemeCanvasRect {
        ThemeCanvasRect(x: Double(rect.left), y: Double(rect.top),
                        width: Double(Int(rect.right) - Int(rect.left)), height: Double(Int(rect.bottom) - Int(rect.top)))
    }

    /// Where a row that is `y` down from the area's top lands in the context.
    public func row(_ y: Double) -> Double {
        isInverted ? Double(Int(area.top) + Int(area.bottom)) - y : y
    }

    /// A region's rectangles in the context.
    public func rects(_ region: Region) -> [ThemeCanvasRect] {
        region.rectangles.map { box in
            let height = Double(Int(box.bottom) - Int(box.top))
            return ThemeCanvasRect(x: Double(box.left), y: isInverted ? row(Double(box.bottom)) : Double(box.top),
                                   width: Double(Int(box.right) - Int(box.left)), height: height)
        }
    }

    /// The calls that paint the areas one after the other, inside a saved
    /// state so the caller's fill color is left as it was.
    public func operations(_ fills: [ThemeFill]) -> [ThemeCanvasOperation] {
        operations(fills.map { ($0.region, Theme.Color($0.color)) })
    }

    /// The same for areas whose colors have alpha.
    public func operations(_ fills: [(region: Region, color: Theme.Color)]) -> [ThemeCanvasOperation] {
        var calls: [ThemeCanvasOperation] = [.saveState]
        for fill in fills where !fill.region.isEmpty {
            calls.append(.setFillColor(fill.color))
            calls.append(.fillRects(rects(fill.region)))
        }
        calls.append(.restoreState)
        return calls
    }
}
