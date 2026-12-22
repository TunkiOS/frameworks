// The theme's tracks: scroll bars, sliders and progress bars. Where their
// parts are, which part a point is in, and how a thumb's position maps to a
// value.
//
// The rules were recorded by calling the system's HIToolbox through its
// public functions on macOS 27.0.1 (arm64), with tracks of several lengths,
// ranges and values, and are pinned by ThemeTrackTests and the
// ThemeTracksABI fixture. Positions are measured along the track: across
// the screen for a horizontal one, down it for a vertical one.

/// A track as HIThemeTrackDrawInfo describes it.
public struct ThemeTrack: Hashable, Sendable {
    public var kind: UInt16
    public var bounds: ThemeRect
    public var minimum: Int32
    public var maximum: Int32
    public var value: Int32
    public var attributes: UInt16
    /// A scroll bar's: how much of the range shows at once.
    public var viewSize: Int32
    /// A slider's ThemeThumbDirection.
    public var thumbDirection: UInt8

    public init(kind: UInt16, bounds: ThemeRect, minimum: Int32 = 0, maximum: Int32 = 0, value: Int32 = 0,
                attributes: UInt16 = 0, viewSize: Int32 = 0, thumbDirection: UInt8 = 0) {
        self.kind = kind
        self.bounds = bounds
        self.minimum = minimum
        self.maximum = maximum
        self.value = value
        self.attributes = attributes
        self.viewSize = viewSize
        self.thumbDirection = thumbDirection
    }

    public var isHorizontal: Bool { attributes & 1 != 0 }
    var isReversed: Bool { attributes & 2 != 0 }
    var showsThumb: Bool { attributes & 4 != 0 }
    var hasNoArrows: Bool { attributes & 16 != 0 }
    var isScrollBar: Bool { kind == 0 || kind == 1 }

    var range: Double { Double(maximum) - Double(minimum) }

    /// How far along its range the value is, from 0 to 1.
    var fraction: Double {
        guard range > 0 else { return 0 }
        return min(max((Double(value) - Double(minimum)) / range, 0), 1)
    }

    /// The bounds turned so that "along" is x.
    var along: ThemeRect { isHorizontal ? bounds : bounds.transposed }
}

/// ControlPartCode numbers of a track's parts.
public enum ThemeTrackPart: Int16, Sendable, CaseIterable {
    case upArrow = 20, downArrow = 21, pageUp = 22, pageDown = 23
    case thumb = 129
}

// MARK: - Rules for sliders and progress bars

/// An edge along or across a track. Along a slider, a moving edge also
/// goes the value's share of the track's length less `travelInset`, to the
/// nearest point.
struct TrackEdge: Hashable, Sendable {
    var edge: ThemeEdge
    var travelInset: Double?

    init(_ constant: Double, low: Double = 0, high: Double = 0, travelInset: Double? = nil) {
        edge = ThemeEdge(constant, low: low, high: high)
        self.travelInset = travelInset
    }

    static func near(_ offset: Double) -> TrackEdge { TrackEdge(offset, low: 1) }
    static func far(_ offset: Double) -> TrackEdge { TrackEdge(offset, high: 1) }
    static func middle(_ offset: Double) -> TrackEdge { TrackEdge(offset, low: 0.5, high: 0.5) }

    func value(low: Double, high: Double, fraction: Double) -> Double {
        var value = edge.value(low: low, high: high, title: 0)
        if let travelInset { value += nearest((high - low - travelInset) * fraction) }
        return value
    }
}

/// A rectangle's four edges, in the track's terms.
struct TrackRule: Hashable, Sendable {
    var alongStart: TrackEdge
    var acrossStart: TrackEdge
    var alongEnd: TrackEdge
    var acrossEnd: TrackEdge

    init(_ alongStart: TrackEdge, _ acrossStart: TrackEdge, _ alongEnd: TrackEdge, _ acrossEnd: TrackEdge) {
        self.alongStart = alongStart
        self.acrossStart = acrossStart
        self.alongEnd = alongEnd
        self.acrossEnd = acrossEnd
    }

    /// Applied to `track.along`; the result is turned back.
    func apply(to track: ThemeTrack) -> ThemeRect {
        let source = track.along, fraction = track.fraction
        let rect = ThemeRect(minX: alongStart.value(low: source.minX, high: source.maxX, fraction: fraction),
                             minY: acrossStart.value(low: source.minY, high: source.maxY, fraction: fraction),
                             maxX: alongEnd.value(low: source.minX, high: source.maxX, fraction: fraction),
                             maxY: acrossEnd.value(low: source.minY, high: source.maxY, fraction: fraction))
        return track.isHorizontal ? rect : rect.transposed
    }
}

enum TrackPiece: Hashable, Sendable {
    case rule(TrackRule)
    /// An empty rectangle.
    case zero
    /// An empty rectangle grown by a point on the left and right.
    case emptyOutset

    func apply(to track: ThemeTrack) -> ThemeRect {
        switch self {
        case .rule(let rule): return rule.apply(to: track)
        case .zero: return .zero
        case .emptyOutset: return ThemeRect.zero.outset(1, 0)
        }
    }
}

/// A slider's page parts: from the track's start to the thumb, and from
/// the thumb to the track's end, along; across, their own edges.
struct TrackPages: Hashable, Sendable {
    var upStart: Double
    var upEnd: Double
    var downStart: Double
    var downEnd: Double
    var acrossStart: TrackEdge
    var acrossEnd: TrackEdge
}

struct TrackKey: Hashable, Sendable {
    var kind: UInt16
    var isHorizontal: Bool
    var thumb: UInt8
}

struct TrackLayout: Hashable, Sendable {
    var bounds: TrackPiece
    var drag: TrackPiece
    var thumb: TrackPiece
    var shape: TrackPiece
    var pages: TrackPages?
}

// MARK: - Answers

public extension ThemeTrack {

    /// Whether the theme knows this kind of track: scroll bars, sliders and
    /// progress, indeterminate and relevance bars, regular and small or
    /// large, and the mini slider.
    var isKnown: Bool { isScrollBar || layout != nil }

    private var key: TrackKey {
        TrackKey(kind: kind, isHorizontal: isHorizontal, thumb: isSlider ? min(thumbDirection, 2) : 0)
    }

    private var layout: TrackLayout? { Self.layouts[key] }

    private var isSlider: Bool { kind == 2 || kind == 6 || kind == 10 }

    /// HIThemeGetTrackBounds: what the track draws in, its thumb included.
    var trackBounds: ThemeRect? {
        if isScrollBar { return (hasNoArrows ? .zero : bounds).outset(1, 0) }
        return layout?.bounds.apply(to: self)
    }

    /// HIThemeGetTrackDragRect: where the thumb can be dragged. A kind there
    /// isn't still answers its bounds, a point wider each side.
    var dragRect: ThemeRect {
        if isScrollBar { return bounds }
        return layout?.drag.apply(to: self) ?? bounds.outset(1, 0)
    }

    /// HIThemeGetTrackParts: a scroll bar's five parts; other tracks have
    /// none and the call fails.
    var parts: [ThemeTrackPart]? { isScrollBar ? [.pageUp, .thumb, .pageDown, .upArrow, .downArrow] : nil }

    /// HIThemeGetTrackPartBounds. A part code that is not a part of the
    /// track answers a scroll bar's bounds, or an empty rectangle.
    func bounds(of code: Int16) -> ThemeRect {
        if isScrollBar { return scrollBarPart(code) }
        guard let layout else { return .zero }
        guard let part = ThemeTrackPart(rawValue: code) else { return otherPart(layout.bounds.apply(to: self)) }
        switch part {
        case .thumb: return layout.thumb.apply(to: self)
        case .pageUp, .pageDown:
            guard let pages = layout.pages else { return .zero }
            return page(part, pages, thumb: layout.thumb.apply(to: self))
        case .upArrow, .downArrow: return .zero
        }
    }

    /// What a slider or bar answers for a code that is none of its parts:
    /// its bounds, a point narrower at each side.
    private func otherPart(_ bounds: ThemeRect) -> ThemeRect {
        var rect = ThemeRect(minX: bounds.minX + 1, minY: bounds.minY, maxX: bounds.maxX - 1, maxY: bounds.maxY)
        // QUIRK: progress and indeterminate bars move it a point
        // down, and the horizontal mini slider loses a point at the top when
        // its thumb points nowhere and at the bottom when it points up.
        // Observed with HIThemeGetTrackPartBounds and part code 0 on macOS
        // 27.0.1, pinned by the ThemeTracksABI fixture.
        switch kind {
        case 3, 4, 7, 8:
            rect.minY += 1
            rect.maxY += 1
        case 6 where isHorizontal && thumbDirection == 0:
            rect.minY += 1
        case 6 where isHorizontal && thumbDirection == 1:
            rect.maxY -= 1
        default:
            break
        }
        return rect
    }

    private func page(_ part: ThemeTrackPart, _ pages: TrackPages, thumb: ThemeRect) -> ThemeRect {
        let source = along, thumb = isHorizontal ? thumb : thumb.transposed
        let start: Double, end: Double
        if part == .pageUp {
            start = source.minX + pages.upStart
            end = thumb.minX + pages.upEnd
        } else {
            start = thumb.maxX + pages.downStart
            end = source.maxX + pages.downEnd
        }
        // QUIRK: a page with the thumb past its far end keeps its start and
        // runs as far the other way. Observed for sliders at their minimum
        // and maximum with HIThemeGetTrackPartBounds on macOS 27.0.1, pinned
        // by sliderPagesAtTheEnds.
        let rect = ThemeRect(minX: start, minY: pages.acrossStart.value(low: source.minY, high: source.maxY, fraction: 0),
                             maxX: start + abs(end - start), maxY: pages.acrossEnd.value(low: source.minY, high: source.maxY, fraction: 0))
        return isHorizontal ? rect : rect.transposed
    }

    /// HIThemeGetTrackThumbShape: empty for a track with no thumb.
    var thumbShape: ThemeRect {
        if isScrollBar { return scrollThumb?.rect ?? .zero }
        return layout?.shape.apply(to: self) ?? .zero
    }

    /// HIThemeHitTestTrack: the part a point is in.
    func part(atX x: Double, y: Double) -> ThemeTrackPart? {
        let point = isHorizontal ? (along: x, across: y) : (along: y, across: x)
        if isSlider, let layout {
            // The thumb less its dead ends comes first, then the pages,
            // which are narrower than the track.
            let rect = layout.thumb.apply(to: self), turned = isHorizontal ? rect : rect.transposed
            let dead = Self.thumbDeadZones[key] ?? (0, 0)
            if point.along >= turned.minX + dead.start, point.along < turned.maxX - dead.end,
               point.across >= turned.minY, point.across < turned.maxY {
                return .thumb
            }
            return [ThemeTrackPart.pageUp, .pageDown].first { bounds(of: $0.rawValue).contains(x: x, y: y) }
        }
        let source = along
        guard isScrollBar, showsThumb, point.across >= source.minY, point.across < source.maxY,
              point.along >= source.minX, point.along < source.maxX else { return nil }
        if scrollThumbFillsBar { return .thumb }
        guard let hit = scrollThumb?.hit else { return nil }
        if point.along < source.minX + hit.start { return .pageUp }
        return point.along < source.minX + hit.end ? .thumb : .pageDown
    }

    /// HIThemeGetTrackThumbPositionFromOffset: where the thumb is, moved by
    /// `offset` along the track; nil when the scroll bar has no thumb.
    func thumbPosition(offset: Double) -> Double? {
        let length = along.width
        if isScrollBar {
            guard let thumb = scrollThumb else { return nil }
            return min(max(thumb.position + offset, 0), length)
        }
        // QUIRK: each kind of bar measures its own travel. An indeterminate
        // bar answers 0; a relevance bar measures its width whichever way it
        // runs; a progress bar measures two points less than its length
        // across the screen and four down it. Observed with
        // HIThemeGetTrackThumbPositionFromOffset on macOS 27.0.1, pinned by
        // barPositionsAndValues.
        let travel: Double, limit: Double
        switch kind {
        case 4, 8: return 0
        case 5: (travel, limit) = (bounds.width, bounds.width)
        case 3, 7: (travel, limit) = (length - (isHorizontal ? 4 : 2), length - 2)
        default: (travel, limit) = (length - travelInset, length - travelInset)
        }
        return min(max(nearest(travel * fraction) + offset, 0), limit)
    }

    /// HIThemeGetTrackThumbPositionFromBounds: where a thumb with these
    /// bounds is along the track.
    func thumbPosition(ofThumbStart start: Double) -> Double {
        let length = along.width
        if isScrollBar { return min(max(start - along.minX, 0), length) }
        // QUIRK: a slider's position counts from where its thumb sits at the
        // minimum (a point further back for the horizontal mini slider
        // pointing down), a bar's from 21 points into its drag rectangle.
        // Observed with HIThemeGetTrackThumbPositionFromBounds on macOS
        // 27.0.1, pinned by positionFromThumbBounds.
        if isSlider, let layout, case .rule(let rule) = layout.thumb {
            let back: Double = kind == 10 && isHorizontal && thumbDirection >= 2 ? 1 : 0
            return max(start - along.minX - rule.alongStart.edge.constant + back, 0)
        }
        let drag = isHorizontal ? dragRect.minX : dragRect.minY
        return max(start - drag - 21, 0)
    }

    /// HIThemeGetTrackLiveValue: the value for a thumb position, or nil for
    /// a position past the thumb's travel. A scroll bar with no thumb and
    /// an indeterminate bar answer their value for any position.
    func liveValue(at position: Double) -> Int32? {
        let travel: Double, scale: Double
        if isScrollBar {
            guard let thumb = scrollThumb else { return value }
            travel = thumb.travel.rounded(.down)
            scale = along.width - thumb.length.rounded(.up) - 2
        } else {
            switch kind {
            case 4, 8: return value
            case 5: (travel, scale) = (bounds.width, bounds.width - 2)
            case 3, 7: (travel, scale) = (along.width - 4, along.width - 4)
            default: (travel, scale) = (along.width - travelInset, along.width - travelInset - 2)
            }
        }
        guard position >= 0, position <= travel, scale > 0 else { return nil }
        let share = nearest(position / scale * range)
        let value = isReversed ? Double(maximum) - share : Double(minimum) + share
        return Int32(min(max(value, min(Double(minimum), Double(maximum))), max(Double(minimum), Double(maximum))))
    }

    /// What the value's share of the length is measured against for a
    /// slider or bar.
    private var travelInset: Double {
        if let layout, case .rule(let rule) = layout.thumb, let inset = rule.alongStart.travelInset { return inset }
        return 4
    }
}

// MARK: - Scroll bars

/// A scroll bar's thumb in today's theme, measured along the whole bar.
struct ScrollThumb {
    /// The thumb's length before rounding, and how far it can move.
    var length: Double
    var travel: Double
    /// Its start from the bar's, and where it answers the mouse.
    var position: Double
    var rect: ThemeRect
    var hit: (start: Double, end: Double)
}

extension ThemeTrack {

    private var isSmall: Bool { kind == 1 }

    /// The thumb's length before rounding, for a bar with a range: what
    /// shows of the whole, and no less than 18 points, or 14 when small.
    private var scrollThumbLength: Double? {
        guard range > 0 else { return nil }
        let shown = viewSize > 0 ? along.width * Double(viewSize) / (range + Double(viewSize)) : 0
        return max(shown, isSmall ? 14 : 18)
    }

    /// Whether everything shows, so that the thumb is the whole bar.
    var scrollThumbFillsBar: Bool { scrollThumbLength.map { $0.rounded(.up) >= along.width } ?? false }

    /// The thumb as the shape, hit testing and positions see it: the whole
    /// bar is its track, with no room kept for arrows. Nil when the bar has
    /// no range or shows everything.
    var scrollThumb: ScrollThumb? {
        let length = along.width
        guard let thumb = scrollThumbLength, thumb.rounded(.up) < length else { return nil }
        let travel = length - thumb, whole = thumb.rounded(.up), room = length - whole
        let offset = nearest(room * fraction)
        let position = isReversed ? length - offset : offset
        // QUIRK: the shape, the hit test and the position each place the
        // thumb their own way. The shape keeps a point clear of the far end
        // and, right to left, is measured back from the end and held between
        // one thumb length from either end; the hit test takes a thumb of
        // the rounded shown length, at least 20 points (16 when small).
        // Observed with HIThemeGetTrackThumbShape and HIThemeHitTestTrack on
        // macOS 27.0.1, pinned by scrollBarThumbPlacement.
        let start = isReversed
            ? min(max(length - (fraction * room).rounded(.down) - 1, whole), room)
            : nearest((room - 1) * fraction)
        let shown = viewSize > 0 ? length * Double(viewSize) / (range + Double(viewSize)) : 0
        let hitLength = max(nearest(shown), isSmall ? 16 : 20)
        let hitStart = nearest((length - hitLength) * (isReversed ? 1 - fraction : fraction))
        let along = self.along
        var rect = ThemeRect(minX: along.minX + start, minY: along.minY, maxX: along.minX + start + whole, maxY: along.maxY)
        if !isHorizontal { rect = rect.transposed }
        return ScrollThumb(length: thumb, travel: travel, position: position, rect: rect, hit: (hitStart, hitStart + hitLength))
    }

    /// The parts as HIThemeGetTrackPartBounds places them: the arrows at
    /// the end, and the thumb between the pages in what is left.
    func scrollBarPart(_ code: Int16) -> ThemeRect {
        guard !hasNoArrows, range > 0 || ThemeTrackPart(rawValue: code) == nil else { return .zero }
        guard let part = ThemeTrackPart(rawValue: code) else { return bounds }
        let box = along
        let downArrow: Double = isSmall ? 13 : isHorizontal ? 17 : 16
        let arrows: Double = isSmall ? 34 : 44
        func turned(_ start: Double, _ end: Double) -> ThemeRect {
            let rect = ThemeRect(minX: start, minY: box.minY, maxX: end, maxY: box.maxY)
            return isHorizontal ? rect : rect.transposed
        }
        switch part {
        case .upArrow: return turned(box.maxX - arrows, box.maxX - downArrow)
        case .downArrow: return turned(box.maxX - downArrow, box.maxX)
        default: break
        }
        // The thumb moves from 4 points in to the arrows, less a gap.
        let trackStart = box.minX + 4
        let trackEnd = box.maxX - (isSmall ? (isHorizontal ? 24 : 23) : 30)
        let trackLength = trackEnd - trackStart
        let smallest: Double = isSmall ? 20 : 26
        var thumbLength = smallest
        if viewSize > 0, range + Double(viewSize) > 0 {
            thumbLength = max((trackLength * Double(viewSize) / (range + Double(viewSize))).rounded(.up), smallest)
        }
        guard showsThumb, range > 0, trackLength >= thumbLength else { return .zero }
        // Right to left, the thumb is placed from the far end, so a half
        // point rounds toward the start.
        let travel = trackLength - thumbLength, offset = nearest(travel * fraction)
        let thumbStart = trackStart + (isReversed ? travel - offset : offset)
        switch part {
        case .pageUp: return turned(trackStart, thumbStart)
        case .pageDown: return turned(thumbStart + thumbLength, trackEnd)
        default: return turned(thumbStart, thumbStart + thumbLength)
        }
    }
}

// MARK: - Tables

extension ThemeTrack {
    // QUIRK: a slider's thumb does not answer the mouse at its ends; how
    // many points each end loses depends on the slider and its thumb.
    // Observed with HIThemeHitTestTrack on macOS 27.0.1, pinned by
    // sliderThumbDeadZones.
    static let thumbDeadZones: [TrackKey: (start: Double, end: Double)] = [
        TrackKey(kind: 2, isHorizontal: false, thumb: 0): (2, 3),
        TrackKey(kind: 2, isHorizontal: false, thumb: 1): (2, 2),
        TrackKey(kind: 2, isHorizontal: false, thumb: 2): (2, 2),
        TrackKey(kind: 2, isHorizontal: true, thumb: 0): (3, 3),
        TrackKey(kind: 2, isHorizontal: true, thumb: 1): (2, 2),
        TrackKey(kind: 2, isHorizontal: true, thumb: 2): (2, 2),
        TrackKey(kind: 6, isHorizontal: false, thumb: 0): (1, 2),
        TrackKey(kind: 6, isHorizontal: false, thumb: 1): (0, 2),
        TrackKey(kind: 6, isHorizontal: false, thumb: 2): (0, 2),
        TrackKey(kind: 6, isHorizontal: true, thumb: 0): (2, 2),
        TrackKey(kind: 6, isHorizontal: true, thumb: 1): (1, 1),
        TrackKey(kind: 6, isHorizontal: true, thumb: 2): (1, 1),
        TrackKey(kind: 10, isHorizontal: false, thumb: 0): (0, 0),
        TrackKey(kind: 10, isHorizontal: false, thumb: 1): (4, 5),
        TrackKey(kind: 10, isHorizontal: false, thumb: 2): (0, 1),
        TrackKey(kind: 10, isHorizontal: true, thumb: 0): (1, 1),
        TrackKey(kind: 10, isHorizontal: true, thumb: 1): (1, 1),
        TrackKey(kind: 10, isHorizontal: true, thumb: 2): (1, 1),
    ]

    // QUIRK: the mini slider pointing down measures a point wider at its
    // maximum than this table says. Observed with HIThemeGetTrackBounds on
    // macOS 27.0.1.
    static let layouts: [TrackKey: TrackLayout] = [
        TrackKey(kind: 2, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-12), .far(3), .middle(11))),
            drag: .rule(TrackRule(.near(-2), .middle(-5), .far(3), .middle(4))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 16), .middle(-11), TrackEdge(19, low: 1, travelInset: 16), .middle(10))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 16), .middle(-12), TrackEdge(19, low: 1, travelInset: 16), .middle(11))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-4), acrossEnd: .middle(3))),
        TrackKey(kind: 2, isHorizontal: false, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-16), .far(3), .middle(12))),
            drag: .rule(TrackRule(.near(-2), .middle(-2), .far(3), .middle(7))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-11), TrackEdge(18, low: 1, travelInset: 15), .middle(11))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-12), TrackEdge(18, low: 1, travelInset: 15), .middle(12))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-1), acrossEnd: .middle(6))),
        TrackKey(kind: 2, isHorizontal: false, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-12), .far(3), .middle(16))),
            drag: .rule(TrackRule(.near(-2), .middle(-7), .far(3), .middle(2))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-11), TrackEdge(18, low: 1, travelInset: 15), .middle(11))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-12), TrackEdge(18, low: 1, travelInset: 15), .middle(12))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-6), acrossEnd: .middle(1))),
        TrackKey(kind: 2, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-3), .middle(-10), .far(3), .middle(11))),
            drag: .rule(TrackRule(.near(-3), .middle(-4), .far(3), .middle(3))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 17), .middle(-10), TrackEdge(19, low: 1, travelInset: 17), .middle(11))),
            shape: .rule(TrackRule(TrackEdge(-3, low: 1, travelInset: 17), .middle(-10), TrackEdge(20, low: 1, travelInset: 17), .middle(11))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-4), acrossEnd: .middle(3))),
        TrackKey(kind: 2, isHorizontal: true, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(-3), .middle(-14), .far(3), .middle(12))),
            drag: .rule(TrackRule(.near(-3), .middle(0), .far(3), .middle(7))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-10), TrackEdge(17, low: 1, travelInset: 15), .middle(12))),
            shape: .rule(TrackRule(TrackEdge(-3, low: 1, travelInset: 15), .middle(-10), TrackEdge(18, low: 1, travelInset: 15), .middle(12))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(0), acrossEnd: .middle(7))),
        TrackKey(kind: 2, isHorizontal: true, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(-3), .middle(-10), .far(3), .middle(15))),
            drag: .rule(TrackRule(.near(-3), .middle(-6), .far(3), .middle(1))),
            thumb: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 15), .middle(-10), TrackEdge(17, low: 1, travelInset: 15), .middle(12))),
            shape: .rule(TrackRule(TrackEdge(-3, low: 1, travelInset: 15), .middle(-10), TrackEdge(18, low: 1, travelInset: 15), .middle(12))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-6), acrossEnd: .middle(1))),
        TrackKey(kind: 3, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .near(13))),
            drag: .rule(TrackRule(.near(1), .near(0), .far(-1), .near(12))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 3, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .near(0), .far(1), .near(12))),
            drag: .rule(TrackRule(.near(0), .near(1), .far(0), .near(11))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 4, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .near(13))),
            drag: .emptyOutset,
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 4, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .near(0), .far(1), .near(12))),
            drag: .emptyOutset,
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 5, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .far(1))),
            drag: .rule(TrackRule(.near(0), .near(-1), .far(0), .far(1))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 5, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .near(0), .far(1), .far(0))),
            drag: .rule(TrackRule(.near(-1), .near(0), .far(1), .far(0))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 6, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .middle(-9), .far(2), .middle(8))),
            drag: .rule(TrackRule(.near(-1), .middle(-4), .far(2), .middle(3))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 12), .middle(-8), TrackEdge(14, low: 1, travelInset: 12), .middle(7))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 12), .middle(-9), TrackEdge(14, low: 1, travelInset: 12), .middle(8))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-3), acrossEnd: .middle(2))),
        TrackKey(kind: 6, isHorizontal: false, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .middle(-12), .far(2), .middle(8))),
            drag: .rule(TrackRule(.near(-1), .middle(-2), .far(2), .middle(5))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-8), TrackEdge(13, low: 1, travelInset: 11), .middle(7))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-9), TrackEdge(13, low: 1, travelInset: 11), .middle(8))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-1), acrossEnd: .middle(4))),
        TrackKey(kind: 6, isHorizontal: false, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .middle(-8), .far(2), .middle(13))),
            drag: .rule(TrackRule(.near(-1), .middle(-4), .far(2), .middle(3))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-7), TrackEdge(13, low: 1, travelInset: 11), .middle(8))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-8), TrackEdge(13, low: 1, travelInset: 11), .middle(9))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-3), acrossEnd: .middle(2))),
        TrackKey(kind: 6, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-9), .far(2), .middle(7))),
            drag: .rule(TrackRule(.near(-2), .middle(-3), .far(2), .middle(2))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 13), .middle(-8), TrackEdge(14, low: 1, travelInset: 13), .middle(7))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 13), .middle(-8), TrackEdge(15, low: 1, travelInset: 13), .middle(7))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-3), acrossEnd: .middle(2))),
        TrackKey(kind: 6, isHorizontal: true, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-9), .far(2), .middle(10))),
            drag: .rule(TrackRule(.near(-2), .middle(1), .far(2), .middle(6))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-6), TrackEdge(12, low: 1, travelInset: 11), .middle(9))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 11), .middle(-6), TrackEdge(13, low: 1, travelInset: 11), .middle(9))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(1), acrossEnd: .middle(6))),
        TrackKey(kind: 6, isHorizontal: true, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .middle(-7), .far(2), .middle(10))),
            drag: .rule(TrackRule(.near(-2), .middle(-5), .far(2), .middle(0))),
            thumb: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .middle(-7), TrackEdge(12, low: 1, travelInset: 11), .middle(7))),
            shape: .rule(TrackRule(TrackEdge(-2, low: 1, travelInset: 11), .middle(-7), TrackEdge(13, low: 1, travelInset: 11), .middle(7))),
            pages: TrackPages(upStart: 0, upEnd: 0, downStart: 0, downEnd: 0, acrossStart: .middle(-5), acrossEnd: .middle(0))),
        TrackKey(kind: 7, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-2), .far(2), .near(20))),
            drag: .rule(TrackRule(.near(1), .near(0), .far(-1), .near(18))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 7, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .near(0), .far(2), .near(20))),
            drag: .rule(TrackRule(.near(0), .near(1), .far(0), .near(17))),
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 8, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-2), .far(2), .near(20))),
            drag: .emptyOutset,
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 8, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .near(0), .far(2), .near(20))),
            drag: .emptyOutset,
            thumb: .zero,
            shape: .emptyOutset,
            pages: nil),
        TrackKey(kind: 10, isHorizontal: false, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .near(13))),
            drag: .rule(TrackRule(.near(0), .near(3), .far(0), .near(9))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 12), .near(0), TrackEdge(11, low: 1, travelInset: 12), .near(12))),
            shape: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 12), .near(-1), TrackEdge(11, low: 1, travelInset: 12), .near(13))),
            pages: TrackPages(upStart: 0, upEnd: 1, downStart: 0, downEnd: 0, acrossStart: .near(4), acrossEnd: .near(8))),
        TrackKey(kind: 10, isHorizontal: false, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .near(18))),
            drag: .rule(TrackRule(.near(0), .near(10), .far(0), .near(16))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 11), .near(6), TrackEdge(11, low: 1, travelInset: 11), .near(17))),
            shape: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 11), .near(5), TrackEdge(11, low: 1, travelInset: 11), .near(18))),
            pages: TrackPages(upStart: 0, upEnd: 1, downStart: -1, downEnd: 0, acrossStart: .near(11), acrossEnd: .near(15))),
        TrackKey(kind: 10, isHorizontal: false, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(0), .near(-1), .far(0), .near(18))),
            drag: .rule(TrackRule(.near(0), .near(1), .far(0), .near(7))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 11), .near(0), TrackEdge(11, low: 1, travelInset: 11), .near(11))),
            shape: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 11), .near(-1), TrackEdge(11, low: 1, travelInset: 11), .near(12))),
            pages: TrackPages(upStart: 0, upEnd: 1, downStart: -1, downEnd: 0, acrossStart: .near(2), acrossEnd: .near(6))),
        TrackKey(kind: 10, isHorizontal: true, thumb: 0): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .near(0), .far(1), .near(12))),
            drag: .rule(TrackRule(.near(-1), .near(4), .far(1), .near(8))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 12), .near(0), TrackEdge(12, low: 1, travelInset: 12), .near(12))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 12), .near(0), TrackEdge(13, low: 1, travelInset: 12), .near(12))),
            pages: TrackPages(upStart: 0, upEnd: 1, downStart: 0, downEnd: 0, acrossStart: .near(4), acrossEnd: .near(8))),
        TrackKey(kind: 10, isHorizontal: true, thumb: 1): TrackLayout(
            bounds: .rule(TrackRule(.near(-1), .far(-17), .far(1), .far(0))),
            drag: .rule(TrackRule(.near(-1), .far(-6), .far(1), .far(-2))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 11), .far(-11), TrackEdge(11, low: 1, travelInset: 11), .far(0))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 11), .far(-11), TrackEdge(12, low: 1, travelInset: 11), .far(0))),
            pages: TrackPages(upStart: 0, upEnd: 1, downStart: -1, downEnd: 0, acrossStart: .far(-6), acrossEnd: .far(-2))),
        TrackKey(kind: 10, isHorizontal: true, thumb: 2): TrackLayout(
            bounds: .rule(TrackRule(.near(-2), .near(0), .far(2), .near(17))),
            drag: .rule(TrackRule(.near(-2), .near(2), .far(2), .near(6))),
            thumb: .rule(TrackRule(TrackEdge(0, low: 1, travelInset: 9), .near(0), TrackEdge(11, low: 1, travelInset: 9), .near(11))),
            shape: .rule(TrackRule(TrackEdge(-1, low: 1, travelInset: 9), .near(0), TrackEdge(12, low: 1, travelInset: 9), .near(11))),
            pages: TrackPages(upStart: -1, upEnd: 1, downStart: -1, downEnd: 1, acrossStart: .near(2), acrossEnd: .near(6))),
    ]
}
