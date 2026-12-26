#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation
#endif

/// The titles down the side of a table: which show and where, and which one a touch is on.
///
/// The titles are centred in the height, one line each. When they do not all fit, a dot stands for those left out
/// between two that show, and the first and last always show.
public struct SectionIndexLayout: Equatable, Sendable {
    /// A line of the index: a title, or nil for a dot.
    public struct Line: Equatable, Sendable {
        public var title: Int?
        public var y: CGFloat
    }

    public private(set) var lines: [Line] = []
    private let count: Int
    private let top: CGFloat
    private let length: CGFloat

    public init(titles count: Int, height: CGFloat, lineHeight: CGFloat) {
        self.count = count
        let fitting = lineHeight > 0 ? Int(height / lineHeight) : 0
        var shown: [Int?] = Array(0..<max(0, count))
        if count > fitting {
            // Titles and dots take turns, starting and ending with a title.
            let titles = max(1, (fitting + 1) / 2)
            shown = []
            for place in 0..<min(titles, count) {
                if place > 0 { shown.append(nil) }
                shown.append(titles == 1 ? 0 : (place * (count - 1) + (titles - 1) / 2) / (titles - 1))
            }
        }
        length = CGFloat(shown.count) * lineHeight
        top = (height - length) / 2
        for (place, title) in shown.enumerated() { lines.append(Line(title: title, y: top + CGFloat(place) * lineHeight)) }
    }

    /// The title a touch at a height is on: every title has an equal part of the length, whether it shows or not,
    /// and touches beyond the ends count for the first and last.
    public func title(at y: CGFloat) -> Int? {
        guard count > 0, length > 0 else { return nil }
        return min(count - 1, max(0, Int(((y - top) / length * CGFloat(count)).rounded(.down))))
    }
}
