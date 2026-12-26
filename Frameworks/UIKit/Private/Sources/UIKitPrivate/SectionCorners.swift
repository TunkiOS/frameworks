#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation
#endif

/// Which corners a row of an inset grouped section rounds, and how far.
///
/// QUIRK: the section's first row is rounded at the top and its last at the bottom, with a circle's arc of 26 points or
/// half the row, whichever is less, even where the other end of the row is square. Observed on Mac Catalyst 27.0 by
/// drawing the cells of tables and list collection views into bitmaps, pinned by `SectionCornersTests` and
/// runInsetGroupedCornerTests.
public struct SectionCorners: Equatable, Sendable {
    /// Whether the upper corners are round.
    public var top: Bool
    /// Whether the lower corners are round.
    public var bottom: Bool

    /// The corners of a row among the rows of its section.
    public init(row: Int, rows: Int) {
        top = row == 0
        bottom = row == rows - 1
    }

    /// The radius of a row's rounded corners in a tall enough row.
    public static let radius: CGFloat = 26

    /// The radius of the rounded corners of a row of a size.
    public static func radius(width: CGFloat, height: CGFloat) -> CGFloat {
        max(0, min(radius, min(width, height) / 2))
    }
}
