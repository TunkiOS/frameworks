import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// How tall a line of text is, from the metrics of its font.
public enum LineMetrics {
    /// The height of a line of a font: the rounded ascent and descent, or a fifth more than the size (rounded down) when that is more.
    /// QUIRK: observed through the layout manager of macOS 27.0.1 for the system font at 13 and 24 points, Helvetica 12, Menlo 11, Times 16 and Courier 12, and pinned by LayoutManagerTests.
    public static func lineHeight(ascent: Double, descent: Double, size: Double) -> Double {
        max(ascent.rounded() + descent.rounded(), (size * 1.2).rounded(.down))
    }

    /// The distance from the top of a line to its baseline: the line's height less the rounded descent.
    public static func baselineOffset(lineHeight: Double, descent: Double) -> Double {
        lineHeight - descent.rounded()
    }
}

/// Where text may go in a container that has rectangles it must stay out of.
public enum LineFragmentGeometry {
    /// The piece of a proposed line rectangle that is free, and what is left of it.
    ///
    /// The rectangle is first cut to the container (an empty rectangle if its end is past the container's; one that starts over the container is moved down to its top), then every excluded rectangle that overlaps it in height takes its span away. The free piece is the first one from the left, or from the right when the text runs right to left; the remainder spans the free pieces beyond it, and is empty if there are none.
    ///
    /// QUIRK: a container with no width, or a negative one, has no end on either side, and one with no height none over or under
    /// it: the rectangle keeps its place there. Observed with `lineFragmentRect(forProposedRect:at:writingDirection:remaining:)`
    /// on macOS 27.0, pinned by TabLayoutTests and lineFragmentsWithoutAnEnd.
    public static func fragment(proposed: CGRect, container: CGSize, exclusions: [CGRect], rightToLeft: Bool = false) -> (fragment: CGRect, remaining: CGRect) {
        let top = container.height > 0 ? max(proposed.minY, 0) : proposed.minY
        guard container.height <= 0 || top + proposed.height <= container.height, proposed.height >= 0 else { return (.zero, .zero) }
        let left = container.width > 0 ? max(proposed.minX, 0) : proposed.minX
        let right = container.width > 0 ? min(proposed.maxX, container.width) : proposed.maxX
        guard right > left else { return (.zero, .zero) }
        // The free spans of the rectangle's width, from the left.
        var spans: [(CGFloat, CGFloat)] = [(left, right)]
        for blocked in exclusions where blocked.maxY > top && blocked.minY < top + proposed.height {
            var next: [(CGFloat, CGFloat)] = []
            for (a, b) in spans {
                if blocked.maxX <= a || blocked.minX >= b { next.append((a, b)); continue }
                if blocked.minX > a { next.append((a, blocked.minX)) }
                if blocked.maxX < b { next.append((blocked.maxX, b)) }
            }
            spans = next
        }
        guard let first = rightToLeft ? spans.last : spans.first else { return (.zero, .zero) }
        let fragment = CGRect(x: first.0, y: top, width: first.1 - first.0, height: proposed.height)
        let rest = rightToLeft ? Array(spans.dropLast()) : Array(spans.dropFirst())
        guard let begin = rest.first, let end = rest.last else { return (fragment, .zero) }
        return (fragment, CGRect(x: begin.0, y: top, width: end.1 - begin.0, height: proposed.height))
    }
}
