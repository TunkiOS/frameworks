/// How a document is to be printed: copies, pages, sides, where to.
public struct SettingsModel: Equatable, Sendable {
    public enum Key {
        static let prefix = "com.apple.print.PrintSettings."
        public static let copies = prefix + "PMCopies", collate = prefix + "PMCopyCollate"
        public static let firstPage = prefix + "PMFirstPage", lastPage = prefix + "PMLastPage"
        public static let pageRange = prefix + "PMPageRange", duplex = prefix + "PMDuplexing"
        public static let destination = prefix + "PMDestinationType", file = prefix + "PMOutputFilename"
        public static let jobName = "com.apple.print.JobInfo.PMJobName"
        public static let outputType = "com.apple.print.JobInfo.PMOutputType"
        static let spoolFormat = "com.apple.print.DocumentTicket.PMSpoolFormat"
        static let resolution = "Resolution"
    }

    public static let ticketType = "com.apple.print.PrintSettingsTicket"
    /// The last page of a document printed to its end.
    public static let everyPage: UInt32 = 0x7fff_ffff

    public var ticket: Ticket

    /// Settings with nothing in them.
    public init() { ticket = Ticket(type: SettingsModel.ticketType) }

    /// Settings read from a saved record.
    public init(saved: [String: TicketValue]) { ticket = Ticket(saved: saved, type: SettingsModel.ticketType) }

    /// What a session starts with: one collated copy of every page.
    public static var standard: SettingsModel {
        var settings = SettingsModel()
        settings.setCopies(1)
        settings.setCollate(true)
        settings.ticket.values[Key.firstPage] = .integer(1)
        settings.ticket.values[Key.lastPage] = .integer(Int64(everyPage))
        settings.ticket.values[Key.pageRange] = .list([.integer(1), .integer(Int64(everyPage))])
        settings.ticket.values[Key.spoolFormat] = .text("application/pdf")
        return settings
    }

    private func count(_ key: String) throws(PrintStatus) -> UInt32 {
        UInt32(clamping: Int64(clamping: try ticket.number(key)))
    }

    public func copies() throws(PrintStatus) -> UInt32 { try count(Key.copies) }

    public mutating func setCopies(_ copies: UInt32) { ticket.values[Key.copies] = .integer(Int64(copies)) }

    public func collate() throws(PrintStatus) -> Bool {
        if case .flag(let value)? = ticket.values[Key.collate] { return value }
        return try ticket.number(Key.collate) != 0
    }

    public mutating func setCollate(_ collate: Bool) { ticket.values[Key.collate] = .flag(collate) }

    public func duplex() throws(PrintStatus) -> UInt32 { try count(Key.duplex) }

    public mutating func setDuplex(_ mode: UInt32) { ticket.values[Key.duplex] = .integer(Int64(mode)) }

    // MARK: Pages

    public func firstPage() throws(PrintStatus) -> UInt32 { try count(Key.firstPage) }

    public func lastPage() throws(PrintStatus) -> UInt32 { try count(Key.lastPage) }

    /// The pages that may be chosen from.
    public func pageRange() throws(PrintStatus) -> ClosedRange<UInt32> {
        guard let value = ticket.values[Key.pageRange] else { throw .keyNotFound }
        guard let ends = value.numbers, ends.count == 2, ends[0] <= ends[1] else { throw .invalidType }
        return UInt32(clamping: Int64(clamping: ends[0]))...UInt32(clamping: Int64(clamping: ends[1]))
    }

    /// Sets the first or last page, which has to be in the range when there is one.
    private mutating func setPage(_ page: UInt32, _ key: String) throws(PrintStatus) {
        let page = min(page, SettingsModel.everyPage)
        if let range = try? pageRange(), !range.contains(page) { throw .valueOutOfRange }
        ticket.values[key] = .integer(Int64(page))
    }

    public mutating func setFirstPage(_ page: UInt32) throws(PrintStatus) { try setPage(page, Key.firstPage) }

    public mutating func setLastPage(_ page: UInt32) throws(PrintStatus) { try setPage(page, Key.lastPage) }

    /// Sets the pages that may be chosen from, and moves the chosen ones into them.
    ///
    /// QUIRK: a last page that means "to the end" stays when the range ends earlier; any other last page, and
    /// the first page, are moved to the nearest page of the range. Observed on macOS 27.0 with
    /// PMSetPageRange; pinned by "the range moves the chosen pages".
    public mutating func setPageRange(_ first: UInt32, _ last: UInt32) throws(PrintStatus) {
        guard first <= last else { throw .valueOutOfRange }
        let range = min(first, SettingsModel.everyPage)...min(last, SettingsModel.everyPage)
        func moved(_ page: UInt32?, _ missing: UInt32) -> TicketValue {
            .integer(Int64(page.map { min(max($0, range.lowerBound), range.upperBound) } ?? missing))
        }
        ticket.values[Key.pageRange] = .list([.integer(Int64(range.lowerBound)), .integer(Int64(range.upperBound))])
        ticket.values[Key.firstPage] = moved(try? firstPage(), range.lowerBound)
        let chosen = try? lastPage()
        if chosen != SettingsModel.everyPage { ticket.values[Key.lastPage] = moved(chosen, range.upperBound) }
    }

    // MARK: Destination

    /// Where the document goes: a printer unless something else was set.
    public func destination() -> UInt16 {
        (try? count(Key.destination)).map(UInt16.init(clamping:)) ?? Destination.printer
    }

    public mutating func setDestination(_ type: UInt16, format: String?, location: String?) {
        ticket.values[Key.destination] = .integer(Int64(type))
        ticket.values[Key.outputType] = format.map(TicketValue.text)
        ticket.values[Key.file] = location.map(TicketValue.text)
    }

    /// Notes a resolution the way a printer's description names it.
    public mutating func setResolution(horizontal: Double, vertical: Double) {
        let across = Int64(clamping: horizontal), down = Int64(clamping: vertical)
        ticket.values[Key.resolution] = .text(across == down ? "\(across)dpi" : "\(across)x\(down)dpi")
    }

    /// Repairs what can't be printed, and says whether anything was.
    public mutating func validate() -> Bool {
        guard (try? copies()) == 0 else { return false }
        setCopies(1)
        return true
    }
}

/// The kinds of destination.
public enum Destination {
    public static let printer: UInt16 = 1, file: UInt16 = 2, fax: UInt16 = 3, preview: UInt16 = 4, processPDF: UInt16 = 5

    /// The document formats a destination takes, with none for a printer that names none.
    public static func formats(_ type: UInt16) throws(PrintStatus) -> [String] {
        switch type {
        case printer: return []
        case file: return ["application/pdf", "application/postscript"]
        case fax: throw .notImplemented
        case preview, processPDF: return ["application/pdf"]
        default: throw .valueOutOfRange
        }
    }
}

extension Int64 {
    /// The nearest whole number, whatever the double holds.
    init(clamping value: Double) {
        self = value.isNaN ? 0 : value >= 9.2e18 ? .max : value <= -9.2e18 ? .min : Int64(value)
    }
}
