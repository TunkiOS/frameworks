// The arrangement of a stack of views along one axis: where each view goes
// for each way of distributing the views, and what size the stack needs.
// Lengths run along the stack, thicknesses across it; positions are measured
// from the stack's top left.

/// One view in a stack, as the arrangement sees it.
public struct StackItem {
    /// The view's own length along the stack and its thickness across it.
    public var length: Double
    public var thickness: Double
    /// Whether the view has no preferred length along the stack of its own.
    public var stretchesAlong: Bool
    /// Whether a required constraint fixes the length.
    public var fixedLength: Bool
    /// How firmly the view resists being longer than it is.
    public var hugging: Float
    /// The space after the view when it differs from the stack's, if any.
    public var spacingAfter: Double?
    /// How firmly the view resists being shorter than it is.
    public var compression: Float = 750
    /// For a row aligned by first baselines, the baseline's distance from
    /// the view's top; by last baselines, from its bottom.
    public var baseline: Double?

    public init(length: Double, thickness: Double, stretchesAlong: Bool = false, fixedLength: Bool = false, hugging: Float = 250,
                spacingAfter: Double? = nil) {
        (self.length, self.thickness, self.stretchesAlong, self.fixedLength) = (length, thickness, stretchesAlong, fixedLength)
        (self.hugging, self.spacingAfter) = (hugging, spacingAfter)
    }
}

/// How a stack arranges its views.
public struct StackSettings {
    public var horizontal: Bool
    /// An `NSLayoutAttribute` raw value: top 3, bottom 4, leading 5, trailing 6, center x 9, center y 10; others fill.
    public var alignment: Int
    public var spacing: Double
    public var top = 0.0, left = 0.0, bottom = 0.0, right = 0.0
    /// `NSStackView.Distribution`: gravity areas -1, fill 0, fill equally 1, fill proportionally 2, equal spacing 3, equal centering 4.
    public var distribution: Int
    /// The pixel size to round edges to, as a fraction of a point.
    public var pixel = 1.0

    public init(horizontal: Bool, alignment: Int, spacing: Double, distribution: Int) {
        (self.horizontal, self.alignment, self.spacing, self.distribution) = (horizontal, alignment, spacing, distribution)
    }
}

/// A rectangle measured from the stack's top left.
public struct StackFrame: Equatable {
    public var x: Double, y: Double, width: Double, height: Double
}

public enum StackLayout {
    private enum Side { case near, far, center, fill }

    private static func side(_ settings: StackSettings) -> Side {
        switch settings.alignment {
        case 3, 5, 1, 12: return .near
        case 4, 6, 2, 11: return .far
        case 9, 10: return .center
        default: return .fill
        }
    }

    // QUIRK: of the insets across the stack only the one on the near side
    // counts, and only when the views are aligned to that side. Observed by
    // laying out stacks with insets of 3, 5, 7 and 9 on each side and every
    // alignment, on macOS 27.0.1; pinned by StackViewTests.
    private static func nearInset(_ settings: StackSettings) -> Double {
        guard side(settings) == .near else { return 0 }
        return settings.horizontal ? settings.top : settings.left
    }

    private static func alongInsets(_ settings: StackSettings) -> (Double, Double) {
        settings.horizontal ? (settings.left, settings.right) : (settings.top, settings.bottom)
    }

    private static func gaps(_ items: [StackItem], _ settings: StackSettings) -> [Double] {
        items.dropLast().map { $0.spacingAfter ?? settings.spacing }
    }

    /// The size the stack needs for these items.
    public static func fittingSize(_ items: [StackItem], _ settings: StackSettings) -> (width: Double, height: Double) {
        let (start, end) = alongInsets(settings)
        let gaps = gaps(items, settings)
        var along = items.reduce(0) { $0 + $1.length } + gaps.reduce(0, +)
        if settings.distribution == 1, let longest = items.map(\.length).max() { along = longest * Double(items.count) + gaps.reduce(0, +) }
        if settings.distribution == 4, items.count > 1 {
            var step = 0.0
            for index in 1..<items.count { step = max(step, items[index - 1].length / 2 + items[index].length / 2 + gaps[index - 1]) }
            along = items[0].length / 2 + step * Double(items.count - 1) + items[items.count - 1].length / 2
        }
        along += start + end
        var across = (items.map(\.thickness).max() ?? 0) + nearInset(settings)
        if let places = baselinePlaces(items, settings) {
            across = zip(items, places).map { $1 + $0.thickness }.max() ?? 0
        }
        return settings.horizontal ? (along, across) : (across, along)
    }

    /// A row aligned by baselines puts each view where its baseline meets
    /// the lowest of them: for first baselines, the views' offsets from the
    /// top; for last baselines, from the bottom.
    ///
    /// QUIRK: first baselines line up from the top of the stack and last
    /// baselines from its bottom. Observed with three views of different
    /// heights and baselines in a 40-point-high row on macOS 27.0.1; pinned
    /// by StackGapTests.
    private static func baselinePlaces(_ items: [StackItem], _ settings: StackSettings) -> [Double]? {
        guard settings.horizontal, settings.alignment == 11 || settings.alignment == 12 else { return nil }
        let deepest = items.compactMap(\.baseline).max() ?? 0
        return items.map { deepest - ($0.baseline ?? deepest) }
    }

    /// The frames of the items in a stack of this size.
    public static func frames(_ items: [StackItem], _ settings: StackSettings, width: Double, height: Double) -> [StackFrame] {
        guard !items.isEmpty else { return [] }
        let (startInset, endInset) = alongInsets(settings)
        let length = (settings.horizontal ? width : height) - startInset - endInset
        let acrossSize = settings.horizontal ? height : width
        let gaps = gaps(items, settings)
        let gapTotal = gaps.reduce(0, +)
        var lengths = items.map(\.length)
        let natural = lengths.reduce(0, +) + gapTotal
        var spacing = gaps
        var offset = startInset

        switch settings.distribution {
        case 0:
            let extra = length - natural
            if extra > 0 {
                // The surplus goes to the views that stretch most readily: those
                // with no length of their own, else the least hugging; the first
                // of equals.
                let free = items.indices.filter { !items[$0].fixedLength }
                var flexible = free.filter { items[$0].stretchesAlong }
                if flexible.isEmpty, let lowest = free.map({ items[$0].hugging }).min() { flexible = [free.first { items[$0].hugging == lowest }!] }
                for index in flexible { lengths[index] += (extra / Double(flexible.count)).rounded(.down) }
            }
        case 1:
            var open = Array(items.indices)
            var remaining = length - gapTotal
            // A view longer than its equal share keeps its length; the rest share what remains.
            while true {
                let share = remaining / Double(max(1, open.count))
                guard let big = open.first(where: { items[$0].length > share }) else {
                    for index in open { lengths[index] = share }
                    break
                }
                lengths[big] = items[big].length
                remaining -= items[big].length
                open.removeAll { $0 == big }
                if open.isEmpty { break }
            }
        case 2:
            let total = items.reduce(0) { $0 + $1.length }
            if total > 0 { for index in items.indices { lengths[index] = (length - gapTotal) * items[index].length / total } }
        case 3:
            if items.count > 1 { let each = (length - lengths.reduce(0, +)) / Double(items.count - 1); spacing = gaps.map { _ in max(each, 0) } }
        case 4:
            if items.count > 1 {
                var step = 0.0
                for index in 1..<items.count { step = max(step, items[index - 1].length / 2 + items[index].length / 2 + gaps[index - 1]) }
                let first = lengths[0] / 2, last = lengths[items.count - 1] / 2
                step = max(step, (length - first - last) / Double(items.count - 1))
                spacing = (1..<items.count).map { step - lengths[$0 - 1] / 2 - lengths[$0] / 2 }
            }
        default: break
        }
        if (settings.distribution == 0 || settings.distribution == -1) && length < natural {
            // QUIRK: a stack too short for its views shrinks only views
            // that resist compression less than the stack holds its
            // edges, the least resistant first; the rest overflow.
            // Observed with a 150-point row of 196 points of views: at
            // the default 750 nothing shrank, at 250 the last view took
            // the whole cut, on macOS 27.0.1; pinned by StackGapTests.
            var missing = natural - length
            let yielding = items.indices.filter { !items[$0].fixedLength && items[$0].compression < 500 }
                .sorted { items[$0].compression < items[$1].compression }
            for index in yielding where missing > 0 {
                let cut = min(missing, lengths[index])
                lengths[index] -= cut
                missing -= cut
            }
        }

        func pixel(_ value: Double) -> Double { (value / settings.pixel).rounded() * settings.pixel }
        let near = nearInset(settings)
        let baselines = baselinePlaces(items, settings)
        var frames: [StackFrame] = []
        for (index, item) in items.enumerated() {
            let start = pixel(offset), end = pixel(offset + lengths[index])
            var thickness: Double, place: Double
            switch side(settings) {
            case .fill: thickness = acrossSize - near; place = near
            case .near: thickness = item.thickness; place = near
            case .far: thickness = item.thickness; place = acrossSize - item.thickness
            case .center: thickness = item.thickness; place = (acrossSize - item.thickness) / 2
            }
            if let baselines {
                thickness = item.thickness
                place = settings.alignment == 12 ? baselines[index] : acrossSize - item.thickness - baselines[index]
            }
            let across = pixel(place)
            frames.append(settings.horizontal ? StackFrame(x: start, y: across, width: end - start, height: thickness)
                          : StackFrame(x: across, y: start, width: thickness, height: end - start))
            offset += lengths[index] + (index < spacing.count ? spacing[index] : 0)
        }
        return frames
    }
}
