/// The ranges a text view's selection is set to, and the one span that holds them all.
///
/// QUIRK: the ranges are kept in the order given, overlaps and all, though the documentation says they
/// are put in ascending order without overlaps; each is only cut to the text. Observed by setting
/// `UITextView.selectedRanges` on Mac Catalyst 27.0, pinned by `selectedRangesKeepTheirOrder` and
/// Tests/TextOverlayTests.swift.
public struct SelectedRanges: Equatable, Sendable {
    /// The ranges, as set.
    public let ranges: [TextSpan]
    /// From the start of the first range to the end of the last: the selection the view keeps.
    public let union: TextSpan

    /// Ranges set on text of a length. Each is cut to the text; an empty list leaves an insertion point
    /// at `selectionEnd`, the end of the selection before.
    public init(_ ranges: [TextSpan], length: Int, selectionEnd: Int) {
        let cut = ranges.map { span -> TextSpan in
            let start = min(max(span.location, 0), length)
            let end = min(max(span.end, start), length)
            return TextSpan(location: start, length: end - start)
        }
        let kept = cut.isEmpty ? [TextSpan(location: min(max(selectionEnd, 0), length), length: 0)] : cut
        let start = kept.map(\.location).min() ?? 0
        let end = kept.map(\.end).max() ?? 0
        self.ranges = kept
        union = TextSpan(location: start, length: end - start)
    }

    /// The ranges to report for a selection: these, while the selection is still their union, or else
    /// the selection alone.
    public func ranges(for selection: TextSpan) -> [TextSpan] {
        selection == union ? ranges : [selection]
    }
}
