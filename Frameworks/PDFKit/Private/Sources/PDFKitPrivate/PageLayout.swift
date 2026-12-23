/// How pages are arranged.
@frozen public enum DisplayMode: Int, Sendable { case single, singleContinuous, twoUp, twoUpContinuous }

/// What a view shows of a document, and how.
public struct PageLayoutOptions: Equatable, Sendable {
    public var mode = DisplayMode.singleContinuous
    /// Whether single continuous pages follow each other to the right, not downwards.
    public var isHorizontal = false
    /// Whether the first of the pages that lie side by side has no neighbor, as in a book.
    public var isBook = false
    /// Whether the pages go from the right to the left.
    public var isRightToLeft = false
    /// The space around each page.
    public var top = 0.0, left = 0.0, bottom = 0.0, right = 0.0
    public init() {}
}

/// Where the pages of a document are, in points of the pages, with the first at the top.
public struct PageLayout: Sendable {
    /// The pages that are shown, with their places.
    public let frames: [(page: Int, frame: PageRect)]
    public let width, height: Double
    /// The size of each row with the space around its pages, by the index of a page in it.
    private let rowSizes: [Int: (width: Double, height: Double)]
    private let options: PageLayoutOptions

    /// The pages of each row.
    static func rows(count: Int, options: PageLayoutOptions) -> [[Int]] {
        guard options.mode.rawValue >= DisplayMode.twoUp.rawValue else { return (0..<count).map { [$0] } }
        var rows = options.isBook && count > 0 ? [[0]] : []
        for first in stride(from: rows.count, to: count, by: 2) { rows.append(Array(first..<min(first + 2, count))) }
        return rows
    }

    /// Lays out pages with the sizes that they have when they are turned. Only the row of the current page is there, unless
    /// the mode is continuous.
    public init(sizes: [(width: Double, height: Double)], current: Int, options: PageLayoutOptions) {
        self.options = options
        let isContinuous = options.mode == .singleContinuous || options.mode == .twoUpContinuous
        let isTwoUp = options.mode.rawValue >= DisplayMode.twoUp.rawValue
        var rows = Self.rows(count: sizes.count, options: options)
        if !isContinuous { rows = rows.filter { $0.contains(current) } }
        let slot = { (page: Int) in (width: sizes[page].width + options.left + options.right, height: sizes[page].height + options.top + options.bottom) }
        var found: [(page: Int, frame: PageRect)] = [], rowSizes: [Int: (width: Double, height: Double)] = [:]

        if options.mode == .singleContinuous && options.isHorizontal {
            let height = sizes.indices.map { slot($0).height }.max() ?? 0
            var x = 0.0
            for page in options.isRightToLeft ? Array(sizes.indices.reversed()) : Array(sizes.indices) {
                let size = slot(page)
                rowSizes[page] = size
                found.append((page, PageRect(x: x + options.left, y: options.bottom + (height - size.height) / 2, width: sizes[page].width, height: sizes[page].height)))
                x += size.width
            }
            (frames, width, self.height, self.rowSizes) = (found.sorted { $0.page < $1.page }, x, height, rowSizes)
            return
        }

        // QUIRK: a row that is shown alone has the space above and below it twice. Observed on macOS 27.0 through the scale that
        // fits a page into a view, and pinned by the public tests ("fitting").
        let extra = isContinuous ? 0 : options.top + options.bottom
        let widest = rows.joined().map { slot($0).width }.max() ?? 0
        let width = isTwoUp ? widest * 2 : widest
        let heights = rows.map { $0.map { slot($0).height }.max()! + extra }
        let height = heights.reduce(0, +)
        var top = height
        for (row, rowHeight) in zip(rows, heights) {
            let total = isTwoUp ? row.map { slot($0).width }.reduce(0, +) : slot(row[0]).width
            for (position, page) in row.enumerated() {
                rowSizes[page] = (total, rowHeight - extra)
                let size = slot(page), x: Double
                if isTwoUp {
                    // The two pages meet in the middle. A book begins on the far side.
                    let isSecond = position == 1 || options.isBook && page == 0
                    x = isSecond != options.isRightToLeft ? width / 2 : width / 2 - size.width
                } else {
                    x = (width - size.width) / 2
                }
                let y = top - rowHeight + (rowHeight - sizes[page].height - options.top - options.bottom) / 2 + options.bottom
                found.append((page, PageRect(x: x + options.left, y: y, width: sizes[page].width, height: sizes[page].height)))
            }
            top -= rowHeight
        }
        (frames, self.width, self.height, self.rowSizes) = (found, width, height, rowSizes)
    }

    /// The size of the row that a page is in.
    public func rowSize(of page: Int) -> (width: Double, height: Double)? { rowSizes[page] }
    /// Where a page is, if it is shown.
    public func frame(of page: Int) -> PageRect? { frames.first { $0.page == page }?.frame }

    /// The scale at which a view shows the whole row, or as much of it as it can without scrolling across.
    public func fittingScale(width viewWidth: Double, height viewHeight: Double) -> Double {
        guard width > 0, height > 0, viewWidth > 0, viewHeight > 0 else { return 1 }
        return switch options.mode {
        case .singleContinuous: options.isHorizontal ? viewHeight / height : viewWidth / width
        case .twoUpContinuous: viewWidth / width
        case .single, .twoUp: min(viewWidth / width, viewHeight / height)
        }
    }

    public func pages(in rect: PageRect) -> [Int] { frames.filter { $0.frame.shared(with: rect) > 0 }.map(\.page) }
    /// The page of which the rectangle shows the most, and of equal ones the first.
    public func mainPage(in rect: PageRect) -> Int? {
        var best: (page: Int, area: Double)?
        for (page, frame) in frames {
            let area = frame.shared(with: rect)
            if area > best?.area ?? 0 { best = (page, area) }
        }
        return best?.page
    }
    public func page(at point: (x: Double, y: Double), nearest: Bool) -> Int? {
        if let page = frames.first(where: { $0.frame.contains(point) }) { return page.page }
        return nearest ? frames.min { $0.frame.distance(to: point) < $1.frame.distance(to: point) }?.page : nil
    }
}
