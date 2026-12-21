/// HTML as styled text: a reader of the elements and the CSS properties that
/// carry character and paragraph styles, and a writer that gives each
/// distinct paragraph and character style a class in a style sheet. It uses
/// the same neutral model as Rich Text Format.
public enum HTMLTextFormat {
    // MARK: Reading

    /// The document in the markup.
    public static func read(_ markup: String) -> RichTextDocument {
        var reader = Reader(source: Array(markup.unicodeScalars))
        reader.run()
        return reader.finish()
    }

    private struct Frame {
        var tag: String
        var style: RichTextStyle
        var preformatted: Bool
    }

    private struct Reader {
        let source: [UnicodeScalar]
        var at = 0
        var document = RichTextDocument()
        var stack: [Frame] = []
        var style = RichTextStyle()
        var preformatted = false
        var classRules: [String: [String: String]] = [:]
        var pendingSpace = false
        var spaceStyle = RichTextStyle()
        var atLineStart = true
        var inTitle = false
        var title = ""
        var inHead = false
        var listCounters: [Int?] = []

        init(source: [UnicodeScalar]) {
            self.source = source
            style.fontName = "Times-Roman"
        }

        mutating func run() {
            while at < source.count {
                if source[at] == "<" {
                    tag()
                } else {
                    var text = ""
                    while at < source.count, source[at] != "<" { text.unicodeScalars.append(source[at]); at += 1 }
                    characters(HTMLTextFormat.decodeEntities(text))
                }
            }
        }

        mutating func finish() -> RichTextDocument {
            if !title.isEmpty { document.info["title"] = title }
            // A document's last paragraph end is not kept.
            if var last = document.runs.last, last.text.hasSuffix("\n") {
                last.text.removeLast()
                if last.text.isEmpty { document.runs.removeLast() } else { document.runs[document.runs.count - 1] = last }
            }
            return document
        }

        mutating func characters(_ text: String) {
            if inTitle { title += text; return }
            if inHead { return }
            if preformatted { emit(text); return }
            var out = ""
            for ch in text {
                if ch == " " || ch == "\n" || ch == "\t" || ch == "\r" {
                    if !pendingSpace { spaceStyle = style }
                    pendingSpace = true
                } else {
                    if pendingSpace && !atLineStart {
                        // The space keeps the style it was typed in.
                        if spaceStyle == style { out.append(" ") } else {
                            emit(out); out = ""
                            let current = style
                            style = spaceStyle
                            emit(" ")
                            style = current
                        }
                    }
                    pendingSpace = false
                    out.append(ch)
                    atLineStart = false
                }
            }
            emit(out)
        }

        mutating func emit(_ text: String) {
            guard !text.isEmpty else { return }
            if var last = document.runs.last, last.style == style {
                last.text += text
                document.runs[document.runs.count - 1] = last
            } else {
                document.runs.append(RichTextRun(text: text, style: style))
            }
            atLineStart = text.hasSuffix("\n")
        }

        mutating func lineBreak() {
            emit("\u{2028}")
            atLineStart = true
            pendingSpace = false
        }

        mutating func paragraphEnd() {
            pendingSpace = false
            if document.runs.isEmpty || atLineStart { return }
            emit("\n")
            atLineStart = true
        }

        mutating func tag() {
            // Comments and declarations.
            if hasPrefix("<!--") {
                at += 4
                while at < source.count, !hasPrefix("-->") { at += 1 }
                at = min(at + 3, source.count)
                return
            }
            at += 1
            var closing = false
            if at < source.count, source[at] == "/" { closing = true; at += 1 }
            var name = ""
            while at < source.count, !" \t\n\r/>".unicodeScalars.contains(source[at]) { name.unicodeScalars.append(source[at]); at += 1 }
            var attributes: [String: String] = [:]
            while at < source.count, source[at] != ">" {
                skipBlanks()
                var key = ""
                while at < source.count, !" \t\n\r=/>".unicodeScalars.contains(source[at]) { key.unicodeScalars.append(source[at]); at += 1 }
                skipBlanks()
                var value = ""
                if at < source.count, source[at] == "=" {
                    at += 1
                    skipBlanks()
                    if at < source.count, source[at] == "\"" || source[at] == "'" {
                        let quote = source[at]; at += 1
                        while at < source.count, source[at] != quote { value.unicodeScalars.append(source[at]); at += 1 }
                        at += 1
                    } else {
                        while at < source.count, !" \t\n\r>".unicodeScalars.contains(source[at]) { value.unicodeScalars.append(source[at]); at += 1 }
                    }
                }
                if !key.isEmpty { attributes[key.lowercased()] = HTMLTextFormat.decodeEntities(value) }
                if key.isEmpty && at < source.count && source[at] != ">" { at += 1 }
            }
            at += 1
            name = name.lowercased()
            if name.hasPrefix("!") || name.hasPrefix("?") { return }
            if closing { close(name) } else { open(name, attributes) }
        }

        mutating func skipBlanks() { while at < source.count, " \t\n\r".unicodeScalars.contains(source[at]) { at += 1 } }
        func hasPrefix(_ s: String) -> Bool {
            let scalars = Array(s.unicodeScalars)
            guard at + scalars.count <= source.count else { return false }
            return Array(source[at..<(at + scalars.count)]) == scalars
        }

        static let blocks: Set<String> = ["p", "div", "h1", "h2", "h3", "h4", "h5", "h6", "li", "blockquote", "pre", "tr", "dt", "dd", "address", "center", "ul", "ol", "table", "section", "article", "header", "footer"]
        static let empty: Set<String> = ["br", "hr", "img", "meta", "link", "input", "col", "base", "wbr"]

        mutating func open(_ name: String, _ attributes: [String: String]) {
            switch name {
            case "head": inHead = true; return
            case "title": inTitle = true; return
            case "style":
                var css = ""
                while at < source.count, !(hasPrefix("</style") || hasPrefix("</STYLE")) { css.unicodeScalars.append(source[at]); at += 1 }
                for (selector, rules) in HTMLTextFormat.styleSheet(css) { classRules[selector] = rules }
                return
            case "script":
                while at < source.count, !hasPrefix("</script") { at += 1 }
                return
            case "br": lineBreak(); return
            case "hr": paragraphEnd(); return
            case "img":
                emit("\u{FFFC}")
                return
            default: break
            }
            if Self.blocks.contains(name) { paragraphEnd() }
            if Self.empty.contains(name) { return }
            stack.append(Frame(tag: name, style: style, preformatted: preformatted))
            switch name {
            case "b", "strong": style.bold = true
            case "i", "em", "cite", "var", "dfn": style.italic = true
            case "u", "ins": style.underline = 1
            case "s", "strike", "del": style.strikethrough = 1
            case "sup": style.superscript = 1
            case "sub": style.superscript = -1
            case "tt", "code", "kbd", "samp": style.fontName = "Courier"
            case "pre": style.fontName = "Courier"; preformatted = true
            case "a": if let href = attributes["href"] { style.link = href }
            case "center": style.paragraph.alignment = .center
            case "h1": style.bold = true; style.size = 24
            case "h2": style.bold = true; style.size = 18
            case "h3": style.bold = true; style.size = 14
            case "h4": style.bold = true
            case "h5": style.bold = true; style.size = 10
            case "h6": style.bold = true; style.size = 8
            case "ul", "ol": listCounters.append(name == "ol" ? 0 : nil); style.paragraph.headIndent += 36; style.paragraph.firstLineHeadIndent = style.paragraph.headIndent
            case "li":
                if let counter = listCounters.last {
                    if let n = counter { listCounters[listCounters.count - 1] = n + 1; emit("\t\(n + 1).\t") } else { emit("\t\u{2022}\t") }
                    atLineStart = true
                }
            case "font":
                if let face = attributes["face"] { style.fontName = face.split(separator: ",").first.map { String($0).trimmedQuotes } ?? style.fontName }
                if let color = attributes["color"], let c = HTMLTextFormat.color(color) { style.foreground = c }
                if let size = attributes["size"], let n = Int(size) { style.size = [8, 10, 12, 14, 18, 24, 36][min(max(n, 1), 7) - 1] }
            default: break
            }
            if let align = attributes["align"] { style.paragraph.alignment = HTMLTextFormat.alignment(align) ?? style.paragraph.alignment }
            if let classes = attributes["class"] {
                for cls in classes.split(separator: " ") {
                    if let rules = classRules["\(name).\(cls)"] ?? classRules[".\(cls)"] { apply(rules) }
                }
            }
            if let css = attributes["style"] { apply(HTMLTextFormat.declarations(css)) }
        }

        mutating func apply(_ rules: [String: String]) {
            for (property, value) in rules {
                switch property {
                case "color": if let c = HTMLTextFormat.color(value) { style.foreground = c }
                case "background-color", "background": if let c = HTMLTextFormat.color(value) { style.background = c }
                case "font-weight": style.bold = value == "bold" || value == "bolder" || (Int(value) ?? 400) >= 600
                case "font-style": style.italic = value == "italic" || value == "oblique"
                case "font-size": if let v = HTMLTextFormat.length(value) { style.size = v }
                case "font-family": style.fontName = value.split(separator: ",").first.map { String($0).trimmedQuotes } ?? style.fontName
                case "font":
                    // "[style] [weight] size family", as the writer gives it.
                    let parts = value.split(separator: " ").map(String.init)
                    for (i, part) in parts.enumerated() {
                        if part == "bold" { style.bold = true }
                        if part == "italic" { style.italic = true }
                        if let v = HTMLTextFormat.length(part) {
                            style.size = v
                            let family = parts[(i + 1)...].joined(separator: " ")
                            if !family.isEmpty { style.fontName = family.split(separator: ",").first.map { String($0).trimmedQuotes } ?? style.fontName }
                            break
                        }
                    }
                case "text-decoration", "text-decoration-line":
                    if value.contains("underline") { style.underline = 1 }
                    if value.contains("line-through") { style.strikethrough = 1 }
                    if value == "none" { style.underline = 0; style.strikethrough = 0 }
                case "vertical-align":
                    if value == "super" { style.superscript = 1 } else if value == "sub" { style.superscript = -1 }
                case "text-align": style.paragraph.alignment = HTMLTextFormat.alignment(value) ?? style.paragraph.alignment
                case "text-indent": if let v = HTMLTextFormat.length(value) { style.paragraph.firstLineHeadIndent = style.paragraph.headIndent + v }
                case "margin-left", "padding-left":
                    if let v = HTMLTextFormat.length(value) {
                        let first = style.paragraph.firstLineHeadIndent - style.paragraph.headIndent
                        style.paragraph.headIndent = v; style.paragraph.firstLineHeadIndent = v + first
                    }
                case "margin-right": if let v = HTMLTextFormat.length(value) { style.paragraph.tailIndent = -v }
                case "margin-top": if let v = HTMLTextFormat.length(value) { style.paragraph.spacingBefore = v }
                case "margin-bottom": if let v = HTMLTextFormat.length(value) { style.paragraph.spacingAfter = v }
                case "margin":
                    let parts = value.split(separator: " ").compactMap { HTMLTextFormat.length(String($0)) }
                    if parts.count == 4 {
                        style.paragraph.spacingBefore = parts[0]; style.paragraph.tailIndent = -parts[1]
                        style.paragraph.spacingAfter = parts[2]
                        let first = style.paragraph.firstLineHeadIndent - style.paragraph.headIndent
                        style.paragraph.headIndent = parts[3]; style.paragraph.firstLineHeadIndent = parts[3] + first
                    }
                case "line-height": if let v = HTMLTextFormat.length(value) { style.paragraph.minimumLineHeight = v; style.paragraph.maximumLineHeight = v }
                case "direction": style.paragraph.rightToLeft = value == "rtl"
                default: break
                }
            }
        }

        mutating func close(_ name: String) {
            switch name {
            case "head": inHead = false; return
            case "title": inTitle = false; return
            default: break
            }
            guard let index = stack.lastIndex(where: { $0.tag == name }) else {
                if name == "p" { paragraphEnd() }
                return
            }
            let frame = stack[index]
            stack.removeSubrange(index...)
            style = frame.style
            preformatted = frame.preformatted
            if name == "ul" || name == "ol" { _ = listCounters.popLast() }
            if Self.blocks.contains(name) { paragraphEnd() }
        }
    }

    static func alignment(_ value: String) -> RichTextAlignment? {
        switch value.lowercased() {
        case "left": return .left
        case "right": return .right
        case "center": return .center
        case "justify": return .justified
        default: return nil
        }
    }

    /// A CSS length in points: pixels count as points, as the writer gives them.
    static func length(_ value: String) -> Double? {
        let v = value.trimmedQuotes.lowercased()
        for (suffix, scale) in [("px", 1.0), ("pt", 1.0), ("em", 12.0), ("in", 72.0), ("cm", 72 / 2.54), ("mm", 72 / 25.4)] where v.hasSuffix(suffix) {
            return Double(v.dropLast(suffix.count)).map { $0 * scale }
        }
        return Double(v)
    }

    static let namedColors: [String: (Int, Int, Int)] = [
        "black": (0, 0, 0), "white": (255, 255, 255), "red": (255, 0, 0), "green": (0, 128, 0), "blue": (0, 0, 255), "yellow": (255, 255, 0),
        "gray": (128, 128, 128), "grey": (128, 128, 128), "silver": (192, 192, 192), "maroon": (128, 0, 0), "purple": (128, 0, 128),
        "fuchsia": (255, 0, 255), "lime": (0, 255, 0), "olive": (128, 128, 0), "navy": (0, 0, 128), "teal": (0, 128, 128),
        "aqua": (0, 255, 255), "orange": (255, 165, 0),
    ]

    /// A CSS color: #rgb, #rrggbb, rgb(r, g, b), rgba(…) or a basic color name.
    static func color(_ value: String) -> RichTextColor? {
        let v = value.trimmedQuotes.lowercased()
        if v.hasPrefix("#") {
            var hex = String(v.dropFirst())
            if hex.count == 3 { hex = hex.map { "\($0)\($0)" }.joined() }
            guard hex.count >= 6, let n = Int(hex.prefix(6), radix: 16) else { return nil }
            return RichTextColor(red255: (n >> 16) & 0xFF, green255: (n >> 8) & 0xFF, blue255: n & 0xFF)
        }
        if v.hasPrefix("rgb"), let open = v.firstIndex(of: "("), let close = v.firstIndex(of: ")") {
            let parts = v[v.index(after: open)..<close].split(separator: ",").map { Double(String($0).trimmedQuotes) ?? 0 }
            guard parts.count >= 3 else { return nil }
            return RichTextColor(red: parts[0] / 255, green: parts[1] / 255, blue: parts[2] / 255)
        }
        if let named = namedColors[v] { return RichTextColor(red255: named.0, green255: named.1, blue255: named.2) }
        return nil
    }

    /// The declarations of a style attribute: property names to values.
    static func declarations(_ css: String) -> [String: String] {
        var result: [String: String] = [:]
        for part in css.split(separator: ";") {
            guard let colon = part.firstIndex(of: ":") else { continue }
            let key = String(part[..<colon]).trimmedQuotes.lowercased()
            let value = String(part[part.index(after: colon)...]).trimmedQuotes
            result[key] = value
        }
        return result
    }

    /// The rules of a style sheet: selectors to their declarations.
    static func styleSheet(_ css: String) -> [String: [String: String]] {
        var result: [String: [String: String]] = [:]
        var rest = Substring(css)
        while let open = rest.firstIndex(of: "{"), let close = rest[open...].firstIndex(of: "}") {
            let selectors = rest[..<open].split(separator: ",").map { String($0).trimmedQuotes }
            let body = declarations(String(rest[rest.index(after: open)..<close]))
            for s in selectors where !s.isEmpty { result[s, default: [:]].merge(body) { $1 } }
            rest = rest[rest.index(after: close)...]
        }
        return result
    }

    static let entities: [String: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": "\u{A0}", "copy": "\u{A9}", "reg": "\u{AE}",
        "trade": "\u{2122}", "hellip": "\u{2026}", "mdash": "\u{2014}", "ndash": "\u{2013}", "lsquo": "\u{2018}", "rsquo": "\u{2019}",
        "ldquo": "\u{201C}", "rdquo": "\u{201D}", "bull": "\u{2022}", "euro": "\u{20AC}", "pound": "\u{A3}", "yen": "\u{A5}",
        "cent": "\u{A2}", "sect": "\u{A7}", "para": "\u{B6}", "deg": "\u{B0}", "times": "\u{D7}", "divide": "\u{F7}",
    ]

    /// The text with character references replaced by their characters.
    public static func decodeEntities(_ text: String) -> String {
        guard text.contains("&") else { return text }
        var out = ""
        var rest = Substring(text)
        while let amp = rest.firstIndex(of: "&") {
            out += rest[..<amp]
            let after = rest[rest.index(after: amp)...]
            if let semi = after.prefix(10).firstIndex(of: ";") {
                let name = String(after[..<semi])
                var replacement: String? = nil
                if name.hasPrefix("#x") || name.hasPrefix("#X") {
                    replacement = UInt32(name.dropFirst(2), radix: 16).flatMap(UnicodeScalar.init).map { String($0) }
                } else if name.hasPrefix("#") {
                    replacement = UInt32(name.dropFirst()).flatMap(UnicodeScalar.init).map { String($0) }
                } else {
                    replacement = entities[name]
                }
                if let replacement {
                    out += replacement
                    rest = after[after.index(after: semi)...]
                    continue
                }
            }
            out += "&"
            rest = after
        }
        out += rest
        return out
    }

    // MARK: Writing

    /// The document as an HTML page with a style sheet: a class for each paragraph style and each character style that differs
    /// from its paragraph's.
    public static func write(_ document: RichTextDocument, generator: String = "Cocoa HTML Writer") -> String {
        // Split into paragraphs of runs.
        var paragraphs: [[RichTextRun]] = [[]]
        for run in document.runs {
            var piece = ""
            for ch in run.text {
                if ch == "\n" || ch == "\r\n" || ch == "\u{2029}" {
                    if !piece.isEmpty { paragraphs[paragraphs.count - 1].append(RichTextRun(text: piece, style: run.style)) }
                    piece = ""
                    paragraphs.append([])
                } else {
                    piece.append(ch)
                }
            }
            if !piece.isEmpty { paragraphs[paragraphs.count - 1].append(RichTextRun(text: piece, style: run.style)) }
        }
        if paragraphs.count > 1, paragraphs.last?.isEmpty == true { paragraphs.removeLast() }
        var paragraphClasses: [String] = []
        var spanClasses: [String] = []
        var body = ""
        for paragraph in paragraphs {
            let base = paragraph.first?.style ?? document.runs.last?.style ?? RichTextStyle()
            var css = "margin: \(px(base.paragraph.spacingBefore)) \(px(-base.paragraph.tailIndent)) \(px(base.paragraph.spacingAfter)) \(px(base.paragraph.headIndent))"
            switch base.paragraph.alignment {
            case .center: css += "; text-align: center"
            case .right: css += "; text-align: right"
            case .justified: css += "; text-align: justify"
            default: break
            }
            if base.paragraph.firstLineHeadIndent != base.paragraph.headIndent { css += "; text-indent: \(px(base.paragraph.firstLineHeadIndent - base.paragraph.headIndent))" }
            if base.paragraph.minimumLineHeight > 0 { css += "; line-height: \(px(base.paragraph.minimumLineHeight))" }
            css += "; font: \(px(base.size)) \(base.fontName)"
            if let c = base.foreground, c.byteComponents != (0, 0, 0) { css += "; color: \(hex(c))" }
            if !paragraphClasses.contains(css) { paragraphClasses.append(css) }
            let p = paragraphClasses.firstIndex(of: css)! + 1
            body += "<p class=\"p\(p)\">"
            if paragraph.isEmpty { body += "<br>" }
            var openLink: String? = nil
            for run in paragraph {
                let s = run.style
                if openLink != s.link {
                    if openLink != nil { body += "</a>" }
                    openLink = s.link
                    if let link = s.link { body += "<a href=\"\(escape(link))\">" }
                }
                var span = ""
                if s.fontName != base.fontName || s.size != base.size { span += "font: \(px(s.size)) \(s.fontName); " }
                if s.foreground != base.foreground, let c = s.foreground { span += "color: \(hex(c)); " }
                if let c = s.background { span += "background-color: \(hex(c)); " }
                if s.underline != 0 && s.strikethrough != 0 { span += "text-decoration: underline line-through; " }
                else if s.underline != 0 { span += "text-decoration: underline; " }
                else if s.strikethrough != 0 { span += "text-decoration: line-through; " }
                if s.kern != 0 { span += "letter-spacing: \(px(s.kern)); " }
                if span.hasSuffix("; ") { span.removeLast(2) }
                var text = escape(run.text).replacingAll("\u{2028}", with: "<br>\n")
                if s.bold { text = "<b>\(text)</b>" }
                if s.italic { text = "<i>\(text)</i>" }
                if s.superscript > 0 { text = "<sup>\(text)</sup>" } else if s.superscript < 0 { text = "<sub>\(text)</sub>" }
                if !span.isEmpty {
                    if !spanClasses.contains(span) { spanClasses.append(span) }
                    text = "<span class=\"s\(spanClasses.firstIndex(of: span)! + 1)\">\(text)</span>"
                }
                body += text
            }
            if openLink != nil { body += "</a>" }
            body += "</p>\n"
        }
        var out = "<!DOCTYPE html PUBLIC \"-//W3C//DTD HTML 4.01//EN\" \"http://www.w3.org/TR/html4/strict.dtd\">\n<html>\n<head>\n"
        out += "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">\n<meta http-equiv=\"Content-Style-Type\" content=\"text/css\">\n"
        out += "<title>\(escape(document.info["title"] ?? ""))</title>\n<meta name=\"Generator\" content=\"\(generator)\">\n"
        for key in ["author", "subject", "keywords", "comment", "company", "copyright"] {
            if let value = document.info[key] { out += "<meta name=\"\(key.capitalizedFirst)\" content=\"\(escape(value))\">\n" }
        }
        out += "<style type=\"text/css\">\n"
        for (i, css) in paragraphClasses.enumerated() { out += "p.p\(i + 1) {\(css)}\n" }
        for (i, css) in spanClasses.enumerated() { out += "span.s\(i + 1) {\(css)}\n" }
        out += "</style>\n</head>\n<body>\n" + body + "</body>\n</html>\n"
        return out
    }

    static func px(_ v: Double) -> String {
        "\((v * 10).rounded() / 10)px"
    }

    static func hex(_ c: RichTextColor) -> String {
        let (r, g, b) = c.byteComponents
        func two(_ v: Int) -> String { let s = String(v, radix: 16); return s.count == 1 ? "0" + s : s }
        return "#" + two(r) + two(g) + two(b)
    }

    /// Text with the characters markup gives meaning to escaped.
    public static func escape(_ s: String) -> String {
        var out = ""
        for ch in s {
            switch ch {
            case "&": out += "&amp;"
            case "<": out += "&lt;"
            case ">": out += "&gt;"
            case "\"": out += "&quot;"
            case "\u{A0}": out += "&nbsp;"
            default: out.append(ch)
            }
        }
        return out
    }
}

private extension String {
    var trimmedQuotes: String {
        var s = Substring(self)
        let blanks: Set<Character> = [" ", "\t", "\n", "\r", "'", "\""]
        while let c = s.first, blanks.contains(c) { s.removeFirst() }
        while let c = s.last, blanks.contains(c) { s.removeLast() }
        return String(s)
    }
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
    func replacingAll(_ target: String, with replacement: String) -> String {
        split(separator: Character(target), omittingEmptySubsequences: false).joined(separator: replacement)
    }
}
