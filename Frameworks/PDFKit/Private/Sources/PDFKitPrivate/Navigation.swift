/// The pages that a person came from, to go back to.
public struct PageHistory: Equatable, Sendable {
    public private(set) var back: [Int] = [], forward: [Int] = []
    public init() {}

    /// Remembers the page that is left for another one.
    public mutating func leave(_ page: Int) {
        back.append(page)
        forward = []
    }
    /// The page to go back to from another one.
    public mutating func goBack(from page: Int) -> Int? {
        guard let last = back.popLast() else { return nil }
        forward.append(page)
        return last
    }
    public mutating func goForward(from page: Int) -> Int? {
        guard let last = forward.popLast() else { return nil }
        back.append(page)
        return last
    }
}

/// The first page of the row that comes before or after the one of the current page.
public enum PageStep {
    public static func page(from page: Int, by step: Int, count: Int, options: PageLayoutOptions) -> Int? {
        let rows = PageLayout.rows(count: count, options: options)
        guard let row = rows.firstIndex(where: { $0.contains(page) }), rows.indices.contains(row + step) else { return nil }
        return rows[row + step].first
    }
}

/// The scale of a view.
public enum ZoomScale {
    /// QUIRK: a step in or out changes the scale by this, about the fourth root of 2, so that four steps double it. Observed on
    /// macOS 27.0, and pinned by the public tests ("zooming").
    public static let step = 1.1892

    /// A scale within limits, or nil for what isn't one.
    public static func limited(_ scale: Double, from least: Double, to most: Double) -> Double? {
        scale.isFinite && scale > 0 ? max(least, min(scale, most)) : nil
    }
}
