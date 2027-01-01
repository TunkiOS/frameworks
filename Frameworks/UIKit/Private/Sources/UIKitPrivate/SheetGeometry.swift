import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a sheet goes in the container it is presented in.
///
/// The numbers are the system's on Mac Catalyst 27.0, read as `frameOfPresentedViewInContainerView` in a window 1330 by
/// 997 points and in a compact one 390 by 760, both with a safe area of 41 at the top. A size the controller prefers is
/// the sheet's here; the Mac's sheet is 20 points taller, for a strip of its own over the content.
public struct SheetGeometry: Equatable, Sendable {
    /// A form sheet with no size of its own.
    public static let form = CGSize(width: 620, height: 700)
    /// The width of a page sheet, which is as high as there is room for.
    public static let pageWidth: CGFloat = 960
    /// The least room at the sides of a sheet in the middle.
    public static let margin: CGFloat = 25
    /// The part of the largest sheet a medium one takes: 0.56, not the half its documentation speaks of.
    public static let medium: CGFloat = 0.56

    /// Along which side a sheet at the bottom of a regular width goes.
    public enum Side: Int, Sendable { case leading = 1, center = 2, trailing = 3 }

    public var container: CGSize
    /// The container's own safe area, at the top and the bottom.
    public var top: CGFloat
    public var bottom: CGFloat
    /// The size the controller prefers; a dimension of zero is no preference.
    public var preferred: CGSize
    public var isPage: Bool
    /// Whether the container's width and height are compact.
    public var compactWidth: Bool
    public var compactHeight: Bool
    /// Whether the sheet keeps to the bottom edge in a compact height, which it covers otherwise.
    public var attachedInCompactHeight: Bool
    /// Whether a sheet at the bottom edge is as wide as the controller prefers.
    public var widthFollows: Bool
    /// Whether the sheet has several heights to rest at.
    public var hasSeveralHeights: Bool
    /// The middle of what the sheet comes from, in the container, which a sheet that does not fill the width is centred over.
    public var source: CGPoint?

    public init(container: CGSize, top: CGFloat, bottom: CGFloat, preferred: CGSize = .zero, isPage: Bool = false, compactWidth: Bool = false,
                compactHeight: Bool = false, attachedInCompactHeight: Bool = false, widthFollows: Bool = false, hasSeveralHeights: Bool = false,
                source: CGPoint? = nil) {
        self.container = container
        self.top = top
        self.bottom = bottom
        self.preferred = preferred
        self.isPage = isPage
        self.compactWidth = compactWidth
        self.compactHeight = compactHeight
        self.attachedInCompactHeight = attachedInCompactHeight
        self.widthFollows = widthFollows
        self.hasSeveralHeights = hasSeveralHeights
        self.source = source
    }

    /// Whether the sheet covers the container.
    public var coversAll: Bool { compactHeight && !attachedInCompactHeight }

    /// Whether the sheet is at the bottom edge: in a compact width or height, or with several heights to rest at.
    public var isAttached: Bool { compactWidth || compactHeight || hasSeveralHeights }

    /// The largest sheet: over the whole container, up from its bottom edge, or in its middle.
    public var largest: CGRect {
        if coversAll { return CGRect(origin: .zero, size: container) }
        let wide = max(0, container.width - 2 * Self.margin)
        let wanted = isPage ? Self.pageWidth : preferred.width > 0 ? preferred.width : Self.form.width
        guard isAttached else {
            let inset = max(top, Self.margin), high = max(0, container.height - 2 * inset)
            let size = CGSize(width: min(wanted, wide), height: min(isPage ? high : preferred.height > 0 ? preferred.height : Self.form.height, high))
            var y = (container.height - size.height) / 2
            if let source { y = min(max(source.y - size.height / 2, inset + Self.sourceTop), container.height - inset - size.height) }
            return CGRect(x: across(size.width), y: y, width: size.width, height: size.height)
        }
        let fills = compactWidth || compactHeight
        let width = fills ? (widthFollows && preferred.width > 0 ? min(preferred.width, container.width) : container.width) : min(wanted, wide)
        return CGRect(x: fills ? (container.width - width) / 2 : across(width), y: top, width: width, height: max(0, container.height - top))
    }

    /// How far below the least room at the top a sheet over its source stays, when there is as much room.
    public static let sourceTop: CGFloat = 10

    /// Where a sheet of a width starts: in the middle, or over its source, with the least room at the sides.
    private func across(_ width: CGFloat) -> CGFloat {
        guard let source else { return (container.width - width) / 2 }
        return min(max(source.x - width / 2, Self.margin), container.width - Self.margin - width)
    }

    /// The most a height worked out by the program can be, which leaves the safe area at the bottom out.
    public var maximumHeight: CGFloat { max(0, largest.height - (isAttached && !coversAll ? bottom : 0)) }

    /// The sheet at a height, to half a point: at the bottom of the largest one.
    ///
    /// QUIRK: a sheet in the middle that is lower than the largest keeps to that one's bottom, not to the middle;
    /// observed on Mac Catalyst 27.0, pinned by `sheetPlaces`.
    public func frame(height: CGFloat, side: Side = .center, rightToLeft: Bool = false) -> CGRect {
        var frame = largest
        let height = coversAll ? frame.height : min(max((height * 2).rounded() / 2, 0), frame.height)
        frame.origin.y = frame.maxY - height
        frame.size.height = height
        if !compactWidth, !coversAll, side != .center {
            frame.origin.x = (side == .leading) == rightToLeft ? container.width - Self.margin - frame.width : Self.margin
        }
        return frame
    }

    /// Which of some heights a sheet let go at a height rests at, thrown at a speed (positive is down); nil when it is
    /// low enough to go away.
    public static func resting(at height: CGFloat, speed: CGFloat, among heights: [CGFloat]) -> Int? {
        guard let least = heights.min() else { return nil }
        // Where it would come to a stop.
        let end = height - speed * 0.15
        if end < least / 2 { return nil }
        return heights.indices.min { abs(heights[$0] - end) < abs(heights[$1] - end) }
    }
}

/// Where a popover goes beside what it points at. The system's popovers are windows of the Mac's own; the places here are
/// this implementation's.
public struct PopoverPlacement: Equatable, Sendable {
    /// The side the arrow points to, with the numbers of `UIPopoverArrowDirection`.
    public enum Arrow: UInt, CaseIterable, Sendable { case up = 1, down = 2, left = 4, right = 8 }

    /// A popover with no size of its own, as on Mac Catalyst 27.0.
    public static let standard = CGSize(width: 320, height: 480)
    /// How far the arrow comes out, and half its width.
    public static let arrowLength: CGFloat = 13
    public static let arrowHalfWidth: CGFloat = 13
    /// The radius of the corners, which the arrow keeps off.
    public static let cornerRadius: CGFloat = 13

    /// The content's frame, without the arrow.
    public var frame: CGRect
    /// The way the arrow points; nil for a popover that covers what it is for.
    public var arrow: Arrow?
    /// Where the arrow's tip is.
    public var tip: CGPoint

    public init(frame: CGRect, arrow: Arrow?, tip: CGPoint) {
        self.frame = frame
        self.arrow = arrow
        self.tip = tip
    }

    /// Places a popover beside a rectangle: below it (the arrow up) if it fits there, or on the first side it fits, or on
    /// the one with the most room, made smaller.
    ///
    /// - Parameters:
    ///   - permitted: the ways the arrow may point, as `UIPopoverArrowDirection` numbers them.
    ///   - overlaps: whether the popover may cover the rectangle rather than be made smaller.
    ///   - arrowLength: how far the arrow comes out, and `arrowHalfWidth` half its width.
    public static func beside(_ source: CGRect, size: CGSize, permitted: UInt, in bounds: CGRect, overlaps: Bool = false,
                              arrowLength: CGFloat = arrowLength, arrowHalfWidth: CGFloat = arrowHalfWidth) -> PopoverPlacement {
        let ways = Arrow.allCases.filter { permitted & $0.rawValue != 0 }
        func room(_ arrow: Arrow) -> CGSize {
            switch arrow {
            case .up: CGSize(width: bounds.width, height: bounds.maxY - source.maxY - arrowLength)
            case .down: CGSize(width: bounds.width, height: source.minY - bounds.minY - arrowLength)
            case .left: CGSize(width: bounds.maxX - source.maxX - arrowLength, height: bounds.height)
            case .right: CGSize(width: source.minX - bounds.minX - arrowLength, height: bounds.height)
            }
        }
        func shown(_ arrow: Arrow) -> CGSize {
            let room = room(arrow)
            return CGSize(width: max(0, min(size.width, room.width)), height: max(0, min(size.height, room.height)))
        }
        let fitting = ways.first { room($0).width >= size.width && room($0).height >= size.height }
        guard let arrow = fitting ?? (overlaps ? nil : ways.max { shown($0).width * shown($0).height < shown($1).width * shown($1).height }) else {
            let size = CGSize(width: min(size.width, bounds.width), height: min(size.height, bounds.height))
            let x = min(max(source.midX - size.width / 2, bounds.minX), bounds.maxX - size.width)
            let y = min(max(source.midY - size.height / 2, bounds.minY), bounds.maxY - size.height)
            return PopoverPlacement(frame: CGRect(x: x, y: y, width: size.width, height: size.height), arrow: nil, tip: CGPoint(x: source.midX, y: source.midY))
        }
        let size = shown(arrow)
        var frame = CGRect(x: min(max(source.midX - size.width / 2, bounds.minX), bounds.maxX - size.width),
                           y: min(max(source.midY - size.height / 2, bounds.minY), bounds.maxY - size.height), width: size.width, height: size.height)
        // The arrow keeps off the corners.
        let clear = cornerRadius + arrowHalfWidth
        func along(_ value: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat { high - low < 2 * clear ? (low + high) / 2 : min(max(value, low + clear), high - clear) }
        let tip: CGPoint
        switch arrow {
        case .up:
            frame.origin.y = source.maxY + arrowLength
            tip = CGPoint(x: along(source.midX, frame.minX, frame.maxX), y: source.maxY)
        case .down:
            frame.origin.y = source.minY - arrowLength - size.height
            tip = CGPoint(x: along(source.midX, frame.minX, frame.maxX), y: source.minY)
        case .left:
            frame.origin.x = source.maxX + arrowLength
            tip = CGPoint(x: source.maxX, y: along(source.midY, frame.minY, frame.maxY))
        case .right:
            frame.origin.x = source.minX - arrowLength - size.width
            tip = CGPoint(x: source.minX, y: along(source.midY, frame.minY, frame.maxY))
        }
        return PopoverPlacement(frame: frame, arrow: arrow, tip: tip)
    }
}
