// How wide text may be before its lines are hard to follow, and the insets that keep it there.

/// The widest text that is easy to read.
///
/// QUIRK: 920 points, in views wider than 1008 alone: one of 1008 points keeps its text as wide as its margins allow. Observed
/// on Mac Catalyst 27.0 with views of 300 to 2500 points, pinned by `ReadableWidthTests` and runReadableGuideTests.
public struct ReadableWidth: Equatable, Sendable {
    /// The widest the text may be.
    public var width: Double
    /// The widest view whose text is not narrowed.
    public var unlimited: Double

    /// The widths for a size of the body font, in proportion to those of its usual size.
    public init(bodySize: Double = 17) {
        (width, unlimited) = (920 * bodySize / 17, 1008 * bodySize / 17)
    }

    /// The insets of the readable part of a view of a width, which is in the middle of its margins.
    ///
    /// QUIRK: it is as wide as what the margins and a readable width in the middle of the view have in common, so that margins
    /// of two sizes make it narrower than it could be; observed on Mac Catalyst 27.0 with margins of 0 to 300 points, pinned
    /// by `ReadableWidthTests` and runReadableGuideTests.
    public func insets(margins: LayoutInsets, width whole: Double) -> LayoutInsets {
        guard whole > unlimited else { return margins }
        let side = (whole - width) / 2, room = whole - margins.left - margins.right
        let common = whole - max(margins.left, side) - max(margins.right, side)
        let extra = max(0, (room - max(0, common)) / 2)
        return LayoutInsets(top: margins.top, left: margins.left + extra, bottom: margins.bottom, right: margins.right + extra)
    }

    /// The margin at each side that brings rows in a width to the readable one, or nil where they are not narrowed.
    public func sideMargin(width whole: Double) -> Double? { whole > unlimited ? (whole - width) / 2 : nil }
}
