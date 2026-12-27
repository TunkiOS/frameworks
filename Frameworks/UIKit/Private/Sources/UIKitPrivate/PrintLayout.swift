// Printing as arithmetic: the keys of a print job's dictionary, where each
// formatter's pages fall in a renderer, the rectangle a formatter draws in on
// a page, and the paper chosen for a size. Nothing here prints; there is no
// print system behind it.

import Foundation

/// The values of a print job's settings, and their dictionary form.
public struct PrintSettings: Equatable, Sendable {
    public var printerID: String?
    public var jobName: String
    public var outputType: Int
    public var orientation: Int
    public var duplex: Int

    /// The job name a job starts with.
    public static let untitled = "Untitled"

    /// A job's settings before anyone changes them: general output, portrait, printed on both sides along the
    /// long edge.
    ///
    /// QUIRK: a new job is named "Untitled", not after the application, and prints on both sides along the long
    /// edge; observed by reading `UIPrintInfo.printInfo()` on Mac Catalyst 27.0, pinned by
    /// `printSettingsDefaults`.
    public init(printerID: String? = nil, jobName: String = PrintSettings.untitled, outputType: Int = 0,
                orientation: Int = 0, duplex: Int = 1) {
        self.printerID = printerID
        self.jobName = jobName
        self.outputType = outputType
        self.orientation = orientation
        self.duplex = duplex
    }

    public enum Key {
        public static let printerID = "UIPrintInfoPrinterIDKey"
        public static let jobName = "UIPrintInfoJobNameKey"
        public static let outputType = "UIPrintInfoOutputTypeKey"
        public static let orientation = "UIPrintInfoOrientationKey"
        public static let duplex = "UIPrintInfoDuplexKey"
        public static let pagesAcross = "UIPrintInfoNUpRowsColumnsKey"
        public static let copies = "UIPrintInfoCopiesKey"
    }

    /// What an archived setting is.
    public enum ArchivedType: Sendable { case text, number }

    /// The settings an archive is read for.
    public static let archivedKeys: [(key: String, type: ArchivedType)] = [
        (Key.printerID, .text), (Key.jobName, .text), (Key.outputType, .number), (Key.orientation, .number), (Key.duplex, .number),
    ]

    /// The settings as a dictionary. A setting still at its default value is left out, but for the job name and
    /// the one-up page layout.
    ///
    /// QUIRK: the dictionary always has the job name and a `[1, 1]` page layout, and the other keys only once
    /// they differ from the defaults; observed by reading `dictionaryRepresentation` on Mac Catalyst 27.0,
    /// pinned by `printSettingsDictionary`.
    public var dictionary: [String: Any] {
        var result: [String: Any] = [Key.jobName: jobName, Key.pagesAcross: [1, 1]]
        if let printerID { result[Key.printerID] = printerID }
        if outputType != 0 { result[Key.outputType] = outputType }
        if orientation != 0 { result[Key.orientation] = orientation }
        if duplex != 1 { result[Key.duplex] = duplex }
        return result
    }

    /// Settings read back from a dictionary; keys that are missing or of the wrong type keep their defaults.
    public init(dictionary: [String: Any]?) {
        self.init()
        guard let dictionary else { return }
        if let value = dictionary[Key.printerID] as? String { printerID = value }
        if let value = dictionary[Key.jobName] as? String { jobName = value }
        if let value = (dictionary[Key.outputType] as? NSNumber)?.intValue { outputType = value }
        if let value = (dictionary[Key.orientation] as? NSNumber)?.intValue { orientation = value }
        if let value = (dictionary[Key.duplex] as? NSNumber)?.intValue { duplex = value }
    }
}

/// Where formatters' pages fall in a page renderer, and the rectangles they draw in.
public enum PrintPages {
    /// The page count of a renderer whose formatters start at these pages and run for these counts: the end of
    /// the one that ends last, or zero with none.
    ///
    /// QUIRK: a formatter with no pages still counts up to its first page; observed by adding an empty formatter
    /// at page 3 on Mac Catalyst 27.0 (the renderer then has 3 pages), pinned by `printPageCounts`.
    public static func numberOfPages(_ formatters: [(start: Int, count: Int)]) -> Int {
        formatters.map { $0.start + $0.count }.max() ?? 0
    }

    /// Whether a formatter starting at a page with a number of pages draws on another page.
    public static func covers(start: Int, count: Int, page: Int) -> Bool {
        page >= start && page < start + count
    }

    /// The area of a page content goes in: the printable area less the header and footer, and inside the
    /// formatter's insets from the edges of the paper.
    public static func contentRect(paper: CGRect, printable: CGRect, header: CGFloat, footer: CGFloat,
                                   insets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat)) -> CGRect {
        let headed = CGRect(x: printable.minX, y: printable.minY + header,
                            width: printable.width, height: max(0, printable.height - header - footer))
        let inset = CGRect(x: paper.minX + insets.left, y: paper.minY + insets.top,
                           width: paper.width - insets.left - insets.right,
                           height: paper.height - insets.top - insets.bottom)
        guard insets != (0, 0, 0, 0) else { return headed }
        let both = headed.intersection(inset)
        return both.isNull ? .zero : both
    }

    /// How many pages content of a height takes, when each page holds a height of it (and at most a maximum).
    public static func pageCount(contentHeight: CGFloat, pageHeight: CGFloat, maximum: CGFloat) -> Int {
        let perPage = min(pageHeight, maximum)
        guard perPage > 0, contentHeight > 0 else { return 0 }
        return Int((contentHeight / perPage).rounded(.up))
    }
}

/// The papers known here, and the choice of one for a size.
public enum PrintPaperChoice {
    /// US Letter, 8.5 by 11 inches, with the printable area the system gives it.
    ///
    /// QUIRK: with no papers to choose from, US Letter is chosen whatever the size, with a printable area 18
    /// points in from the top, left and right and about 40 from the bottom; observed by calling
    /// `bestPaperForPageSize:withPapersFromArray:` with an empty list on Mac Catalyst 27.0, pinned by
    /// `printPaperChoice`.
    public static let letter = (size: CGSize(width: 612, height: 792),
                                printable: CGRect(x: 18, y: 18, width: 576, height: 734.00314960629919))

    /// The index of the paper that suits content of a size best: the smallest one the content fits on, either
    /// way round; failing that, the largest; nil for an empty list.
    public static func best(for content: CGSize, among papers: [CGSize]) -> Int? {
        func fits(_ paper: CGSize) -> Bool {
            (content.width <= paper.width && content.height <= paper.height)
                || (content.width <= paper.height && content.height <= paper.width)
        }
        func area(_ paper: CGSize) -> CGFloat { paper.width * paper.height }
        let indices = papers.indices
        if let fit = indices.filter({ fits(papers[$0]) }).min(by: { area(papers[$0]) < area(papers[$1]) }) { return fit }
        return indices.max(by: { area(papers[$0]) < area(papers[$1]) })
    }
}
