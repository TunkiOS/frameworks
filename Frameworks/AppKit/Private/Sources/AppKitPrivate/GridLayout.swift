// Grid views: views in rows and columns. Each column is as wide as its
// widest view (or its set width), each row as tall as its tallest, with the
// grid's spacing between them and each row's and column's padding. A cell
// places its view in that space by its x and y placement, which it inherits
// from its column or row, then the grid. Merged cells share the first
// cell's view over their rows and columns. Rows run from the top.

/// How a cell places its view across or down its area, by
/// NSGridCellPlacement's raw values.
public enum GridPlacement: Int {
    case inherited = 0, none, leading, trailing, center, fill
}

/// A row or column of a grid.
public struct GridTrack {
    /// Its set size, or nil when its views size it.
    public var size: Double?
    /// The space before and after it.
    public var padding: (before: Double, after: Double)
    public var hidden: Bool

    public init(size: Double? = nil, padding: (before: Double, after: Double) = (0, 0), hidden: Bool = false) {
        (self.size, self.padding, self.hidden) = (size, padding, hidden)
    }
}

/// A view in a grid: the cells it covers and how it is placed.
public struct GridItem {
    public var row: Int, column: Int
    public var rows: Int, columns: Int
    /// The view's own size.
    public var size: ViewSize
    public var x: GridPlacement, y: GridPlacement

    public init(row: Int, column: Int, rows: Int = 1, columns: Int = 1, size: ViewSize, x: GridPlacement, y: GridPlacement) {
        (self.row, self.column, self.rows, self.columns, self.size, self.x, self.y) = (row, column, rows, columns, size, x, y)
    }
}

public struct GridLayout {
    public var rows: [GridTrack]
    public var columns: [GridTrack]
    public var items: [GridItem]
    public var rowSpacing: Double
    public var columnSpacing: Double

    public init(rows: [GridTrack], columns: [GridTrack], items: [GridItem], rowSpacing: Double, columnSpacing: Double) {
        (self.rows, self.columns, self.items, self.rowSpacing, self.columnSpacing) = (rows, columns, items, rowSpacing, columnSpacing)
    }

    /// Whether an item is in a hidden row or column.
    public func isHidden(_ item: GridItem) -> Bool { rows[item.row].hidden || columns[item.column].hidden }

    /// Column widths and row heights, before any extra space is shared.
    /// Views in hidden rows or columns count for nothing.
    public var trackSizes: (widths: [Double], heights: [Double]) {
        var widths = columns.map { $0.hidden ? 0 : $0.size ?? 0 }
        var heights = rows.map { $0.hidden ? 0 : $0.size ?? 0 }
        for item in items where !isHidden(item) {
            if item.columns == 1, columns[item.column].size == nil { widths[item.column] = max(widths[item.column], item.size.width) }
            if item.rows == 1, rows[item.row].size == nil { heights[item.row] = max(heights[item.row], item.size.height) }
        }
        return (widths, heights)
    }

    private static func total(_ sizes: [Double], _ tracks: [GridTrack], _ spacing: Double) -> Double {
        var length = 0.0, count = 0
        for (size, track) in zip(sizes, tracks) where !track.hidden {
            length += size + track.padding.before + track.padding.after
            count += 1
        }
        return length + spacing * Double(max(0, count - 1))
    }

    /// The size that holds every row and column.
    public var fittingSize: ViewSize {
        let (widths, heights) = trackSizes
        return ViewSize(width: Self.total(widths, columns, columnSpacing), height: Self.total(heights, rows, rowSpacing))
    }

    /// Each item's frame in a grid of this size, flipped (from the top);
    /// nil for one in a hidden row or column. Width beyond the content goes
    /// to the last column its views size.
    public func frames(in size: ViewSize) -> [ViewRect?] {
        var (widths, heights) = trackSizes
        let natural = fittingSize
        if size.width > natural.width, let last = columns.indices.last(where: { !columns[$0].hidden && columns[$0].size == nil }) {
            widths[last] += size.width - natural.width
        }
        func starts(_ sizes: [Double], _ tracks: [GridTrack], _ spacing: Double) -> [Double] {
            var result: [Double] = [], position = 0.0
            for (length, track) in zip(sizes, tracks) {
                if track.hidden { result.append(position); continue }
                position += track.padding.before
                result.append(position)
                position += length + track.padding.after + spacing
            }
            return result
        }
        let xs = starts(widths, columns, columnSpacing), ys = starts(heights, rows, rowSpacing)
        return items.map { item in
            guard !isHidden(item) else { return nil }
            let lastColumn = item.column + item.columns - 1, lastRow = item.row + item.rows - 1
            let area = ViewRect(x: xs[item.column], y: ys[item.row], width: xs[lastColumn] + widths[lastColumn] - xs[item.column],
                                height: ys[lastRow] + heights[lastRow] - ys[item.row])
            let width = min(item.size.width, area.width), height = min(item.size.height, area.height)
            func place(_ placement: GridPlacement, start: Double, room: Double, length: Double) -> (Double, Double) {
                switch placement {
                case .trailing: return (start + room - length, length)
                case .center: return (start + ((room - length) / 2).rounded(), length)
                case .fill: return (start, room)
                default: return (start, length)
                }
            }
            let (x, w) = place(item.x, start: area.minX, room: area.width, length: width)
            let (y, h) = place(item.y, start: area.minY, room: area.height, length: height)
            return ViewRect(x: x, y: y, width: w, height: h)
        }
    }
}
