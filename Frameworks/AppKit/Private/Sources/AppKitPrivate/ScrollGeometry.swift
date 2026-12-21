// Scrolling: a scroll view tiles a clip view (and a table's header clip
// view above it) inside its border, with its rulers over its edges and its
// scrollers over or beside its right and bottom edges. The clip
// view shows part of its document view by moving its bounds origin; wheel
// turns and scroller drags move it, kept within the document. The scroll
// view is flipped: its header sits at its top.

public enum ClipGeometry {
    /// The bounds kept within the document: no further than its far edges,
    /// and at its near edge when it is smaller. The content insets let the
    /// bounds go past the document's edges by that much; for a document that
    /// is not flipped the bottom inset is at its low y edge.
    // QUIRK: a document shorter than the clip view, and not flipped, sits at
    // the clip view's bottom (the bounds' origin stays at the document's),
    // and the insets widen the range on each side. Observed with
    // -constrainBoundsRect: on macOS 27.0.1; pinned by ScrollViewTests.
    public static func constrainBoundsRect(_ rect: ViewRect, document: ViewRect?, flipped: Bool, insets: EdgeInsets = EdgeInsets()) -> ViewRect {
        guard let document else { return rect }
        var result = rect
        func clamp(_ value: Double, _ low: Double, _ high: Double) -> Double { high < low ? low : min(max(value, low), high) }
        result.origin.x = clamp(rect.minX, document.minX - insets.left, document.maxX + insets.right - rect.width)
        let (low, high) = flipped ? (insets.top, insets.bottom) : (insets.bottom, insets.top)
        result.origin.y = clamp(rect.minY, document.minY - low, document.maxY + high - rect.height)
        return result
    }

    /// The bounds origin that brings `target` (in the clip view's
    /// coordinates) into view, moving as little as it can; nil when it is in
    /// view already.
    public static func originShowing(_ target: ViewRect, in bounds: ViewRect) -> ViewPoint? {
        var origin = bounds.origin
        if target.minX < bounds.minX { origin.x = target.minX } else if target.maxX > bounds.maxX { origin.x = target.maxX - bounds.width }
        if target.minY < bounds.minY { origin.y = target.minY } else if target.maxY > bounds.maxY { origin.y = target.maxY - bounds.height }
        return origin == bounds.origin ? nil : origin
    }

    /// How far the bounds move for `delta` points of content movement, as a
    /// wheel's scrolling deltas or a finger move it (positive y: the content
    /// moves down, showing what is above); nil when nothing moves.
    public static func boundsDelta(for delta: ViewPoint, predominantAxis: Bool, horizontalScrolls: Bool, documentFlipped: Bool) -> ViewPoint? {
        var dx = -delta.x, dy = -delta.y
        if predominantAxis { if abs(dx) > abs(dy) { dy = 0 } else { dx = 0 } }
        if !horizontalScrolls { dx = 0 }
        if !documentFlipped { dy = -dy }
        guard dx != 0 || dy != 0 else { return nil }
        return ViewPoint(x: dx, y: dy)
    }

    /// The bounds that show the document at a new magnification, from
    /// `bounds` at the old one: the frame's size shrunk by it, about `point`,
    /// which stays where it was in the view.
    public static func magnifiedBounds(_ bounds: ViewRect, frameSize: ViewSize, from old: Double, to new: Double, about point: ViewPoint) -> ViewRect {
        let size = ViewSize(width: frameSize.width / new, height: frameSize.height / new)
        let kept = old / new
        return ViewRect(x: point.x - (point.x - bounds.minX) * kept, y: point.y - (point.y - bounds.minY) * kept, width: size.width, height: size.height)
    }

    /// The magnification at which `rect` fills a view of `frameSize`.
    public static func magnification(fitting rect: ViewSize, in frameSize: ViewSize) -> Double {
        guard rect.width > 0, rect.height > 0 else { return 1 }
        return min(frameSize.width / rect.width, frameSize.height / rect.height)
    }
}

/// A scroller's parts, as `NSScrollerPart` numbers them.
public enum ScrollerPartCode: Int {
    case none = 0, decrementPage, knob, incrementPage, decrementLine, incrementLine, knobSlot
}

/// A scroller's knob in its slot: as proportionally long as the part of the
/// document shown, as far along as the document is scrolled.
public struct ScrollerKnob {
    public var bounds: ViewRect
    /// How much of the document shows, 0 to 1.
    public var proportion: Double
    /// How far it is scrolled, 0 to 1.
    public var value: Double

    public init(bounds: ViewRect, proportion: Double, value: Double) {
        (self.bounds, self.proportion, self.value) = (bounds, proportion, value)
    }

    public var vertical: Bool { bounds.height >= bounds.width }

    /// The shortest a knob gets.
    public static let minimumKnobLength: Double = 20

    // QUIRK: the slot is inset by 1 point on the near side and 3 on the far
    // side across the scroller and 3 at each end along it, and the knob's
    // place in it is rounded to a half point, measured from the bottom for a
    // vertical scroller. Observed with
    // -rectForPart: on 15 by 200 and 200 by 15 scrollers on macOS 27.0.1; pinned by
    // ScrollViewTests.
    /// The track the knob moves in.
    public var slotRect: ViewRect {
        vertical ? ViewRect(x: bounds.minX + 1, y: bounds.minY + 3, width: max(0, bounds.width - 4), height: max(0, bounds.height - 6))
            : ViewRect(x: bounds.minX + 3, y: bounds.minY + 1, width: max(0, bounds.width - 6), height: max(0, bounds.height - 4))
    }

    var slotLength: Double { vertical ? slotRect.height : slotRect.width }

    var knobLength: Double { min(slotLength, max(Self.minimumKnobLength, slotLength * proportion)) }

    /// The knob's rectangle in the scroller.
    public var knobRect: ViewRect {
        let slot = slotRect
        let knob = knobLength
        // A vertical knob's place is measured from the slot's bottom.
        let travel = slotLength - knob, fraction = min(max(value, 0), 1)
        let offset = vertical ? travel - ((travel * (1 - fraction)) * 2).rounded() / 2 : ((travel * fraction) * 2).rounded() / 2
        return vertical ? ViewRect(x: slot.minX, y: slot.minY + offset, width: slot.width, height: knob)
            : ViewRect(x: slot.minX + offset, y: slot.minY, width: knob, height: slot.height)
    }

    /// A part's rectangle: the knob, the slot or the page areas either side
    /// of the knob; the line arrows have none.
    public func rect(forPart part: ScrollerPartCode) -> ViewRect {
        switch part {
        case .knob: return knobRect
        case .decrementLine, .incrementLine, .none: return .zero
        case .knobSlot: return slotRect
        case .decrementPage, .incrementPage:
            let knob = knobRect
            var page = slotRect
            if vertical {
                if part == .decrementPage { page.size.height = max(0, knob.minY - page.minY) }
                else { page.size.height = max(0, page.maxY - knob.maxY); page.origin.y = knob.maxY }
            } else {
                if part == .decrementPage { page.size.width = max(0, knob.minX - page.minX) }
                else { page.size.width = max(0, page.maxX - knob.maxX); page.origin.x = knob.maxX }
            }
            return page
        }
    }

    /// The part under a point in the scroller's coordinates.
    public func part(at point: ViewPoint) -> ScrollerPartCode {
        guard bounds.contains(point) else { return .none }
        for part: ScrollerPartCode in [.knob, .decrementPage, .incrementPage] where rect(forPart: part).contains(point) { return part }
        return .knobSlot
    }

    /// The value that puts the knob's middle at a point clicked in the slot.
    public func value(clickingAt point: ViewPoint) -> Double {
        let position = (vertical ? point.y - slotRect.minY : point.x - slotRect.minX) - knobLength / 2
        return max(0, min(1, position / max(1, slotLength - knobLength)))
    }

    /// The value after the knob is dragged `distance` points from where it
    /// was at `start`.
    public func value(from start: Double, draggedBy distance: Double) -> Double {
        max(0, min(1, start + distance / max(1, slotLength - knobLength)))
    }

    /// What a scroller shows of a document: whether there is anything to
    /// scroll, the knob's proportion and its value, along one axis.
    public static func reflect(visible length: Double, whole total: Double, offset: Double) -> (scrollable: Bool, proportion: Double, value: Double) {
        let scrollable = total > length + 0.5
        return (scrollable, total > 0 ? min(1, length / total) : 1, scrollable ? max(0, min(1, offset / (total - length))) : 0)
    }

    /// The bounds origin along one axis for a scroller's value.
    public static func origin(for value: Double, document low: Double, length total: Double, visible length: Double, reversed: Bool) -> Double {
        let range = max(0, total - length)
        return reversed ? low + range * (1 - value) : low + range * value
    }
}

/// A scroller's thickness.
public enum ScrollerWidth {
    /// `NSControlSize`: regular 0, small 1, mini 2, large 3. `NSScrollerStyle`: legacy 0, overlay 1.
    // QUIRK: regular and large scrollers are 17 points thick in either
    // style; small and mini ones 13 in the legacy style and 15 overlaid.
    // Observed with +scrollerWidthForControlSize:scrollerStyle: on macOS
    // 27.0.1; pinned by ScrollViewTests.
    public static func width(controlSize: Int, style: Int) -> Double {
        switch controlSize {
        case 1, 2: return style == 0 ? 13 : 15
        default: return 17
        }
    }
}

/// Where a scroll view puts its parts.
public struct ScrollTiling: Equatable {
    public var content = ViewRect.zero
    public var header: ViewRect?
    public var verticalRuler: ViewRect?
    public var horizontalRuler: ViewRect?
    public var verticalScroller: ViewRect?
    public var horizontalScroller: ViewRect?
    /// What the rulers add to the clip view's content insets.
    public var rulerInsets = EdgeInsets()

    /// `NSBorderType`: none 0, line 1, bezel 2, groove 3.
    public static func borderInset(_ borderType: Int) -> Double { borderType == 0 ? 0 : borderType == 3 ? 2 : 1 }

    /// What the scroll view knows when it tiles. Each scroller or ruler is
    /// given when there is one to place; `scrollerWidth` is its thickness.
    public struct Input {
        public var size: ViewSize
        public var borderType = 0
        public var legacy = false
        public var scrollerWidth: Double = 17
        /// Whether each scroller shows (and, in the legacy style, takes room).
        public var verticalScroller = false
        public var horizontalScroller = false
        public var headerHeight: Double?
        public var verticalRulerThickness: Double?
        public var horizontalRulerThickness: Double?
        public init(size: ViewSize) { self.size = size }
    }

    public init() {}

    /// The header clip view on top, the clip view inside the border, the
    /// rulers over its top and left edges; the scrollers over the clip view's right and bottom edges,
    /// or beside them in the legacy style.
    public static func tile(_ input: Input) -> ScrollTiling {
        var tiling = ScrollTiling()
        let inset = borderInset(input.borderType)
        var content = ViewRect(x: inset, y: inset, width: max(0, input.size.width - 2 * inset), height: max(0, input.size.height - 2 * inset))
        if let height = input.headerHeight {
            tiling.header = ViewRect(x: content.minX, y: content.minY, width: content.width, height: height)
            content.origin.y += height
            content.size.height = max(0, content.height - height)
        }
        // In the legacy style the scrollers take their room from the clip view.
        let width = input.scrollerWidth
        if input.legacy {
            if input.verticalScroller { content.size.width = max(0, content.width - width) }
            if input.horizontalScroller { content.size.height = max(0, content.height - width) }
        }
        // QUIRK: the rulers lie over the clip view's top and left edges, which
        // keeps its frame and has its content insets grown by their
        // thicknesses instead; the scrollers start below the horizontal ruler.
        // Observed with -tile on macOS 27.0.1; pinned by ScrollViewTests.
        tiling.content = content
        var scrollers = content
        if let thickness = input.horizontalRulerThickness {
            let height = min(content.height, thickness)
            tiling.horizontalRuler = ViewRect(x: content.minX, y: content.minY, width: content.width, height: height)
            tiling.rulerInsets.top = height
            scrollers.origin.y += height
            scrollers.size.height = max(0, scrollers.height - height)
        }
        if let thickness = input.verticalRulerThickness {
            let width = min(content.width, thickness)
            tiling.verticalRuler = ViewRect(x: content.minX, y: content.minY, width: width, height: content.height)
            tiling.rulerInsets.left = width
        }
        if input.verticalScroller {
            tiling.verticalScroller = input.legacy ? ViewRect(x: scrollers.maxX, y: scrollers.minY, width: width, height: scrollers.height)
                : ViewRect(x: scrollers.maxX - width, y: scrollers.minY, width: width, height: scrollers.height)
        }
        if input.horizontalScroller {
            tiling.horizontalScroller = input.legacy ? ViewRect(x: scrollers.minX, y: scrollers.maxY, width: scrollers.width, height: width)
                : ViewRect(x: scrollers.minX, y: scrollers.maxY - width, width: scrollers.width, height: width)
        }
        return tiling
    }

    /// The frame size around a content size, and back: the border, and in
    /// the legacy style the scrollers there are.
    public static func frameSize(content: ViewSize, horizontal: Bool, vertical: Bool, borderType: Int, scrollerWidth: Double, legacy: Bool) -> ViewSize {
        // QUIRK: a groove border counts 1 point on each side here, as the
        // others do, though the clip view sits 2 points in. Observed with
        // +frameSizeForContentSize:... on macOS 27.0.1; pinned by ScrollViewTests.
        let border: Double = borderType == 0 ? 0 : 2
        let across = legacy && vertical ? scrollerWidth : 0, along = legacy && horizontal ? scrollerWidth : 0
        return ViewSize(width: content.width + border + across, height: content.height + border + along)
    }

    public static func contentSize(frame: ViewSize, horizontal: Bool, vertical: Bool, borderType: Int, scrollerWidth: Double, legacy: Bool) -> ViewSize {
        let border: Double = borderType == 0 ? 0 : 2
        let across = legacy && vertical ? scrollerWidth : 0, along = legacy && horizontal ? scrollerWidth : 0
        return ViewSize(width: frame.width - border - across, height: frame.height - border - along)
    }
}
