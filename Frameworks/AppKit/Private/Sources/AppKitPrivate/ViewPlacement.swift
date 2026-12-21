import Foundation

/// A rectangle as four numbers, for the arithmetic below.
public struct PlainRect: Equatable, Sendable {
    /// The low x edge.
    public var x: Double
    /// The low y edge.
    public var y: Double
    /// The width.
    public var width: Double
    /// The height.
    public var height: Double
    /// Makes a rectangle.
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x; self.y = y; self.width = width; self.height = height
    }
}

/// Fitting rectangles to the pixels of a backing store.
public enum BackingAlignment {
    // How each edge and length rounds, in the bit layout of the public alignment options:
    // bits 0 to 5 round inward (min x, min y, max x, max y, width, height),
    // bits 8 to 13 outward, and bits 16 to 21 to the nearest pixel.
    private enum Rounding { case inward, outward, nearest }

    private static func rule(_ options: UInt64, _ part: UInt64) -> Rounding? {
        if options & (1 << part) != 0 { return .inward }
        if options & (1 << (part + 8)) != 0 { return .outward }
        if options & (1 << (part + 16)) != 0 { return .nearest }
        return nil
    }

    /// One axis: min, max and length in pixels, each rounded by its rule; the one without a rule follows from the others.
    private static func axis(min low: Double, length: Double, scale: Double,
                             minRule: Rounding?, maxRule: Rounding?, lengthRule: Rounding?) -> (Double, Double) {
        let lowPixels = low * scale, highPixels = (low + length) * scale, lengthPixels = length * scale
        func round(_ value: Double, _ rule: Rounding, isMax: Bool) -> Double {
            switch rule {
            case .nearest: return value.rounded(.toNearestOrAwayFromZero)
            case .inward: return isMax ? value.rounded(.down) : value.rounded(.up)
            case .outward: return isMax ? value.rounded(.up) : value.rounded(.down)
            }
        }
        func roundLength(_ value: Double, _ rule: Rounding) -> Double {
            switch rule {
            case .nearest: return value.rounded(.toNearestOrAwayFromZero)
            case .inward: return value.rounded(.down)
            case .outward: return value.rounded(.up)
            }
        }
        var newLow = lowPixels, newHigh = highPixels
        switch (minRule, maxRule, lengthRule) {
        case let (minR?, maxR?, _):
            newLow = round(lowPixels, minR, isMax: false)
            newHigh = round(highPixels, maxR, isMax: true)
        case let (minR?, nil, lenR?):
            newLow = round(lowPixels, minR, isMax: false)
            newHigh = newLow + roundLength(lengthPixels, lenR)
        case let (nil, maxR?, lenR?):
            newHigh = round(highPixels, maxR, isMax: true)
            newLow = newHigh - roundLength(lengthPixels, lenR)
        case let (minR?, nil, nil):
            newLow = round(lowPixels, minR, isMax: false)
            newHigh = newLow + lengthPixels
        case let (nil, maxR?, nil):
            newHigh = round(highPixels, maxR, isMax: true)
            newLow = newHigh - lengthPixels
        case let (nil, nil, lenR?):
            newHigh = newLow + roundLength(lengthPixels, lenR)
        case (nil, nil, nil):
            break
        }
        return (newLow / scale, max(0, newHigh - newLow) / scale)
    }

    /// The rectangle with its edges and lengths on whole pixels of the scale, as the options say.
    public static func align(_ rect: PlainRect, options: UInt64, scale: Double) -> PlainRect {
        let factor = scale > 0 ? scale : 1
        let (x, width) = axis(min: rect.x, length: rect.width, scale: factor,
                              minRule: rule(options, 0), maxRule: rule(options, 2), lengthRule: rule(options, 4))
        let (y, height) = axis(min: rect.y, length: rect.height, scale: factor,
                               minRule: rule(options, 1), maxRule: rule(options, 3), lengthRule: rule(options, 5))
        return PlainRect(x: x, y: y, width: width, height: height)
    }

    /// The smallest rectangle on whole pixels that holds the given one.
    public static func enclosing(_ rect: PlainRect, scale: Double) -> PlainRect {
        align(rect, options: (1 << 8) | (1 << 9) | (1 << 10) | (1 << 11), scale: scale)
    }
}

/// The order of the views of a window for moving the key focus with the tab key.
public enum KeyViewOrder {
    /// The indexes of the rectangles (in a coordinate system whose y grows upward) in reading order:
    /// rows from the top down, and within a row from left to right. Two rectangles are in the same row
    /// when their vertical ranges overlap by at least half of the shorter one.
    public static func readingOrder(_ rects: [PlainRect]) -> [Int] {
        let byTop = rects.indices.sorted {
            let a = rects[$0], b = rects[$1]
            return a.y + a.height != b.y + b.height ? a.y + a.height > b.y + b.height : a.x < b.x
        }
        var rows: [[Int]] = []
        for index in byTop {
            let rect = rects[index]
            if let last = rows.last, let anchor = last.first {
                let other = rects[anchor]
                let overlap = min(rect.y + rect.height, other.y + other.height) - max(rect.y, other.y)
                if overlap >= min(rect.height, other.height) / 2 && min(rect.height, other.height) > 0 {
                    rows[rows.count - 1].append(index)
                    continue
                }
            }
            rows.append([index])
        }
        return rows.flatMap { row in row.sorted { rects[$0].x < rects[$1].x } }
    }
}

/// Where a drawer sits against its window.
public enum DrawerGeometry {
    /// The edges, numbered as the public rectangle edges are: min x 0, min y 1, max x 2, max y 3.
    public enum Edge: Int, Sendable { case minX = 0, minY, maxX, maxY }

    /// The drawer's frame against the parent's frame: outside the edge, as deep as the content size
    /// across the edge, and along the edge inset by the leading and trailing offsets.
    public static func frame(parent: PlainRect, edge: Edge, contentSize: (width: Double, height: Double),
                             leadingOffset: Double, trailingOffset: Double) -> PlainRect {
        switch edge {
        case .minX, .maxX:
            let height = max(0, parent.height - leadingOffset - trailingOffset)
            let x = edge == .minX ? parent.x - contentSize.width : parent.x + parent.width
            return PlainRect(x: x, y: parent.y + trailingOffset, width: contentSize.width, height: height)
        case .minY, .maxY:
            let width = max(0, parent.width - leadingOffset - trailingOffset)
            let y = edge == .minY ? parent.y - contentSize.height : parent.y + parent.height
            return PlainRect(x: parent.x + leadingOffset, y: y, width: width, height: contentSize.height)
        }
    }

    /// The content size kept within the minimum and maximum; a zero maximum means no limit.
    public static func clamp(_ size: (width: Double, height: Double), min low: (width: Double, height: Double),
                             max high: (width: Double, height: Double)) -> (width: Double, height: Double) {
        func limit(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
            let raised = Swift.max(value, lower)
            return upper > 0 ? Swift.min(raised, upper) : raised
        }
        return (limit(size.width, low.width, high.width), limit(size.height, low.height, high.height))
    }
}

