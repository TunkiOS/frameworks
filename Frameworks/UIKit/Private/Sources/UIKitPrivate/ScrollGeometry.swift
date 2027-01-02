import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Distances in from the four edges of a rectangle.
public struct ContentInsets: Equatable, Hashable, Sendable {
    public var top: CGFloat
    public var left: CGFloat
    public var bottom: CGFloat
    public var right: CGFloat

    public init(top: CGFloat = 0, left: CGFloat = 0, bottom: CGFloat = 0, right: CGFloat = 0) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }

    public static let zero = ContentInsets()

    /// The two insets added edge by edge.
    public static func + (lhs: ContentInsets, rhs: ContentInsets) -> ContentInsets {
        ContentInsets(top: lhs.top + rhs.top, left: lhs.left + rhs.left, bottom: lhs.bottom + rhs.bottom, right: lhs.right + rhs.right)
    }

    /// The rectangle with these insets taken off its edges.
    public func inset(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX + left, y: rect.minY + top,
               width: rect.width - left - right, height: rect.height - top - bottom)
    }
}

/// How a scroll view folds its safe area into the insets of its content.
public enum ContentInsetAdjustment: Int, Sendable {
    /// As `scrollableAxes`, and the vertical edges too where the view is the main content of a screen with bars.
    case automatic
    /// Only the edges of an axis that scrolls.
    case scrollableAxes
    /// Never.
    case never
    /// Every edge, always.
    case always

    /// The part of `safeArea` that is added to the content inset.
    ///
    /// - Parameters:
    ///   - scrollsHorizontally: whether the content is wider than the view, or the view always bounces sideways.
    ///   - scrollsVertically: the same, for the height.
    ///   - isMainContent: whether the view is what a controller inside a navigation controller shows first of all.
    public func adjustment(safeArea: ContentInsets, scrollsHorizontally: Bool, scrollsVertically: Bool, isMainContent: Bool = false) -> ContentInsets {
        switch self {
        case .never:
            return .zero
        case .always:
            return safeArea
        case .automatic, .scrollableAxes:
            let vertical = self == .automatic && isMainContent || scrollsVertically
            return ContentInsets(top: vertical ? safeArea.top : 0, left: scrollsHorizontally ? safeArea.left : 0,
                              bottom: vertical ? safeArea.bottom : 0, right: scrollsHorizontally ? safeArea.right : 0)
        }
    }
}

/// The arithmetic of a scroll view at rest: the content, the visible part of
/// it, and the insets around the content.
public struct ScrollGeometry: Equatable, Sendable {
    /// The size of the content.
    public var contentSize: CGSize
    /// The size of the visible part, the view's bounds.
    public var viewSize: CGSize
    /// The space around the content that can be scrolled to, safe area included.
    public var inset: ContentInsets

    public init(contentSize: CGSize, viewSize: CGSize, inset: ContentInsets = .zero) {
        self.contentSize = contentSize
        self.viewSize = viewSize
        self.inset = inset
    }

    /// The offset that shows the top left corner of the content and its inset.
    public var minimumOffset: CGPoint { CGPoint(x: -inset.left, y: -inset.top) }

    /// The offset that shows the bottom right corner, never less than the minimum.
    public var maximumOffset: CGPoint {
        CGPoint(x: max(-inset.left, contentSize.width + inset.right - viewSize.width),
                y: max(-inset.top, contentSize.height + inset.bottom - viewSize.height))
    }

    /// Whether the content and its insets are wider than the view.
    public var overflowsHorizontally: Bool { contentSize.width + inset.left + inset.right > viewSize.width }

    /// Whether the content and its insets are taller than the view.
    public var overflowsVertically: Bool { contentSize.height + inset.top + inset.bottom > viewSize.height }

    /// Whether the content alone is wider than the view, which makes it one that scrolls sideways for the safe area.
    ///
    /// QUIRK: the content inset does not count: content of 395 points with 10 more at each side in a view of 400 takes no safe
    /// area in. Observed on Mac Catalyst 27.0, pinned by runScrollableAxisTests.
    public var contentIsWider: Bool { contentSize.width > viewSize.width }

    /// Whether the content alone is taller than the view.
    public var contentIsTaller: Bool { contentSize.height > viewSize.height }

    /// The offset moved inside the range the content allows.
    public func clamp(_ offset: CGPoint) -> CGPoint {
        let low = minimumOffset, high = maximumOffset
        // Adding zero turns a negative zero into zero.
        return CGPoint(x: min(max(offset.x, low.x), high.x) + 0, y: min(max(offset.y, low.y), high.y) + 0)
    }

    /// The offset once the adjusted inset goes from `old` to `new` for bars or a refresh control: content resting at the
    /// top or left edge of the old inset rests at the edge of the new one; elsewhere it stays.
    public static func offset(_ offset: CGPoint, afterInsetChangeFrom old: ContentInsets, to new: ContentInsets) -> CGPoint {
        var moved = offset
        if offset.y == -old.top { moved.y = -new.top }
        if offset.x == -old.left { moved.x = -new.left }
        return moved
    }

    /// The offset once the safe area has made the adjusted inset `inset` in place of `old`.
    ///
    /// QUIRK: the content moves along with the edge wherever it is scrolled to, and is then kept in range; observed on Mac
    /// Catalyst 27.0 with the offset at the top, near it and at the end, pinned by `safeAreaMovesTheContent` and
    /// runScrollableAxisTests.
    public func offset(_ offset: CGPoint, afterSafeAreaChangeFrom old: ContentInsets) -> CGPoint {
        clamp(CGPoint(x: offset.x + old.left - inset.left, y: offset.y + old.top - inset.top))
    }

    /// Whether the offset is inside the range the content allows.
    public func contains(_ offset: CGPoint) -> Bool { clamp(offset) == offset }

    /// The offset that shows `rect` (in content coordinates) by scrolling as
    /// little as possible from `offset`: nothing when it already shows; its
    /// leading edge first when it is bigger than the view; always within the
    /// content.
    public func offset(showing rect: CGRect, from offset: CGPoint) -> CGPoint {
        func axis(_ current: CGFloat, _ start: CGFloat, _ end: CGFloat, _ length: CGFloat,
                  _ before: CGFloat, _ after: CGFloat) -> CGFloat {
            if start < current + before { return start - before }
            if end > current + length - after { return min(end - length + after, start - before) }
            return current
        }
        let target = CGPoint(x: axis(offset.x, rect.minX, rect.maxX, viewSize.width, inset.left, inset.right),
                             y: axis(offset.y, rect.minY, rect.maxY, viewSize.height, inset.top, inset.bottom))
        return clamp(target)
    }

    /// The offset a paging scroll view settles on: the page under `offset`
    /// moved one page in the direction of a fast enough `velocity` (points a
    /// second, of the content), or the nearest page; a page is the size of
    /// the view, counted from the minimum offset.
    public func pageOffset(for offset: CGPoint, velocity: CGPoint, from start: CGPoint) -> CGPoint {
        func axis(_ value: CGFloat, _ speed: CGFloat, _ origin: CGFloat, _ page: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat {
            guard page > 0 else { return value }
            let startPage = ((origin - low) / page).rounded()
            var target: CGFloat
            if abs(speed) > ScrollMotion.pagingFlickSpeed {
                target = startPage + (speed > 0 ? 1 : -1)
            } else {
                target = ((value - low) / page).rounded()
            }
            // A flick moves one page at most.
            target = min(max(target, startPage - 1), startPage + 1)
            return min(max(low + target * page, low), high)
        }
        let low = minimumOffset, high = maximumOffset
        return CGPoint(x: axis(offset.x, velocity.x, start.x, viewSize.width, low.x, high.x),
                       y: axis(offset.y, velocity.y, start.y, viewSize.height, low.y, high.y))
    }
}

/// Where a scroll indicator goes along its track.
public enum ScrollIndicatorGeometry {
    /// How thick an indicator is, in points.
    public static let thickness: CGFloat = 3
    /// The gap between an indicator and the view's edges.
    public static let margin: CGFloat = 3
    /// The shortest an indicator gets while the content is within its range.
    public static let minimumLength: CGFloat = 36

    /// An indicator's start and length on a track from `low` to `high`, with
    /// the content at `offset` in a range from `minimum` to `maximum`, and
    /// `visible` of `total` points of it showing. Pulled past an edge, the
    /// indicator shrinks by the overshoot, down to twice its thickness.
    public static func bar(offset: CGFloat, minimum: CGFloat, maximum: CGFloat, visible: CGFloat, total: CGFloat,
                           low: CGFloat, high: CGFloat) -> (start: CGFloat, length: CGFloat) {
        let track = max(high - low, 0)
        var length = max(track * min(visible / max(total, 1), 1), min(minimumLength, track))
        let overshoot = offset < minimum ? minimum - offset : offset > maximum ? offset - maximum : 0
        length = max(length - overshoot, thickness * 2)
        let progress = maximum > minimum ? min(max((offset - minimum) / (maximum - minimum), 0), 1) : 0
        return (low + (track - length) * progress, length)
    }
}

/// The arithmetic of zooming.
public enum ZoomGeometry {
    /// `scale` within the minimum and maximum.
    public static func clamp(_ scale: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        min(max(scale, minimum), max(minimum, maximum))
    }

    /// A pinch's scale past the limits: only a little further, when zoom bounces; at the limits otherwise.
    public static func banded(_ scale: CGFloat, minimum: CGFloat, maximum: CGFloat, bounces: Bool) -> CGFloat {
        guard bounces, scale > 0 else { return clamp(scale, minimum: minimum, maximum: maximum) }
        if scale < minimum { return minimum * pow(scale / minimum, 0.3) }
        if scale > maximum { return maximum * pow(scale / maximum, 0.3) }
        return scale
    }

    /// The offset that keeps the content point under `anchor` (a point of the
    /// view's visible part) in place when the scale goes from `old` to `new`.
    public static func offset(_ offset: CGPoint, keeping anchor: CGPoint, from old: CGFloat, to new: CGFloat) -> CGPoint {
        guard old > 0 else { return offset }
        let content = CGPoint(x: (offset.x + anchor.x) / old, y: (offset.y + anchor.y) / old)
        return CGPoint(x: content.x * new - anchor.x, y: content.y * new - anchor.y)
    }

    /// The scale and offset that fit `rect` (in the zoomed view's own
    /// coordinates) in a view of `viewSize`, as far as the scales allow, centered.
    public static func zoom(to rect: CGRect, viewSize: CGSize, minimum: CGFloat, maximum: CGFloat) -> (scale: CGFloat, offset: CGPoint)? {
        guard rect.width > 0, rect.height > 0 else { return nil }
        let scale = clamp(min(viewSize.width / rect.width, viewSize.height / rect.height), minimum: minimum, maximum: maximum)
        return (scale, CGPoint(x: rect.midX * scale - viewSize.width / 2, y: rect.midY * scale - viewSize.height / 2))
    }
}
