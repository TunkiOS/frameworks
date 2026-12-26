/// Which way a page lies on its sheet.
@frozen public enum Orientation: UInt16, Sendable {
    case portrait = 1, landscape, reversePortrait, reverseLandscape

    var isSideways: Bool { self == .landscape || self == .reverseLandscape }

    /// The sheet's margins as someone reading the page sees them.
    func turned(_ margins: Edges) -> Edges {
        switch self {
        case .portrait: margins
        case .landscape:
            Edges(top: margins.right, left: margins.top, bottom: margins.left, right: margins.bottom)
        case .reversePortrait:
            Edges(top: margins.bottom, left: margins.right, bottom: margins.top, right: margins.left)
        case .reverseLandscape:
            Edges(top: margins.left, left: margins.bottom, bottom: margins.right, right: margins.top)
        }
    }
}

/// A paper with an orientation and a scale.
public struct PageFormatModel: Equatable, Sendable {
    enum Key {
        static let prefix = "com.apple.print.PageFormat.", paperPrefix = "com.apple.print.PaperInfo."
        static let scale = prefix + "PMScaling", verticalScale = prefix + "PMVerticalScaling"
        static let horizontalResolution = prefix + "PMHorizontalRes", verticalResolution = prefix + "PMVerticalRes"
        static let orientation = prefix + "PMOrientation", printer = prefix + "FormattingPrinter"
        static let adjustedPage = prefix + "PMAdjustedPageRect", adjustedPaper = prefix + "PMAdjustedPaperRect"
        static let page = paperPrefix + "PMUnadjustedPageRect", paper = paperPrefix + "PMUnadjustedPaperRect"
        static let paperID = paperPrefix + "PMPaperName", custom = paperPrefix + "PMCustomPaper"
        static let descriptionName = paperPrefix + "ppd.PMPaperName", size = paperPrefix + "PMPPDPaperDimension"
        static let paperTicket = "com.apple.print.subTicket.paper_info_ticket"
        static let translatedName = "PMPPDTranslationStringPaperName"
        static let extended = "com.apple.print.PageFormatTicket."
    }

    /// The four rectangles of a page format.
    @frozen public enum Rect: Sendable { case adjustedPage, adjustedPaper, page, paper }

    public static let ticketType = "com.apple.print.PageFormatTicket"
    static let paperTicketType = "com.apple.print.PaperInfoTicket"

    public var ticket: Ticket

    /// A page format with nothing in it.
    public init() { ticket = Ticket(type: PageFormatModel.ticketType) }

    /// A page format read from a saved record.
    public init(saved: [String: TicketValue]) { ticket = Ticket(saved: saved, type: PageFormatModel.ticketType) }

    /// A paper upright and at its own size.
    public init(paper: PaperModel) {
        self.init()
        setScale(100)
        ticket.values[Key.orientation] = .integer(1)
        ticket.values[Key.horizontalResolution] = .real(72)
        ticket.values[Key.verticalResolution] = .real(72)
        ticket.values[Key.printer] = paper.printerID.map(TicketValue.text)
        var info = Ticket(type: PageFormatModel.paperTicketType).values
        info[Key.paperID] = .text(paper.id)
        info[Key.descriptionName] = .text(paper.descriptionName ?? paper.name)
        info[Key.page] = paper.pageRect.value
        info[Key.paper] = paper.paperRect.value
        if paper.isCustom {
            info[Key.custom] = .flag(true)
        } else {
            info["PMPPDPaperCodeName"] = paper.descriptionName.map(TicketValue.text)
            info["PMTiogaPaperName"] = .text(paper.id)
            info[Key.translatedName] = .text(paper.name)
            info[Key.size] = .list([.integer(0), .integer(0), .real(paper.width), .real(paper.height)])
        }
        ticket.values[Key.paperTicket] = .record(info)
        adjust(paper)
    }

    /// What a session starts with: US Letter, for any printer.
    public static var standard: PageFormatModel {
        var paper = PaperModel.generic[0]
        paper.printerID = nil
        return PageFormatModel(paper: paper)
    }

    private var paperInfo: [String: TicketValue]? {
        guard case .record(let info)? = ticket.values[Key.paperTicket] else { return nil }
        return info
    }

    /// The paper, if the format has one.
    public var paper: PaperModel? {
        guard let info = paperInfo, let page = Edges(info[Key.page]), let sheet = Edges(info[Key.paper]) else { return nil }
        func text(_ key: String) -> String? {
            if case .text(let value)? = info[key] { value } else { nil }
        }
        let isCustom = info[Key.custom] == .flag(true), descriptionName = text(Key.descriptionName)
        return PaperModel(
            id: text(Key.paperID) ?? "Unknown", name: text(Key.translatedName) ?? descriptionName ?? "Unknown",
            descriptionName: isCustom ? nil : descriptionName, width: sheet.right - sheet.left,
            height: sheet.bottom - sheet.top,
            margins: Edges(
                top: -sheet.top, left: -sheet.left, bottom: sheet.bottom - page.bottom, right: sheet.right - page.right),
            printerID: printerID, isCustom: isCustom)
    }

    public var printerID: String? {
        if case .text(let id)? = ticket.values[Key.printer] { id } else { nil }
    }

    // MARK: Scale and orientation

    /// The scale in percent.
    public func scale() throws(PrintStatus) -> Double { try ticket.number(Key.scale) * 100 }

    /// Sets the scale, which the adjusted rectangles follow once the format is validated.
    public mutating func setScale(_ percent: Double) {
        ticket.values[Key.scale] = .real(percent / 100)
        ticket.values[Key.verticalScale] = .real(percent / 100)
    }

    public func orientation() throws(PrintStatus) -> UInt16 {
        UInt16(clamping: Int64(clamping: try ticket.number(Key.orientation)))
    }

    /// Sets the orientation, which the adjusted rectangles follow once the format is validated.
    public mutating func setOrientation(_ orientation: UInt16) throws(PrintStatus) {
        guard Orientation(rawValue: orientation) != nil else { throw .invalidParameter }
        ticket.values[Key.orientation] = .integer(Int64(orientation))
    }

    // MARK: Rectangles

    public func rect(_ rect: Rect) throws(PrintStatus) -> Edges {
        guard let info = paperInfo else { throw .subTicketNotFound }
        let key = switch rect {
        case .adjustedPage: Key.adjustedPage
        case .adjustedPaper: Key.adjustedPaper
        case .page: Key.page
        case .paper: Key.paper
        }
        guard let value = info[key] else { throw .keyNotFound }
        guard let edges = Edges(value) else { throw .invalidType }
        return edges
    }

    /// The sheet's width and height as the page is read, which its scale has no part in.
    public var sheetSize: (width: Double, height: Double)? {
        guard let paper else { return nil }
        let turned = (try? orientation()).flatMap(Orientation.init(rawValue:))?.isSideways ?? false
        return turned ? (paper.height, paper.width) : (paper.width, paper.height)
    }

    /// Works out the adjusted rectangles: the page turned, and measured in units the scale makes larger or smaller.
    private mutating func adjust(_ paper: PaperModel) {
        guard var info = paperInfo, let percent = try? scale(), percent > 0 else { return }
        let orientation = (try? orientation()).flatMap(Orientation.init(rawValue:)) ?? .portrait
        let turned = PaperModel(
            id: paper.id, name: paper.name, descriptionName: nil,
            width: orientation.isSideways ? paper.height : paper.width,
            height: orientation.isSideways ? paper.width : paper.height, margins: orientation.turned(paper.margins))
        func scaled(_ edges: Edges) -> TicketValue {
            let factor = 100 / percent
            return Edges(
                top: edges.top * factor, left: edges.left * factor, bottom: edges.bottom * factor,
                right: edges.right * factor
            ).value
        }
        info[Key.adjustedPage] = scaled(turned.pageRect)
        info[Key.adjustedPaper] = scaled(turned.paperRect)
        ticket.values[Key.paperTicket] = .record(info)
    }

    /// Brings the adjusted rectangles up to date, and says whether the format had to be replaced to be usable.
    ///
    /// QUIRK: a scale of zero or less isn't corrected by itself; the whole format goes back to the session's
    /// default. Observed on macOS 27.0 with PMSessionValidatePageFormat; pinned by "a useless scale resets the format".
    public mutating func validate() throws(PrintStatus) -> Bool {
        guard let paper else { throw .subTicketNotFound }
        if let percent = try? scale(), !(percent > 0) {
            self = .standard
            return true
        }
        adjust(paper)
        return false
    }

    // MARK: Extended data

    /// The key a program's own data is kept under: its four character code.
    private static func extendedKey(_ code: UInt32) -> String {
        Key.extended + String(String.UnicodeScalarView([24, 16, 8, 0].map { Unicode.Scalar(UInt8(truncatingIfNeeded: code >> $0)) }))
    }

    public func extendedData(_ code: UInt32) throws(PrintStatus) -> [UInt8] {
        guard case .data(let bytes)? = ticket.values[PageFormatModel.extendedKey(code)] else { throw .keyNotFound }
        return bytes
    }

    public mutating func setExtendedData(_ code: UInt32, _ bytes: [UInt8]) {
        ticket.values[PageFormatModel.extendedKey(code)] = .data(bytes)
    }
}
