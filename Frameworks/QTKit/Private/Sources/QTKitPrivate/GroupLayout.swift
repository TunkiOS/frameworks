/// Lays out a row of items that each have a smallest and a largest size.
public enum GroupLayout {
    public struct Item: Equatable, Sendable {
        public var minimum: MovieSize, maximum: MovieSize, isHidden: Bool
        public init(minimum: MovieSize = MovieSize(width: 0, height: 0),
                    maximum: MovieSize = MovieSize(width: .infinity, height: .infinity), isHidden: Bool = false) {
            (self.minimum, self.maximum, self.isHidden) = (minimum, maximum, isHidden)
        }
    }

    /// The smallest size that has room for everything shown: the widths together, and the
    /// tallest of the smallest heights, which is `-infinity` when nothing is shown.
    public static func minimumSize(of items: [Item]) -> MovieSize {
        items.filter { !$0.isHidden }.reduce(MovieSize(width: 0, height: -.infinity)) {
            MovieSize(width: $0.width + $1.minimum.width, height: max($0.height, $1.minimum.height))
        }
    }

    /// The largest size the items fill: the widths together, and the least of the largest heights.
    public static func maximumSize(of items: [Item]) -> MovieSize {
        items.filter { !$0.isHidden }.reduce(MovieSize(width: 0, height: .infinity)) {
            MovieSize(width: $0.width + $1.maximum.width, height: min($0.height, $1.maximum.height))
        }
    }

    /// Where each item goes, side by side from the left. Each has its smallest width, and the
    /// items that can still grow share what is left equally. One lower than the row is in its
    /// middle. A hidden item has no width.
    public static func frames(of items: [Item], in size: MovieSize) -> [MovieRect] {
        var widths = items.map { $0.isHidden ? 0 : $0.minimum.width }
        var growing = Set(items.indices.filter { !items[$0].isHidden && items[$0].maximum.width > widths[$0] })
        var left = size.width - widths.reduce(0, +)
        while left > 0, !growing.isEmpty {
            let share = left / Double(growing.count)
            // Those that reach their largest width first leave more for the others.
            let full = growing.filter { items[$0].maximum.width - widths[$0] <= share }
            guard !full.isEmpty else {
                for index in growing { widths[index] = (widths[index] + share).rounded(.down) }
                break
            }
            for index in full {
                left -= items[index].maximum.width - widths[index]
                widths[index] = items[index].maximum.width
            }
            growing.subtract(full)
        }
        var x = 0.0
        return zip(items, widths).map { item, width in
            let height = max(min(size.height, item.maximum.height), item.minimum.height)
            defer { x += width }
            return MovieRect(x: x, y: (size.height - height) / 2, width: width, height: height)
        }
    }
}
