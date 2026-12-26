/// Widths and places of a segmented control's segments.
///
/// A segment with a width of its own above zero keeps it. The others share
/// what is left of the control's width: equally, or in proportion to their
/// content when the control apportions by content.
public enum SegmentGeometry {
    /// The narrowest a segment is drawn.
    public static let minimumWidth = 32.0
    /// The room around a segment's content.
    public static let padding = 22.0
    /// The height a segmented control is made with.
    public static let height = 32.0

    /// The width a segment's content asks for: the content and its padding, at least the minimum.
    public static func naturalWidth(contentWidth: Double) -> Double {
        max(minimumWidth, contentWidth.rounded(.up) + padding)
    }

    /// The width that fits every segment: equal segments as wide as the widest, or each its own width when apportioning.
    /// QUIRK: equal segments are each as wide as the widest content asks for, at least 32 points; a fixed width counts as given; observed on Mac Catalyst 27.0, pinned by segmentGeometry.
    public static func fittingWidth(natural: [Double], fixed: [Double], apportions: Bool) -> Double {
        let automatic = natural.indices.filter { fixed[$0] <= 0 }
        let fixedTotal = natural.indices.filter { fixed[$0] > 0 }.reduce(0) { $0 + fixed[$1] }
        if apportions {
            return fixedTotal + automatic.reduce(0) { $0 + natural[$1] }
        }
        let widest = automatic.map { natural[$0] }.max() ?? 0
        return fixedTotal + widest * Double(automatic.count)
    }

    /// The widths of the segments in a control of a width.
    public static func widths(natural: [Double], fixed: [Double], apportions: Bool, totalWidth: Double) -> [Double] {
        let automatic = natural.indices.filter { fixed[$0] <= 0 }
        let fixedTotal = natural.indices.filter { fixed[$0] > 0 }.reduce(0) { $0 + fixed[$1] }
        let left = max(totalWidth - fixedTotal, 0)
        let naturalTotal = automatic.reduce(0) { $0 + natural[$1] }
        return natural.indices.map { index in
            if fixed[index] > 0 { return fixed[index] }
            if apportions && naturalTotal > 0 { return left * natural[index] / naturalTotal }
            return automatic.isEmpty ? 0 : left / Double(automatic.count)
        }
    }

    /// The segment under a point, given the segments' widths and the room a divider image takes between two, or nil past
    /// either end. A divider belongs to the segment before it.
    public static func segment(atX x: Double, widths: [Double], divider: Double = 0) -> Int? {
        guard x >= 0 else { return nil }
        var edge = 0.0
        for (index, width) in widths.enumerated() {
            edge += width + (index < widths.count - 1 ? divider : 0)
            if x < edge { return index }
        }
        return nil
    }

    /// Where a segment starts, given the room a divider image takes between two.
    public static func offset(of index: Int, widths: [Double], divider: Double = 0) -> Double {
        widths.prefix(index).reduce(0, +) + Double(index) * divider
    }

    /// The room every divider takes together.
    public static func dividers(_ divider: Double, count: Int) -> Double { divider * Double(max(count - 1, 0)) }

    /// The kind of a segment, as `UISegmentedControlSegment` numbers them: 1 the first, 2 between two, 3 the last and 4 the
    /// only one. Zero stands for any.
    public static func kind(of index: Int, count: Int) -> Int {
        if count == 1 { return 4 }
        return index == 0 ? 1 : index == count - 1 ? 3 : 2
    }

    /// The selected index after inserting a segment at an index.
    public static func selection(_ selected: Int, afterInsertingAt index: Int) -> Int {
        selected >= 0 && index <= selected ? selected + 1 : selected
    }

    /// The selected index after removing the segment at an index; removing the selected one clears the selection.
    public static func selection(_ selected: Int, afterRemovingAt index: Int) -> Int {
        if selected == index { return -1 }
        return selected > index ? selected - 1 : selected
    }

    /// Where an insertion or removal at an index lands among a count of segments: past the end means the end.
    /// QUIRK: inserting past the end appends, and removing past the end removes the last segment; observed on Mac Catalyst 27.0, pinned by segmentGeometry.
    public static func clamp(_ index: Int, count: Int) -> Int {
        min(max(index, 0), count)
    }
}
