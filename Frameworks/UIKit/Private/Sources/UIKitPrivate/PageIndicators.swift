import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The row of dots a page control shows, one for each page, and how a tap on it changes the page.
///
/// Sizes were measured on Mac Catalyst 27.0: the row is 26 points across and 20 points longer than
/// 18 points for each page.
public struct PageIndicators: Equatable, Sendable {
    /// The distance from one dot's center to the next.
    public static let pitch: CGFloat = 18
    /// What the row adds to its dots along its length.
    public static let padding: CGFloat = 20
    /// The row's thickness.
    public static let breadth: CGFloat = 26
    /// A dot's diameter.
    public static let dotDiameter: CGFloat = 7

    /// The order the dots go in.
    public enum Direction: Int, Sendable {
        /// Left to right; the natural direction of left-to-right text.
        case natural = 0
        /// Left to right.
        case leftToRight = 1
        /// Right to left.
        case rightToLeft = 2
        /// Top to bottom.
        case topToBottom = 3
        /// Bottom to top.
        case bottomToTop = 4

        /// Whether the dots run up or down.
        public var isVertical: Bool { self == .topToBottom || self == .bottomToTop }
        /// Whether page 0 is at the right or the bottom.
        public var isReversed: Bool { self == .rightToLeft || self == .bottomToTop }
    }

    /// How many pages there are; never negative.
    public var pages: Int
    /// The page shown; within the pages, or 0 when there are none.
    public var current: Int
    /// The order of the dots.
    public var direction: Direction

    /// Makes a row; the counts are brought into range.
    public init(pages: Int = 0, current: Int = 0, direction: Direction = .natural) {
        self.pages = max(0, pages)
        self.current = 0
        self.direction = direction
        self.current = clamped(current)
    }

    /// A page brought within the pages.
    public func clamped(_ page: Int) -> Int { max(0, min(page, pages - 1)) }

    /// Changes the number of pages, keeping the current page within them.
    public mutating func setPages(_ count: Int) {
        pages = max(0, count)
        current = clamped(current)
    }

    /// The size of a row of `count` dots; zero for no pages.
    public static func size(forPages count: Int, direction: Direction = .natural) -> CGSize {
        guard count > 0 else { return .zero }
        let length = padding + pitch * CGFloat(count)
        return direction.isVertical ? CGSize(width: breadth, height: length) : CGSize(width: length, height: breadth)
    }

    /// The size of this row.
    public var size: CGSize { Self.size(forPages: pages, direction: direction) }

    /// The center of a page's dot, with the row centered in `bounds`.
    public func center(ofPage page: Int, in bounds: CGRect) -> CGPoint {
        let slot = direction.isReversed ? pages - 1 - page : page
        let along = -Self.pitch * CGFloat(pages) / 2 + Self.pitch * (CGFloat(slot) + 0.5)
        return direction.isVertical
            ? CGPoint(x: bounds.midX, y: bounds.midY + along)
            : CGPoint(x: bounds.midX + along, y: bounds.midY)
    }

    /// The page a tap at `point` moves to: one page toward the side of the current dot that was
    /// tapped, kept within the pages.
    public func page(afterTapAt point: CGPoint, in bounds: CGRect) -> Int {
        guard pages > 0 else { return 0 }
        let dot = center(ofPage: current, in: bounds)
        let beyond = direction.isVertical ? point.y > dot.y : point.x > dot.x
        let forward = beyond != direction.isReversed
        return clamped(current + (forward ? 1 : -1))
    }

    /// The page whose dot is nearest to a point, which a finger dragged along the dots is on.
    public func page(nearest point: CGPoint, in bounds: CGRect) -> Int {
        func distance(_ page: Int) -> CGFloat {
            let center = center(ofPage: page, in: bounds)
            return direction.isVertical ? abs(center.y - point.y) : abs(center.x - point.x)
        }
        return (0..<max(1, pages)).min { distance($0) < distance($1) } ?? 0
    }

    /// Whether a page number names one of the pages.
    public func contains(page: Int) -> Bool { page >= 0 && page < pages }

    /// The length of the current page's indicator while it shows a progress.
    public static let progressLength: CGFloat = 20

    /// The capsule the current page's indicator becomes while it shows a progress, longer along the row.
    public func progressIndicatorRect(ofPage page: Int, in bounds: CGRect) -> CGRect {
        let center = center(ofPage: page, in: bounds)
        let long = Self.progressLength, short = Self.dotDiameter
        return direction.isVertical
            ? CGRect(x: center.x - short / 2, y: center.y - long / 2, width: short, height: long)
            : CGRect(x: center.x - long / 2, y: center.y - short / 2, width: long, height: short)
    }

    /// The part of a progress capsule that is filled for a progress from 0 to 1, from the end the
    /// row starts at.
    public func filledPart(of capsule: CGRect, progress: Float) -> CGRect {
        let fraction = CGFloat(min(max(progress.isNaN ? 0 : progress, 0), 1))
        if direction.isVertical {
            let height = capsule.height * fraction
            let y = direction.isReversed ? capsule.maxY - height : capsule.minY
            return CGRect(x: capsule.minX, y: y, width: capsule.width, height: height)
        }
        let width = capsule.width * fraction
        let x = direction.isReversed ? capsule.maxX - width : capsule.minX
        return CGRect(x: x, y: capsule.minY, width: width, height: capsule.height)
    }

    /// The capsule drawn behind the dots, the row's size centered in `bounds`.
    public func backgroundRect(in bounds: CGRect) -> CGRect {
        let size = size
        return CGRect(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2, width: size.width, height: size.height)
    }

    /// Whether a background is drawn behind the dots, for the raw value of a background style
    /// (automatic, prominent, minimal) and whether the user is touching the control.
    public static func showsBackground(style: Int, interacting: Bool) -> Bool {
        switch style {
        case 1: return true
        case 0: return interacting
        default: return false
        }
    }
}
