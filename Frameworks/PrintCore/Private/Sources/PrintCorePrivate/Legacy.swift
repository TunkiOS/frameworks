// What the calls of the first Mac OS X releases need of page formats, print settings and Pascal strings. Later
// releases dropped those calls, so nothing here can be compared with a system that still has them.

extension PageFormatModel {
    /// The resolution a program draws at, in dots per inch across and down.
    public func resolution() throws(PrintStatus) -> (horizontal: Double, vertical: Double) {
        (try ticket.number(Key.horizontalResolution), try ticket.number(Key.verticalResolution))
    }

    /// Sets the resolution a program draws at. Neither number may be zero, less, or not a number at all.
    public mutating func setResolution(horizontal: Double, vertical: Double) throws(PrintStatus) {
        guard horizontal.isFinite, horizontal > 0, vertical.isFinite, vertical > 0 else { throw .invalidParameter }
        ticket.values[Key.horizontalResolution] = .real(horizontal)
        ticket.values[Key.verticalResolution] = .real(vertical)
    }

    /// The whole sheet as a rectangle from its own corner, whichever way the page lies on it.
    public func physicalPaper() throws(PrintStatus) -> Edges {
        let sheet = try rect(.paper)
        return Edges(top: 0, left: 0, bottom: sheet.bottom - sheet.top, right: sheet.right - sheet.left)
    }

    /// Puts the format on a sheet of another size, which counts as a paper of the program's own. The margins stay
    /// unless others are given, and the adjusted rectangles follow once the format is validated.
    public mutating func setPaperSize(width: Double, height: Double, margins: Edges? = nil) throws(PrintStatus) {
        guard let old = paper, case .record(var info)? = ticket.values[Key.paperTicket] else { throw .subTicketNotFound }
        let sized = PaperModel.custom(
            id: old.id, name: old.name, width: width, height: height, margins: margins ?? old.margins,
            printerID: old.printerID)
        info[Key.page] = sized.pageRect.value
        info[Key.paper] = sized.paperRect.value
        info[Key.custom] = .flag(true)
        ticket.values[Key.paperTicket] = .record(info)
    }

    /// Puts the format on the sheet a rectangle describes, measured from the corner of the printable part: its
    /// size is the sheet's, and how far it starts above and left of that corner are the top and left margins.
    public mutating func setPaperRect(_ sheet: Edges) throws(PrintStatus) {
        guard let old = paper else { throw .subTicketNotFound }
        var margins = old.margins
        (margins.top, margins.left) = (-sheet.top, -sheet.left)
        try setPaperSize(width: sheet.right - sheet.left, height: sheet.bottom - sheet.top, margins: margins)
    }

    /// Puts the format on a sheet whose printable part has a size as the page is read: turned and scaled as the
    /// format has it. The margins stay.
    public mutating func setAdjustedPageSize(width: Double, height: Double) throws(PrintStatus) {
        guard let old = paper else { throw .subTicketNotFound }
        let percent = (try? scale()).flatMap { $0 > 0 ? $0 : nil } ?? 100
        let sideways = (try? orientation()).flatMap(Orientation.init(rawValue:))?.isSideways ?? false
        let across = width * percent / 100, down = height * percent / 100
        let page = sideways ? (width: down, height: across) : (width: across, height: down)
        try setPaperSize(
            width: page.width + old.margins.left + old.margins.right,
            height: page.height + old.margins.top + old.margins.bottom)
    }
}

extension SettingsModel {
    /// The key a program's own data is kept under: its four character code.
    private static func extendedKey(_ code: UInt32) -> String {
        SettingsModel.ticketType + "."
            + String(String.UnicodeScalarView([24, 16, 8, 0].map { Unicode.Scalar(UInt8(truncatingIfNeeded: code >> $0)) }))
    }

    /// A program's own data, kept under a code of its choice.
    public func extendedData(_ code: UInt32) throws(PrintStatus) -> [UInt8] {
        guard case .data(let bytes)? = ticket.values[SettingsModel.extendedKey(code)] else { throw .keyNotFound }
        return bytes
    }

    /// Keeps a program's own data under a code of its choice.
    public mutating func setExtendedData(_ code: UInt32, _ bytes: [UInt8]) {
        ticket.values[SettingsModel.extendedKey(code)] = .data(bytes)
    }
}

/// Which of a printer's resolutions an old call asks for, by its four character code.
@frozen public enum ResolutionChoice: UInt32, Sendable {
    case lowest = 0x6D6E_7267, highest = 0x6D78_7267, lowestSquare = 0x6D69_6E73, highestSquare = 0x6D61_7873
    case usual = 0x6466_7472

    /// The one of a printer's resolutions that is asked for; nothing when the printer has none that fits.
    public func pick(from resolutions: [(horizontal: Double, vertical: Double)]) -> (horizontal: Double, vertical: Double)? {
        let square = resolutions.filter { $0.horizontal == $0.vertical }
        func size(_ resolution: (horizontal: Double, vertical: Double)) -> Double { resolution.horizontal * resolution.vertical }
        switch self {
        case .lowest: return resolutions.min { size($0) < size($1) }
        case .highest: return resolutions.max { size($0) < size($1) }
        case .lowestSquare: return square.min { size($0) < size($1) }
        case .highestSquare: return square.max { size($0) < size($1) }
        case .usual: return resolutions.first
        }
    }
}

/// A string with a length byte before it, in the Mac OS Roman characters that are also ASCII's; any other
/// character is written as a question mark, and read as one.
public enum PascalText {
    /// The bytes of a string, length first, cut to what the length byte can count.
    public static func bytes(_ text: String) -> [UInt8] {
        let characters = text.unicodeScalars.prefix(255).map { $0.isASCII ? UInt8($0.value) : UInt8(ascii: "?") }
        return [UInt8(characters.count)] + characters
    }

    /// The string that bytes with a length before them spell, as far as the bytes go.
    public static func text(_ bytes: [UInt8]) -> String {
        guard let length = bytes.first else { return "" }
        return String(String.UnicodeScalarView(
            bytes.dropFirst().prefix(Int(length)).map { $0 < 0x80 ? Unicode.Scalar($0) : "?" }))
    }
}
