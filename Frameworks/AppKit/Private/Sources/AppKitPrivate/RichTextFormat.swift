/// Rich Text Format, read and written as the published specification
/// describes it: groups in braces, control words with optional numeric
/// parameters, control symbols, and plain text. The model is neutral: runs of
/// text with the character and paragraph settings the format carries, and
/// the document settings of the header. The text kit turns it into an
/// attributed string and back.

/// A color as red, green and blue fractions.
public struct RichTextColor: Hashable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public init(red: Double, green: Double, blue: Double) {
        self.red = red; self.green = green; self.blue = blue
    }
    /// The color from components of 0 to 255.
    public init(red255: Int, green255: Int, blue255: Int) {
        self.init(red: Double(red255) / 255, green: Double(green255) / 255, blue: Double(blue255) / 255)
    }
    var byteComponents: (Int, Int, Int) {
        func byte(_ v: Double) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return (byte(red), byte(green), byte(blue))
    }
}

/// How the lines of a paragraph sit between the margins.
public enum RichTextAlignment: Int, Sendable {
    case left, right, center, justified, natural
}

/// The settings of a paragraph, in points.
public struct RichTextParagraph: Equatable, Sendable {
    public var alignment = RichTextAlignment.natural
    public var firstLineHeadIndent = 0.0
    public var headIndent = 0.0
    public var tailIndent = 0.0
    public var spacingBefore = 0.0
    public var spacingAfter = 0.0
    public var lineSpacing = 0.0
    public var minimumLineHeight = 0.0
    public var maximumLineHeight = 0.0
    public var lineHeightMultiple = 0.0
    /// The positions of the tab stops, and whether each is left (0), center (1), right (2) or decimal (3).
    public var tabStops: [(location: Double, kind: Int)] = []
    /// Whether the text runs right to left.
    public var rightToLeft: Bool? = nil
    public init() {}
    public static func == (a: RichTextParagraph, b: RichTextParagraph) -> Bool {
        a.alignment == b.alignment && a.firstLineHeadIndent == b.firstLineHeadIndent && a.headIndent == b.headIndent
            && a.tailIndent == b.tailIndent && a.spacingBefore == b.spacingBefore && a.spacingAfter == b.spacingAfter
            && a.lineSpacing == b.lineSpacing && a.minimumLineHeight == b.minimumLineHeight && a.maximumLineHeight == b.maximumLineHeight
            && a.lineHeightMultiple == b.lineHeightMultiple && a.rightToLeft == b.rightToLeft
            && a.tabStops.map { $0.location } == b.tabStops.map { $0.location } && a.tabStops.map { $0.kind } == b.tabStops.map { $0.kind }
    }
}

/// The settings of a run of characters.
public struct RichTextStyle: Equatable, Sendable {
    /// The font's name as the font table gives it: a PostScript or a family name.
    public var fontName = "Helvetica"
    /// The size in points.
    public var size = 12.0
    public var bold = false
    public var italic = false
    /// 0 none, 1 single, 2 thick, 9 double.
    public var underline = 0
    public var strikethrough = 0
    public var foreground: RichTextColor? = nil
    public var background: RichTextColor? = nil
    /// The distance the baseline is raised, in points.
    public var baselineOffset = 0.0
    /// 1 for superscript, -1 for subscript.
    public var superscript = 0
    /// Extra space between characters, in points.
    public var kern = 0.0
    public var link: String? = nil
    /// The file name of an attachment that takes this character's place.
    public var attachment: String? = nil
    public var shadow = false
    public var outline = false
    public var paragraph = RichTextParagraph()
    public init() {}
}

/// A run of text in one style.
public struct RichTextRun: Equatable, Sendable {
    public var text: String
    public var style: RichTextStyle
    public init(text: String, style: RichTextStyle) {
        self.text = text; self.style = style
    }
}

/// A whole document: its runs and the settings of its header.
public struct RichTextDocument: Sendable {
    public var runs: [RichTextRun] = []
    /// Title, author, subject, keywords, comment, company, copyright, editor (the \info group), by those names.
    public var info: [String: String] = [:]
    public var paperWidth: Double? = nil
    public var paperHeight: Double? = nil
    public var leftMargin: Double? = nil
    public var rightMargin: Double? = nil
    public var topMargin: Double? = nil
    public var bottomMargin: Double? = nil
    public var backgroundColor: RichTextColor? = nil
    public var defaultTabInterval: Double? = nil
    public var hyphenationFactor: Double? = nil
    public var viewKind: Int? = nil
    public var viewScale: Int? = nil
    public var readOnly: Bool? = nil
    /// The version of the Cocoa writer named in the header, if any.
    public var cocoaVersion: Int? = nil
    public init() {}

    /// The plain text of the runs.
    public var text: String { runs.map { $0.text }.joined() }
}

/// Reading and writing the format.
public enum RichTextFormat {
    /// The twip, a twentieth of a point, the unit of most measurements.
    static let twip = 20.0

    // MARK: Reading

    /// The document in the data, or nil when it does not start as the format does.
    public static func read(_ bytes: [UInt8]) -> RichTextDocument? {
        var reader = Reader(bytes: bytes)
        guard reader.startsAsRTF() else { return nil }
        return reader.read()
    }

    private struct State {
        var style = RichTextStyle()
        var fontIndex = 0
        var skip = false
        var destination = Destination.text
        var unicodeSkip = 1
        var codePage = 1252
    }

    private enum Destination {
        case text, fontTable, colorTable, info(String), fieldInstruction, fieldResult, ignored, attachment
    }

    private struct Reader {
        let bytes: [UInt8]
        var at = 0
        var document = RichTextDocument()
        var fonts: [Int: String] = [:]
        var colors: [RichTextColor?] = []
        var pendingColor = (red: 0, green: 0, blue: 0, set: false)
        var pendingFont = (index: 0, name: "")
        var infoText = ""
        var instruction = ""
        var fieldLinks: [String?] = []
        var stack: [State] = []
        var state = State()
        var defaultFont = 0
        var pendingTab = 0
        var skipCount = 0
        /// The attachment group just ended: the character after it stands for the attachment and is not text.
        var dropPlaceholder = false

        init(bytes: [UInt8]) { self.bytes = bytes }

        func startsAsRTF() -> Bool {
            var i = 0
            while i < bytes.count, bytes[i] == 0x20 || bytes[i] == 0x0A || bytes[i] == 0x0D || bytes[i] == 0x09 { i += 1 }
            let prefix = Array("{\\rtf".utf8)
            return bytes.count >= i + prefix.count && Array(bytes[i..<(i + prefix.count)]) == prefix
        }

        mutating func read() -> RichTextDocument {
            while at < bytes.count {
                let byte = bytes[at]
                switch byte {
                case 0x7B: // {
                    at += 1
                    stack.append(state)
                case 0x7D: // }
                    at += 1
                    endGroup()
                case 0x5C: // \
                    at += 1
                    controlSequence()
                case 0x0A, 0x0D:
                    at += 1
                default:
                    at += 1
                    if skipCount > 0 { skipCount -= 1; continue }
                    text(Self.decode(byte, codePage: state.codePage))
                }
            }
            return document
        }

        mutating func endGroup() {
            switch state.destination {
            case .fontTable where !pendingFont.name.isEmpty:
                commitFont()
            case .info(let key) where !key.isEmpty:
                document.info[key] = infoText
                infoText = ""
            case .fieldInstruction:
                if case .fieldInstruction = stack.last?.destination { break }
                fieldLinks.append(Self.link(in: instruction))
                instruction = ""
            default: break
            }
            let ending = state
            state = stack.popLast() ?? State()
            if case .attachment = ending.destination { dropPlaceholder = true } else { dropPlaceholder = false }
            if case .fieldResult = ending.destination, !(isFieldResult(state.destination)) {
                if !fieldLinks.isEmpty { fieldLinks.removeLast() }
            }
        }

        func isFieldResult(_ d: Destination) -> Bool { if case .fieldResult = d { return true }; return false }

        mutating func commitFont() {
            var name = pendingFont.name.trimmed([" ", ";"])
            if name.hasSuffix(";") { name.removeLast() }
            fonts[pendingFont.index] = name
            pendingFont = (0, "")
        }

        static func link(in instruction: String) -> String? {
            let trimmed = instruction.trimmed([" ", "\n", "\r", "\t"])
            guard trimmed.uppercased().hasPrefix("HYPERLINK") else { return nil }
            let rest = trimmed.dropFirst("HYPERLINK".count)
            if let open = rest.firstIndex(of: "\""), let close = rest[rest.index(after: open)...].firstIndex(of: "\"") {
                return String(rest[rest.index(after: open)..<close])
            }
            let word = rest.trimmed([" "])
            return word.isEmpty ? nil : word
        }

        mutating func controlSequence() {
            guard at < bytes.count else { return }
            let first = bytes[at]
            if !Self.isLetter(first) {
                at += 1
                switch first {
                case 0x27: // \'hh
                    var value = 0
                    for _ in 0..<2 where at < bytes.count {
                        guard let digit = Self.hexValue(bytes[at]) else { break }
                        value = value * 16 + digit
                        at += 1
                    }
                    if skipCount > 0 { skipCount -= 1; return }
                    text(Self.decode(UInt8(value & 0xFF), codePage: state.codePage))
                case 0x2A: // \*
                    state.destination = .ignored
                case 0x7E: text("\u{A0}")
                case 0x2D: text("\u{AD}")
                case 0x5F: text("\u{2011}")
                case 0x0A, 0x0D: paragraphBreak("\n")
                case 0x09: text("\t")
                default: text(String(UnicodeScalar(first)))
                }
                return
            }
            var word = ""
            while at < bytes.count, Self.isLetter(bytes[at]) { word.append(Character(UnicodeScalar(bytes[at]))); at += 1 }
            var parameter: Int? = nil
            var negative = false
            if at < bytes.count, bytes[at] == 0x2D { negative = true; at += 1 }
            var digits = ""
            while at < bytes.count, bytes[at] >= 0x30, bytes[at] <= 0x39 { digits.append(Character(UnicodeScalar(bytes[at]))); at += 1 }
            if !digits.isEmpty { parameter = (Int(digits) ?? 0) * (negative ? -1 : 1) }
            if at < bytes.count, bytes[at] == 0x20 { at += 1 }
            control(word, parameter)
        }

        mutating func control(_ word: String, _ parameter: Int?) {
            let p = parameter
            let points = Double(p ?? 0) / RichTextFormat.twip
            switch word {
            // Destinations
            case "fonttbl": state.destination = .fontTable
            case "colortbl": state.destination = .colorTable; colors = []
            case "info": state.destination = .info("")
            case "title", "author", "subject", "keywords", "doccomm", "company", "copyright", "operator", "category":
                let key: String
                switch word {
                case "doccomm": key = "comment"
                case "operator": key = "editor"
                default: key = word
                }
                state.destination = .info(key); infoText = ""
            case "stylesheet", "pict", "header", "footer", "footnote", "listtable", "listoverridetable", "revtbl", "generator",
                 "expandedcolortbl", "rsidtbl", "themedata", "colorschememapping", "latentstyles", "datastore", "xmlnstbl", "listtext":
                state.destination = .ignored
            case "fldinst": state.destination = .fieldInstruction
            case "fldrslt":
                state.destination = .fieldResult
                state.style.link = fieldLinks.last ?? nil
            case "NeXTGraphic":
                var name = ""
                while at < bytes.count, bytes[at] != 0x20, bytes[at] != 0x5C, bytes[at] != 0x7D { name.append(Character(UnicodeScalar(bytes[at]))); at += 1 }
                state.style.attachment = name
                text("\u{FFFC}")
                state.destination = .attachment
            // Header
            case "ansicpg": state.codePage = p ?? 1252
            case "mac": state.codePage = 10000
            case "pc": state.codePage = 437
            case "pca": state.codePage = 850
            case "ansi": state.codePage = 1252
            case "deff": defaultFont = p ?? 0
            case "cocoartf": document.cocoaVersion = p
            case "paperw": document.paperWidth = points
            case "paperh": document.paperHeight = points
            case "margl": document.leftMargin = points
            case "margr": document.rightMargin = points
            case "margt": document.topMargin = points
            case "margb": document.bottomMargin = points
            case "deftab": document.defaultTabInterval = points
            case "hyphfactor": document.hyphenationFactor = Double(p ?? 0) / 100
            case "viewkind": document.viewKind = p
            case "viewscale": document.viewScale = p
            case "readonlydoc": document.readOnly = (p ?? 1) != 0
            case "uc": state.unicodeSkip = max(p ?? 1, 0)
            case "u":
                var value = p ?? 0
                if value < 0 { value += 65536 }
                if let scalar = UnicodeScalar(UInt32(value)) { text(String(scalar)) } else { text("\u{FFFD}") }
                skipCount = state.unicodeSkip
            // Font table and color table
            case "f":
                if case .fontTable = state.destination {
                    if !pendingFont.name.isEmpty { commitFont() }
                    pendingFont = (p ?? 0, "")
                } else {
                    state.fontIndex = p ?? 0
                    state.style.fontName = fonts[state.fontIndex] ?? state.style.fontName
                }
            case "red": pendingColor.red = p ?? 0; pendingColor.set = true
            case "green": pendingColor.green = p ?? 0; pendingColor.set = true
            case "blue": pendingColor.blue = p ?? 0; pendingColor.set = true
            // Characters
            case "plain":
                let paragraph = state.style.paragraph
                let link = state.style.link
                state.style = RichTextStyle()
                state.style.paragraph = paragraph
                state.style.link = link
                state.style.fontName = fonts[defaultFont] ?? "Helvetica"
            case "fs": state.style.size = Double(p ?? 24) / 2
            case "b": state.style.bold = (p ?? 1) != 0
            case "i": state.style.italic = (p ?? 1) != 0
            case "ul": state.style.underline = (p ?? 1) != 0 ? 1 : 0
            case "ulth": state.style.underline = 2
            case "uldb": state.style.underline = 9
            case "ulnone": state.style.underline = 0
            case "strike": state.style.strikethrough = (p ?? 1) != 0 ? 1 : 0
            case "striked": state.style.strikethrough = (p ?? 1) != 0 ? 9 : 0
            case "cf":
                let index = p ?? 0
                state.style.foreground = index > 0 && index < colors.count ? colors[index] : nil
            case "cb", "highlight", "chcbpat":
                let index = p ?? 0
                state.style.background = index > 0 && index < colors.count ? colors[index] : nil
            case "super": state.style.superscript = 1
            case "sub": state.style.superscript = -1
            case "nosupersub": state.style.superscript = 0
            case "up": state.style.baselineOffset = Double(p ?? 6) / 2
            case "dn": state.style.baselineOffset = -Double(p ?? 6) / 2
            case "expnd": state.style.kern = Double(p ?? 0) / 4
            case "expndtw": state.style.kern = points
            case "shad": state.style.shadow = (p ?? 1) != 0
            case "outl": state.style.outline = (p ?? 1) != 0
            // Paragraphs
            case "pard": state.style.paragraph = RichTextParagraph(); pendingTab = 0
            case "ql": state.style.paragraph.alignment = .left
            case "qr": state.style.paragraph.alignment = .right
            case "qc": state.style.paragraph.alignment = .center
            case "qj": state.style.paragraph.alignment = .justified
            case "qn": state.style.paragraph.alignment = .natural
            case "fi": state.style.paragraph.firstLineHeadIndent = points
            case "li": state.style.paragraph.headIndent = points
            case "ri": state.style.paragraph.tailIndent = -points
            case "sb": state.style.paragraph.spacingBefore = points
            case "sa": state.style.paragraph.spacingAfter = points
            case "sl":
                let value = Double(p ?? 0)
                if value > 0 { state.style.paragraph.minimumLineHeight = value / RichTextFormat.twip }
                if value < 0 { state.style.paragraph.minimumLineHeight = -value / RichTextFormat.twip; state.style.paragraph.maximumLineHeight = -value / RichTextFormat.twip }
            case "slmaximum": state.style.paragraph.maximumLineHeight = points
            case "slminimum": state.style.paragraph.minimumLineHeight = points
            case "slleading": state.style.paragraph.lineSpacing = points
            case "slmult": break
            case "tqc": pendingTab = 1
            case "tqr": pendingTab = 2
            case "tqdec": pendingTab = 3
            case "tx":
                state.style.paragraph.tabStops.append((points, pendingTab))
                pendingTab = 0
            case "rtlpar": state.style.paragraph.rightToLeft = true
            case "ltrpar": state.style.paragraph.rightToLeft = false
            // Text
            case "par", "sect", "page": paragraphBreak("\n")
            case "line": text("\u{2028}")
            case "tab": text("\t")
            case "emdash": text("\u{2014}")
            case "endash": text("\u{2013}")
            case "bullet": text("\u{2022}")
            case "lquote": text("\u{2018}")
            case "rquote": text("\u{2019}")
            case "ldblquote": text("\u{201C}")
            case "rdblquote": text("\u{201D}")
            case "emspace": text("\u{2003}")
            case "enspace": text("\u{2002}")
            case "cell", "row": text("\t")
            default: break
            }
        }

        mutating func paragraphBreak(_ s: String) {
            text(s)
        }

        mutating func text(_ s: String) {
            if dropPlaceholder {
                dropPlaceholder = false
                if case .text = state.destination { return }
            }
            switch state.destination {
            case .ignored: return
            case .fontTable:
                pendingFont.name += s
                if s.contains(";") { commitFont() }
                return
            case .colorTable:
                if s.contains(";") {
                    colors.append(pendingColor.set ? RichTextColor(red255: pendingColor.red, green255: pendingColor.green, blue255: pendingColor.blue) : nil)
                    pendingColor = (0, 0, 0, false)
                }
                return
            case .info:
                infoText += s
                return
            case .fieldInstruction:
                instruction += s
                return
            case .attachment:
                return
            case .text, .fieldResult:
                break
            }
            if var last = document.runs.last, last.style == state.style, state.style.attachment == nil {
                last.text += s
                document.runs[document.runs.count - 1] = last
            } else {
                document.runs.append(RichTextRun(text: s, style: state.style))
            }
            if state.style.attachment != nil { state.style.attachment = nil }
        }

        static func isLetter(_ b: UInt8) -> Bool { (b >= 0x41 && b <= 0x5A) || (b >= 0x61 && b <= 0x7A) }
        static func hexValue(_ b: UInt8) -> Int? {
            switch b {
            case 0x30...0x39: return Int(b - 0x30)
            case 0x41...0x46: return Int(b - 0x41 + 10)
            case 0x61...0x66: return Int(b - 0x61 + 10)
            default: return nil
            }
        }

        /// A byte of an eight-bit code page as text.
        static func decode(_ byte: UInt8, codePage: Int) -> String {
            if byte < 0x80 { return String(UnicodeScalar(byte)) }
            let table = codePage == 10000 ? RichTextFormat.macRomanHigh : RichTextFormat.windows1252High
            let value = table[Int(byte - 0x80)]
            return String(UnicodeScalar(value) ?? "\u{FFFD}")
        }
    }

    /// The characters 0x80 to 0xFF of Windows code page 1252.
    static let windows1252High: [UInt32] = {
        var table = (0x80...0xFF).map { UInt32($0) }
        let low: [UInt32] = [0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F,
                             0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178]
        for (i, v) in low.enumerated() { table[i] = v }
        return table
    }()

    /// The characters 0x80 to 0xFF of the Mac OS Roman encoding.
    static let macRomanHigh: [UInt32] = [
        0xC4, 0xC5, 0xC7, 0xC9, 0xD1, 0xD6, 0xDC, 0xE1, 0xE0, 0xE2, 0xE4, 0xE3, 0xE5, 0xE7, 0xE9, 0xE8,
        0xEA, 0xEB, 0xED, 0xEC, 0xEE, 0xEF, 0xF1, 0xF3, 0xF2, 0xF4, 0xF6, 0xF5, 0xFA, 0xF9, 0xFB, 0xFC,
        0x2020, 0xB0, 0xA2, 0xA3, 0xA7, 0x2022, 0xB6, 0xDF, 0xAE, 0xA9, 0x2122, 0xB4, 0xA8, 0x2260, 0xC6, 0xD8,
        0x221E, 0xB1, 0x2264, 0x2265, 0xA5, 0xB5, 0x2202, 0x2211, 0x220F, 0x3C0, 0x222B, 0xAA, 0xBA, 0x3A9, 0xE6, 0xF8,
        0xBF, 0xA1, 0xAC, 0x221A, 0x192, 0x2248, 0x2206, 0xAB, 0xBB, 0x2026, 0xA0, 0xC0, 0xC3, 0xD5, 0x152, 0x153,
        0x2013, 0x2014, 0x201C, 0x201D, 0x2018, 0x2019, 0xF7, 0x25CA, 0xFF, 0x178, 0x2044, 0x20AC, 0x2039, 0x203A, 0xFB01, 0xFB02,
        0x2021, 0xB7, 0x201A, 0x201E, 0x2030, 0xC2, 0xCA, 0xC1, 0xCB, 0xC8, 0xCD, 0xCE, 0xCF, 0xCC, 0xD3, 0xD4,
        0xF8FF, 0xD2, 0xDA, 0xDB, 0xD9, 0x131, 0x2C6, 0x2DC, 0xAF, 0x2D8, 0x2D9, 0x2DA, 0xB8, 0x2DD, 0x2DB, 0x2C7,
    ]

    // MARK: Writing

    /// The document as the format's bytes: a header with the font and color tables and the document settings, then the runs,
    /// each with the control words that change the style from the run before.
    public static func write(_ document: RichTextDocument) -> [UInt8] {
        var fonts: [String] = []
        var colors: [RichTextColor] = [RichTextColor(red: 1, green: 1, blue: 1)]
        func fontIndex(_ name: String) -> Int {
            if let i = fonts.firstIndex(of: name) { return i }
            fonts.append(name); return fonts.count - 1
        }
        func colorIndex(_ color: RichTextColor) -> Int {
            if let i = colors.firstIndex(where: { $0.byteComponents == color.byteComponents }) { return i + 1 }
            colors.append(color); return colors.count
        }
        if document.runs.isEmpty { _ = fontIndex("Helvetica") }
        for run in document.runs {
            _ = fontIndex(run.style.fontName)
            if let c = run.style.foreground { _ = colorIndex(c) }
            if let c = run.style.background { _ = colorIndex(c) }
        }
        if let c = document.backgroundColor { _ = colorIndex(c) }

        var out = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf\(document.cocoaVersion ?? 2822)\n\\cocoatextscaling0\\cocoaplatform0{\\fonttbl"
        for (i, name) in fonts.enumerated() { out += "\\f\(i)\\fnil\\fcharset0 \(escape(name));" }
        out += "}\n{\\colortbl;"
        for c in colors { let (r, g, b) = c.byteComponents; out += "\\red\(r)\\green\(g)\\blue\(b);" }
        out += "}\n"
        if !document.info.isEmpty {
            out += "{\\info"
            let names = ["title": "title", "author": "author", "subject": "subject", "keywords": "keywords", "comment": "doccomm",
                         "company": "company", "copyright": "copyright", "editor": "operator", "category": "category"]
            for key in document.info.keys.sorted() { if let word = names[key] { out += "\n{\\\(word) \(escape(document.info[key] ?? ""))}" } }
            out += "}"
        }
        func twips(_ v: Double) -> Int { Int((v * twip).rounded()) }
        var header = ""
        if let v = document.paperWidth { header += "\\paperw\(twips(v))" }
        if let v = document.paperHeight { header += "\\paperh\(twips(v))" }
        if let v = document.leftMargin { header += "\\margl\(twips(v))" }
        if let v = document.rightMargin { header += "\\margr\(twips(v))" }
        if let v = document.topMargin { header += "\\margt\(twips(v))" }
        if let v = document.bottomMargin { header += "\\margb\(twips(v))" }
        if let v = document.viewKind { header += "\\vieww0\\viewh0\\viewkind\(v)" }
        if let v = document.viewScale { header += "\\viewscale\(v)" }
        if let v = document.defaultTabInterval { header += "\\deftab\(twips(v))" }
        if let v = document.hyphenationFactor { header += "\\hyphauto1\\hyphfactor\(Int((v * 100).rounded()))" }
        if document.readOnly == true { header += "\\readonlydoc1" }
        if let c = document.backgroundColor { header += "\\background\(colorIndex(c))" }
        if !header.isEmpty { out += header + "\n" }

        var current = RichTextStyle()
        var currentFont = -1
        var paragraphWritten = false
        var atParagraphStart = true
        var openLink: String? = nil
        for run in document.runs {
            let style = run.style
            if openLink != style.link {
                if openLink != nil { out += "}}" }
                openLink = nil
                if let link = style.link {
                    out += "{\\field{\\*\\fldinst{HYPERLINK \"\(escape(link))\"}}{\\fldrslt "
                    openLink = link
                }
            }
            // Text is split at paragraph ends so that each paragraph's settings come before it.
            var pieces: [String] = []
            var piece = ""
            for ch in run.text {
                piece.append(ch)
                if ch == "\n" || ch == "\r\n" || ch == "\u{2029}" { pieces.append(piece); piece = "" }
            }
            if !piece.isEmpty { pieces.append(piece) }
            for text in pieces {
                var codes = ""
                if atParagraphStart && (!paragraphWritten || style.paragraph != current.paragraph) {
                    codes += paragraphCodes(style.paragraph)
                    paragraphWritten = true
                    current.paragraph = style.paragraph
                }
                let f = fontIndex(style.fontName)
                if f != currentFont { codes += "\\f\(f)"; currentFont = f }
                if style.bold != current.bold { codes += style.bold ? "\\b" : "\\b0" }
                if style.italic != current.italic { codes += style.italic ? "\\i" : "\\i0" }
                if style.size != current.size || codes.contains("\\pard") && current.size == style.size && false { codes += "\\fs\(Int((style.size * 2).rounded()))" }
                if style.underline != current.underline {
                    switch style.underline {
                    case 0: codes += "\\ulnone"
                    case 2: codes += "\\ulth"
                    case 9: codes += "\\uldb"
                    default: codes += "\\ul"
                    }
                }
                if style.strikethrough != current.strikethrough { codes += style.strikethrough == 0 ? "\\strike0" : (style.strikethrough == 9 ? "\\striked1" : "\\strike") }
                if style.foreground != current.foreground { codes += "\\cf\(style.foreground.map(colorIndex) ?? 0)" }
                if style.background != current.background { codes += "\\cb\(style.background.map(colorIndex) ?? 0)" }
                if style.superscript != current.superscript { codes += style.superscript > 0 ? "\\super" : (style.superscript < 0 ? "\\sub" : "\\nosupersub") }
                if style.baselineOffset != current.baselineOffset {
                    let half = Int((style.baselineOffset * 2).rounded())
                    codes += half >= 0 ? "\\up\(half)" : "\\dn\(-half)"
                }
                if style.kern != current.kern { codes += "\\expnd\(Int((style.kern * 4).rounded()))\\expndtw\(twips(style.kern))" }
                if style.shadow != current.shadow { codes += style.shadow ? "\\shad" : "\\shad0" }
                if style.outline != current.outline { codes += style.outline ? "\\outl" : "\\outl0" }
                let paragraph = current.paragraph
                current = style
                current.paragraph = paragraph
                if !codes.isEmpty { out += codes + " " }
                if let name = style.attachment {
                    out += "{{\\NeXTGraphic \(name) \\width0 \\height0 \\appleattachmentpadding0 \\appleembedtype0 \\appleaqc\n}\\'ac}"
                } else {
                    out += escapeBody(text)
                }
                atParagraphStart = text.hasSuffix("\n") || text.hasSuffix("\u{2029}")
            }
        }
        if openLink != nil { out += "}}" }
        out += "}"
        return Array(out.utf8)
    }

    static func paragraphCodes(_ p: RichTextParagraph) -> String {
        func twips(_ v: Double) -> Int { Int((v * twip).rounded()) }
        var s = "\\pard"
        for tab in p.tabStops {
            switch tab.kind {
            case 1: s += "\\tqc"
            case 2: s += "\\tqr"
            case 3: s += "\\tqdec"
            default: break
            }
            s += "\\tx\(twips(tab.location))"
        }
        if p.firstLineHeadIndent != p.headIndent || p.firstLineHeadIndent != 0 { s += "\\fi\(twips(p.firstLineHeadIndent - p.headIndent))" }
        if p.headIndent != 0 { s += "\\li\(twips(p.headIndent))" }
        if p.tailIndent != 0 { s += "\\ri\(twips(-p.tailIndent))" }
        if p.spacingBefore != 0 { s += "\\sb\(twips(p.spacingBefore))" }
        if p.spacingAfter != 0 { s += "\\sa\(twips(p.spacingAfter))" }
        if p.minimumLineHeight != 0 { s += "\\slminimum\(twips(p.minimumLineHeight))" }
        if p.maximumLineHeight != 0 { s += "\\slmaximum\(twips(p.maximumLineHeight))" }
        if p.lineSpacing != 0 { s += "\\slleading\(twips(p.lineSpacing))" }
        if let rtl = p.rightToLeft { s += rtl ? "\\rtlpar" : "\\ltrpar" }
        switch p.alignment {
        case .left: s += "\\ql"
        case .right: s += "\\qr"
        case .center: s += "\\qc"
        case .justified: s += "\\qj"
        case .natural: s += "\\pardirnatural"
        }
        return s
    }

    /// Text in a table or a field instruction: the format's special characters escaped.
    static func escape(_ s: String) -> String {
        var out = ""
        for scalar in s.unicodeScalars {
            switch scalar {
            case "\\", "{", "}": out += "\\" + String(scalar)
            default: out += scalar.value < 0x80 ? String(scalar) : unicodeEscape(scalar)
            }
        }
        return out
    }

    static func unicodeEscape(_ scalar: UnicodeScalar) -> String {
        if let index = windows1252High.firstIndex(of: scalar.value) { return "\\'" + String(index + 0x80, radix: 16) }
        if scalar.value > 0xFFFF {
            let v = scalar.value - 0x10000
            let high = Int(0xD800 + (v >> 10)), low = Int(0xDC00 + (v & 0x3FF))
            return "\\uc0\\u\(Int16(bitPattern: UInt16(high))) \\u\(Int16(bitPattern: UInt16(low))) "
        }
        return "\\uc0\\u\(Int(Int16(bitPattern: UInt16(scalar.value)))) "
    }

    /// Body text: special characters escaped, line breaks as \line and paragraph ends as a backslash before the line feed.
    static func escapeBody(_ s: String) -> String {
        var out = ""
        for scalar in s.unicodeScalars {
            switch scalar {
            case "\\", "{", "}": out += "\\" + String(scalar)
            case "\n", "\u{2029}": out += "\\\n"
            case "\r": break
            case "\u{2028}": out += "\\line "
            case "\t": out += "\\tab "
            default: out += scalar.value < 0x80 ? String(scalar) : unicodeEscape(scalar)
            }
        }
        return out
    }
}

private extension String {
    func trimmed(_ set: Set<Character>) -> String {
        var s = Substring(self)
        while let c = s.first, set.contains(c) { s.removeFirst() }
        while let c = s.last, set.contains(c) { s.removeLast() }
        return String(s)
    }
}

private extension Substring {
    func trimmed(_ set: Set<Character>) -> String { String(self).trimmed(set) }
}
