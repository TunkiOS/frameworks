// Container views: a box holds a content view inside margins, with its title
// above or below it; a split view lays panes side by side or one above
// another, a divider between each, and moves a divider as it is dragged.
// Rectangles are in a box's own coordinates, which are not flipped, and in
// a split view's, which are.

/// Where a box's title sits, by NSTitlePosition's raw values.
public enum BoxTitlePlacement: Int {
    case none = 0, aboveTop, atTop, belowTop, aboveBottom, atBottom, belowBottom
}

/// A box's border, title and content rectangles.
///
/// QUIRK: the title takes a 12-point band above the border at or above the
/// top, below it at or below the bottom, and 5 points inside the border
/// otherwise; the border type does not inset the content, and a custom box
/// insets it by its border width too. Observed from -contentView's frame,
/// -borderRect and -titleRect of 200 by 100 boxes for every title position
/// and box type on macOS 27.0.1; pinned by ContainerTests.
public struct BoxLayout {
    /// The band an outside title takes.
    public static let titleBand = 12.0
    /// What a title inside the border takes.
    public static let insideTitle = 5.0
    /// The height of the title's rectangle.
    public static let titleHeight = 14.0
    /// The title's distance from the box's left edge.
    public static let titleX = 7.0
    /// What the title's rectangle adds to the width of its text.
    public static let titlePadding = 8.0

    public var size: ViewSize
    public var margins: ViewSize
    public var placement: BoxTitlePlacement
    /// The title's text width; nil when the box shows no title.
    public var titleWidth: Double?
    /// What the border takes on each side, inside the margins.
    public var borderInset: Double

    public init(size: ViewSize, margins: ViewSize, placement: BoxTitlePlacement, titleWidth: Double?, borderInset: Double = 0) {
        (self.size, self.margins, self.placement, self.titleWidth, self.borderInset) = (size, margins, placement, titleWidth, borderInset)
    }

    private var shown: BoxTitlePlacement { titleWidth == nil ? .none : placement }

    /// What the title takes at the top and at the bottom.
    public var titleSpace: (top: Double, bottom: Double) {
        switch shown {
        case .none: return (0, 0)
        case .aboveTop, .atTop: return (Self.titleBand, 0)
        case .belowTop: return (Self.insideTitle, 0)
        case .aboveBottom: return (0, Self.insideTitle)
        case .atBottom, .belowBottom: return (0, Self.titleBand)
        }
    }

    /// The content area, before it is kept from going below zero.
    public var unclampedContent: ViewRect {
        let space = titleSpace
        let horizontal = margins.width + borderInset, vertical = margins.height + borderInset
        return ViewRect(x: horizontal, y: vertical + space.bottom, width: size.width - 2 * horizontal,
                        height: size.height - 2 * vertical - space.top - space.bottom)
    }

    /// The content area.
    public var content: ViewRect {
        let rect = unclampedContent
        return ViewRect(x: rect.minX, y: rect.minY, width: max(0, rect.width), height: max(0, rect.height))
    }

    /// The rectangle the border is drawn around.
    public var border: ViewRect {
        switch shown {
        case .aboveTop, .atTop: return ViewRect(x: 0, y: 0, width: size.width, height: size.height - Self.titleBand)
        case .atBottom, .belowBottom: return ViewRect(x: 0, y: Self.titleBand, width: size.width, height: size.height - Self.titleBand)
        default: return ViewRect(x: 0, y: 0, width: size.width, height: size.height)
        }
    }

    /// The title's rectangle; empty when there is none.
    public var title: ViewRect {
        guard let titleWidth else { return .zero }
        let width = titleWidth + Self.titlePadding
        let y: Double
        switch shown {
        case .none: return .zero
        case .aboveTop, .atTop: y = size.height - Self.titleHeight
        case .belowTop: y = size.height - Self.titleBand
        case .aboveBottom: y = -2
        case .atBottom, .belowBottom: y = 0
        }
        return ViewRect(x: Self.titleX, y: y, width: width, height: Self.titleHeight)
    }

    /// The frame size that holds a content size.
    public func frameSize(content: ViewSize) -> ViewSize {
        let space = titleSpace
        return ViewSize(width: content.width + 2 * (margins.width + borderInset),
                        height: content.height + 2 * (margins.height + borderInset) + space.top + space.bottom)
    }

    /// Where the content sits inside a frame of this size: its offset from the frame's origin.
    public var contentOffset: ViewPoint { ViewPoint(x: margins.width + borderInset, y: margins.height + borderInset + titleSpace.bottom) }
}

/// Split view pane sizes along the split.
public enum SplitLayout {
    /// A length rounded to the nearest half point.
    ///
    /// QUIRK: a split view's proportional sizes land on half points: two
    /// equal panes in 200 points with a 9-point divider are 95.5 wide each.
    /// Observed with -adjustSubviews on macOS 27.0.1; pinned by ContainerTests.
    public static func half(_ value: Double) -> Double { (value * 2).rounded() / 2 }

    /// Each pane keeps its share of the split; those that the delegate says
    /// not to adjust keep their size, and the last takes what is left.
    /// Hidden panes take nothing but keep their divider.
    public static func proportional(sizes: [Double], hidden: [Bool], adjustable: [Bool], total: Double, thickness: Double) -> [Double] {
        let count = sizes.count
        guard count > 0 else { return [] }
        let visible = sizes.indices.filter { !hidden[$0] }
        let last = visible.last
        let available = total - thickness * Double(count - 1)
        let oldTotal = visible.map { sizes[$0] }.reduce(0, +)
        let fixed = visible.dropLast().filter { !adjustable[$0] }.map { sizes[$0] }.reduce(0, +)
        let scale = oldTotal - fixed > 0 ? (available - fixed) / (oldTotal - fixed) : 0
        var result = [Double](repeating: 0, count: count)
        var offset = 0.0
        for index in 0..<count {
            var size: Double
            if hidden[index] {
                size = 0
            } else if index == last {
                size = max(0, total - offset)
            } else if !adjustable[index] {
                size = sizes[index]
            } else {
                size = oldTotal > 0 ? half(sizes[index] * scale) : half(available / Double(visible.count))
            }
            size = max(0, size)
            result[index] = size
            offset += size + thickness
        }
        return result
    }

    /// The panes keep their sizes, within their limits, but the one holding
    /// least (the last of those that hold as little) takes up the difference.
    public static func prioritized(sizes: [Double], hidden: [Bool], priorities: [Float], limits: [(minimum: Double, maximum: Double)],
                                   total: Double, thickness: Double) -> [Double] {
        var result = sizes.indices.map { hidden[$0] ? 0 : min(max(sizes[$0], limits[$0].minimum), limits[$0].maximum) }
        let visible = sizes.indices.filter { !hidden[$0] }
        guard let first = visible.first else { return result }
        let available = total - thickness * Double(sizes.count - 1)
        let extra = available - result.reduce(0, +)
        var flexible = first
        var lowest = Float.greatestFiniteMagnitude
        for index in visible where priorities[index] <= lowest {
            lowest = priorities[index]
            flexible = index
        }
        result[flexible] = max(limits[flexible].minimum, result[flexible] + extra)
        return result
    }

    /// Where a divider may go between two panes running from `start` to
    /// `end`: within each pane's limits and the two panes.
    public static func position(_ proposed: Double, start: Double, end: Double, thickness: Double,
                                first: (minimum: Double, maximum: Double), second: (minimum: Double, maximum: Double)) -> Double {
        let lowest = max(start + first.minimum, end - thickness - second.maximum)
        let highest = min(start + first.maximum, end - thickness - second.minimum)
        return max(start, min(end - thickness, max(lowest, min(highest, proposed))))
    }
}
