#if os(macOS)
import Foundation
import CoreGraphics
import AppKitPrivate

// Attributed strings as documents. Rich Text Format and HTML are read and
// written by RichTextFormat and HTMLTextFormat over a neutral model; this
// file turns the model into fonts, colors and paragraph styles and back.
// RTFD is a directory holding TXT.rtf and the attachments' files; its flat
// form is the file wrapper's serialized representation. Plain text is read
// in the encoding the options give, or UTF-8, or ISO Latin 1. The document
// attributes of a read follow what the system gives for Rich Text Format
// (macOS 27.0.1), pinned by TextDocumentTests.

typealias DocKey = NSAttributedString.DocumentAttributeKey
typealias OptionKey = NSAttributedString.DocumentReadingOptionKey

private let documentTypeKey = DocKey(rawValue: "DocumentType")
private let encodingKey = DocKey(rawValue: "CharacterEncoding")
private let fileTypeKey = DocKey(rawValue: "UTI")
private let paperSizeKey = DocKey(rawValue: "PaperSize")
private let leftMarginKey = DocKey(rawValue: "LeftMargin")
private let rightMarginKey = DocKey(rawValue: "RightMargin")
private let topMarginKey = DocKey(rawValue: "TopMargin")
private let bottomMarginKey = DocKey(rawValue: "BottomMargin")
private let tabIntervalKey = DocKey(rawValue: "DefaultTabInterval")
private let hyphenationKey = DocKey(rawValue: "HyphenationFactor")
private let cocoaVersionKey = DocKey(rawValue: "CocoaRTFVersion")
private let backgroundKey = DocKey(rawValue: "BackgroundColor")
private let viewModeKey = DocKey(rawValue: "ViewMode")
private let viewZoomKey = DocKey(rawValue: "ViewZoom")
private let readOnlyKey = DocKey(rawValue: "ReadOnly")
private let textScalingKey = DocKey(rawValue: "TextScaling")
private let screenFontsKey = DocKey(rawValue: "UsesScreenFonts")
/// The information keys of a document and their names in the model.
private let infoKeys: [(DocKey, String)] = [
    (DocKey(rawValue: "NSTitleDocumentAttribute"), "title"), (DocKey(rawValue: "NSAuthorDocumentAttribute"), "author"),
    (DocKey(rawValue: "NSSubjectDocumentAttribute"), "subject"), (DocKey(rawValue: "NSCommentDocumentAttribute"), "comment"),
    (DocKey(rawValue: "NSCompanyDocumentAttribute"), "company"), (DocKey(rawValue: "NSCopyrightDocumentAttribute"), "copyright"),
    (DocKey(rawValue: "NSEditorDocumentAttribute"), "editor"), (DocKey(rawValue: "NSCategoryDocumentAttribute"), "category"),
]
private let keywordsKey = DocKey(rawValue: "NSKeywordsDocumentAttribute")

private let plainType = "NSPlainText", rtfType = "NSRTF", rtfdType = "NSRTFD", htmlType = "NSHTML"
private let superscriptKey = NSAttributedString.Key("NSSuperScript")
private let adaptiveGlyphKey = NSAttributedString.Key("CTAdaptiveImageProvider")
private let linkKey = NSAttributedString.Key("NSLink")
private let shadowKey = NSAttributedString.Key("NSShadow")
private let strokeKey = NSAttributedString.Key("NSStrokeWidth")

/// The type identifiers of the documents read, in the order the system lists them.
/// QUIRK: textTypes and textUnfilteredTypes are the same 19 entries; observed on macOS 27.0.1, pinned by TextDocumentTests.
private let documentReadableTypes = ["public.plain-text", "public.rtf", "com.apple.rtfd", "public.html", "public.xml", "com.apple.webarchive",
                             "com.microsoft.word.doc", "com.microsoft.word.wordml", "org.openxmlformats.wordprocessingml.document",
                             "org.oasis-open.opendocument.text", "com.apple.traditional-mac-plain-text", "com.microsoft.word.dot",
                             "org.openxmlformats.wordprocessingml.document.macroenabled", "org.openxmlformats.wordprocessingml.template",
                             "org.openxmlformats.wordprocessingml.template.macroenabled", "org.oasis-open.opendocument.text-template",
                             "org.openoffice.text", "org.openoffice.text-template", "dyn.agk81gvn2nu"]

enum TextDocuments {
    static func failure(_ code: Int) -> NSError { NSError(domain: NSCocoaErrorDomain, code: code) }

    /// A document type given as a string or as a document type value.
    static func typeName(_ value: Any?) -> String? {
        if let type = value as? NSAttributedString.DocumentType { return type.rawValue }
        return value as? String
    }

    // MARK: The model and attributed strings

    static func color(_ c: RichTextColor) -> NSColor { NSColor(srgbRed: c.red, green: c.green, blue: c.blue, alpha: 1) }

    static func richColor(_ value: Any?) -> RichTextColor? {
        guard let color = value as? NSColor else { return nil }
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let converted = color.cgColor.converted(to: space, intent: .defaultIntent, options: nil), let c = converted.components, c.count >= 3 else {
            return nil
        }
        return RichTextColor(red: Double(c[0]), green: Double(c[1]), blue: Double(c[2]))
    }

    static func alignment(_ a: RichTextAlignment) -> NSTextAlignment {
        switch a {
        case .left: return .left
        case .right: return .right
        case .center: return .center
        case .justified: return .justified
        case .natural: return .natural
        }
    }

    static func richAlignment(_ a: NSTextAlignment) -> RichTextAlignment {
        switch a {
        case .left: return .left
        case .right: return .right
        case .center: return .center
        case .justified: return .justified
        default: return .natural
        }
    }

    static func font(for style: RichTextStyle) -> NSFont {
        var font = NSFont.font(withName: style.fontName, size: style.size) ?? NSFont.font(withName: "Helvetica", size: style.size)!
        let manager = NSFontManager.shared
        if style.bold { font = manager.convert(font, toHaveTrait: .boldFontMask) }
        if style.italic { font = manager.convert(font, toHaveTrait: .italicFontMask) }
        return font
    }

    static func paragraphStyle(_ p: RichTextParagraph) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment(p.alignment)
        style.firstLineHeadIndent = p.firstLineHeadIndent
        style.headIndent = p.headIndent
        style.tailIndent = p.tailIndent
        style.paragraphSpacingBefore = p.spacingBefore
        style.paragraphSpacing = p.spacingAfter
        style.lineSpacing = p.lineSpacing
        style.minimumLineHeight = p.minimumLineHeight
        style.maximumLineHeight = p.maximumLineHeight
        style.lineHeightMultiple = p.lineHeightMultiple
        if !p.tabStops.isEmpty {
            style.tabStops = p.tabStops.map { stop in
                let kind: NSTextAlignment = stop.kind == 1 ? .center : (stop.kind == 2 ? .right : .left)
                return NSTextTab(textAlignment: kind, location: stop.location, options: [:])
            }
        }
        if let rtl = p.rightToLeft { style.baseWritingDirection = rtl ? .rightToLeft : .leftToRight }
        return style
    }

    static func richParagraph(_ style: NSParagraphStyle?) -> RichTextParagraph {
        var p = RichTextParagraph()
        guard let style else { return p }
        p.alignment = richAlignment(style.alignment)
        p.firstLineHeadIndent = style.firstLineHeadIndent
        p.headIndent = style.headIndent
        p.tailIndent = style.tailIndent
        p.spacingBefore = style.paragraphSpacingBefore
        p.spacingAfter = style.paragraphSpacing
        p.lineSpacing = style.lineSpacing
        p.minimumLineHeight = style.minimumLineHeight
        p.maximumLineHeight = style.maximumLineHeight
        p.lineHeightMultiple = style.lineHeightMultiple
        p.tabStops = style.tabStops.map { tab in
            (tab.location, tab.alignment == .center ? 1 : (tab.alignment == .right ? 2 : 0))
        }
        switch style.baseWritingDirection {
        case .rightToLeft: p.rightToLeft = true
        case .leftToRight: p.rightToLeft = false
        default: p.rightToLeft = nil
        }
        return p
    }

    /// The attributes of a run of the model.
    static func attributes(for style: RichTextStyle) -> [NSAttributedString.Key: Any] {
        var a: [NSAttributedString.Key: Any] = [.font: font(for: style), .paragraphStyle: paragraphStyle(style.paragraph)]
        if let c = style.foreground { a[.foregroundColor] = color(c) }
        if let c = style.background { a[.backgroundColor] = color(c) }
        if style.underline != 0 { a[.underlineStyle] = style.underline }
        if style.strikethrough != 0 { a[.strikethroughStyle] = style.strikethrough }
        if style.superscript != 0 { a[superscriptKey] = style.superscript }
        if style.baselineOffset != 0 { a[.baselineOffset] = style.baselineOffset }
        if style.kern != 0 { a[.kern] = style.kern }
        if let link = style.link { a[linkKey] = URL(string: link) ?? link as Any }
        if style.shadow { a[shadowKey] = NSShadow() }
        if style.outline { a[strokeKey] = 3.0 }
        return a
    }

    /// The style of a run of attributes.
    static func style(for a: [NSAttributedString.Key: Any]) -> RichTextStyle {
        var s = RichTextStyle()
        let font = a[.font] as? NSFont ?? NSFont.font(withName: "Helvetica", size: 12)!
        s.fontName = font.fontName
        s.size = font.pointSize
        let traits = NSFontManager.shared.traits(of: font)
        s.bold = traits.contains(.boldFontMask)
        s.italic = traits.contains(.italicFontMask)
        s.foreground = richColor(a[.foregroundColor])
        s.background = richColor(a[.backgroundColor])
        s.underline = (a[.underlineStyle] as? Int) ?? 0
        s.strikethrough = (a[.strikethroughStyle] as? Int) ?? 0
        s.superscript = (a[superscriptKey] as? Int) ?? 0
        s.baselineOffset = Double((a[.baselineOffset] as? CGFloat) ?? (a[.baselineOffset] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0)
        s.kern = Double((a[.kern] as? NSNumber)?.doubleValue ?? 0)
        if let url = a[linkKey] as? URL { s.link = url.absoluteString } else if let link = a[linkKey] as? String { s.link = link }
        s.shadow = a[shadowKey] != nil
        s.outline = ((a[strokeKey] as? NSNumber)?.doubleValue ?? 0) != 0
        s.paragraph = richParagraph(a[.paragraphStyle] as? NSParagraphStyle)
        return s
    }

    /// The model's runs as an attributed string; attachment characters take the files of the directory.
    static func string(from document: RichTextDocument, files: [String: FileWrapper] = [:]) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for run in document.runs {
            var attributes = attributes(for: run.style)
            if let name = run.style.attachment {
                let attachment = NSTextAttachment(fileWrapper: files[name])
                attributes[.attachment] = attachment
            }
            result.append(NSAttributedString(string: run.text.replacingOccurrences(of: "\r\n", with: "\n"), attributes: attributes))
        }
        return result
    }

    /// The range of the string as the model; attachments are named and gathered for a directory when asked.
    static func document(from string: NSAttributedString, range: NSRange, attachments: inout [(String, NSTextAttachment)], keepAttachments: Bool) -> RichTextDocument {
        var document = RichTextDocument()
        let text = string.string as NSString
        string.enumerateAttributes(in: range, options: []) { a, r, _ in
            var style = style(for: a)
            var piece = text.substring(with: r)
            if let attachment = a[.attachment] as? NSTextAttachment {
                if keepAttachments {
                    let name = attachmentName(attachment, index: attachments.count + 1, taken: attachments.map { $0.0 })
                    attachments.append((name, attachment))
                    style.attachment = name
                    piece = "\u{FFFC}"
                } else {
                    piece = piece.replacingOccurrences(of: "\u{FFFC}", with: "")
                }
            }
            if !piece.isEmpty { document.runs.append(RichTextRun(text: piece, style: style)) }
        }
        return document
    }

    static func attachmentName(_ attachment: NSTextAttachment, index: Int, taken: [String]) -> String {
        var name = attachment.fileWrapper?.preferredFilename ?? attachment.fileWrapper?.filename ?? "Attachment\(index == 1 ? "" : " \(index)").png"
        if name.isEmpty || name == "TXT.rtf" { name = "Attachment \(index)" }
        var unique = name, n = 2
        while taken.contains(unique) { unique = "\(n)_\(name)"; n += 1 }
        return unique
    }

    static func attachmentWrapper(_ attachment: NSTextAttachment, name: String) -> FileWrapper {
        if let wrapper = attachment.fileWrapper, wrapper.isRegularFile, let contents = wrapper.regularFileContents {
            let copy = FileWrapper(regularFileWithContents: contents)
            copy.preferredFilename = name
            return copy
        }
        if let wrapper = attachment.fileWrapper, wrapper.isDirectory {
            return wrapper
        }
        var data = attachment.contents ?? Data()
        if data.isEmpty, let image = attachment.image, let tiff = image.tiffRepresentation { data = tiff }
        let wrapper = FileWrapper(regularFileWithContents: data)
        wrapper.preferredFilename = name
        return wrapper
    }

    // MARK: Document attributes

    /// The document attributes the system reports for a document of the format, with the model's header settings.
    /// QUIRK: a read gives US Letter paper, 90 point side margins, 72 point top and bottom ones and 36 point tabs unless the
    /// document sets them; observed on macOS 27.0.1 for Rich Text Format, pinned by TextDocumentTests.
    static func attributes(of document: RichTextDocument, type: String, uti: String) -> [DocKey: Any] {
        var a: [DocKey: Any] = [documentTypeKey: type, fileTypeKey: uti]
        a[paperSizeKey] = NSValue(size: NSSize(width: document.paperWidth ?? 612, height: document.paperHeight ?? 792))
        a[leftMarginKey] = document.leftMargin ?? 90
        a[rightMarginKey] = document.rightMargin ?? 90
        a[topMarginKey] = document.topMargin ?? 72
        a[bottomMarginKey] = document.bottomMargin ?? 72
        a[tabIntervalKey] = document.defaultTabInterval ?? 36
        a[hyphenationKey] = document.hyphenationFactor ?? 0
        a[textScalingKey] = 0
        a[screenFontsKey] = 0
        if type != htmlType { a[cocoaVersionKey] = document.cocoaVersion ?? 80 }
        if let c = document.backgroundColor { a[backgroundKey] = color(c) }
        if let v = document.viewKind { a[viewModeKey] = v }
        if let v = document.viewScale { a[viewZoomKey] = v }
        if let v = document.readOnly { a[readOnlyKey] = v ? 1 : 0 }
        for (key, name) in infoKeys { if let v = document.info[name] { a[key] = v } }
        if let words = document.info["keywords"] { a[keywordsKey] = words.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }
        return a
    }

    static func apply(_ a: [DocKey: Any], to document: inout RichTextDocument) {
        if let size = (a[paperSizeKey] as? NSValue)?.sizeValue { document.paperWidth = size.width; document.paperHeight = size.height }
        func number(_ key: DocKey) -> Double? { (a[key] as? NSNumber)?.doubleValue }
        document.leftMargin = number(leftMarginKey)
        document.rightMargin = number(rightMarginKey)
        document.topMargin = number(topMarginKey)
        document.bottomMargin = number(bottomMarginKey)
        document.defaultTabInterval = number(tabIntervalKey)
        document.hyphenationFactor = number(hyphenationKey)
        document.viewKind = (a[viewModeKey] as? NSNumber)?.intValue
        document.viewScale = (a[viewZoomKey] as? NSNumber)?.intValue
        if let v = (a[readOnlyKey] as? NSNumber)?.intValue { document.readOnly = v > 0 }
        document.backgroundColor = richColor(a[backgroundKey])
        for (key, name) in infoKeys { if let v = a[key] as? String { document.info[name] = v } }
        if let words = a[keywordsKey] as? [String] { document.info["keywords"] = words.joined(separator: ", ") }
    }

    // MARK: Reading

    /// The document type the options name, by type or by type identifier.
    static func requestedType(_ options: [OptionKey: Any]) -> String? {
        if let type = typeName(options[OptionKey(rawValue: "DocumentType")]) { return type }
        switch options[OptionKey(rawValue: "UTI")] as? String {
        case "public.rtf": return rtfType
        case "com.apple.rtfd", "com.apple.flat-rtfd": return rtfdType
        case "public.html": return htmlType
        case "public.plain-text", "public.utf8-plain-text", "public.text": return plainType
        case let other?: return other
        case nil: return nil
        }
    }

    /// The type of the data, by its first bytes.
    static func sniff(_ data: Data) -> String {
        let head = String(decoding: data.prefix(512), as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if head.hasPrefix("{\\rtf") { return rtfType }
        if FileWrapper(serializedRepresentation: data)?.isDirectory == true { return rtfdType }
        if head.hasPrefix("<!doctype html") || head.hasPrefix("<html") || head.contains("<html") || head.contains("<body") { return htmlType }
        return plainType
    }

    static func read(_ data: Data, options: [OptionKey: Any]) throws -> (NSAttributedString, [DocKey: Any]) {
        let type = requestedType(options) ?? sniff(data)
        switch type {
        case rtfType:
            guard let document = RichTextFormat.read(Array(data)) else { throw failure(NSFileReadCorruptFileError) }
            return (string(from: document), attributes(of: document, type: rtfType, uti: "public.rtf"))
        case rtfdType:
            guard let wrapper = FileWrapper(serializedRepresentation: data) else { throw failure(NSFileReadCorruptFileError) }
            return try read(wrapper)
        case htmlType:
            let encoding = (options[OptionKey(rawValue: "CharacterEncoding")] as? NSNumber).map { String.Encoding(rawValue: $0.uintValue) } ?? .utf8
            guard let markup = String(data: data, encoding: encoding) ?? String(data: data, encoding: .isoLatin1) else { throw failure(NSFileReadCorruptFileError) }
            let document = HTMLTextFormat.read(markup)
            var a = attributes(of: document, type: htmlType, uti: "public.html")
            a[encodingKey] = encoding.rawValue
            return (string(from: document), a)
        case plainType:
            return try readPlain(data, options: options)
        default:
            throw failure(NSFileReadCorruptFileError)
        }
    }

    static func readPlain(_ data: Data, options: [OptionKey: Any]) throws -> (NSAttributedString, [DocKey: Any]) {
        let requested = (options[OptionKey(rawValue: "CharacterEncoding")] as? NSNumber).map { String.Encoding(rawValue: $0.uintValue) }
        var encoding = requested ?? .utf8
        if requested == nil {
            if data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF]) { encoding = .utf16 }
        }
        var text = String(data: data, encoding: encoding)
        if text == nil, requested == nil {
            encoding = .isoLatin1
            text = String(data: data, encoding: encoding)
        }
        guard let text else { throw failure(NSFileReadInapplicableStringEncodingError) }
        let defaults = options[OptionKey(rawValue: "DefaultAttributes")] as? [NSAttributedString.Key: Any]
        var attributes = defaults ?? [:]
        if attributes[.font] == nil { attributes[.font] = NSFont.font(withName: "Helvetica", size: 12)! }
        if attributes[.paragraphStyle] == nil { attributes[.paragraphStyle] = NSParagraphStyle.default }
        let result = NSAttributedString(string: text, attributes: attributes)
        var a = TextDocuments.attributes(of: RichTextDocument(), type: plainType, uti: "public.plain-text")
        a[encodingKey] = encoding.rawValue
        a[cocoaVersionKey] = nil
        return (result, a)
    }

    static func read(_ wrapper: FileWrapper) throws -> (NSAttributedString, [DocKey: Any]) {
        guard wrapper.isDirectory, let files = wrapper.fileWrappers else {
            if let contents = wrapper.regularFileContents { return try read(contents, options: [:]) }
            throw failure(NSFileReadCorruptFileError)
        }
        guard let text = files["TXT.rtf"]?.regularFileContents, let document = RichTextFormat.read(Array(text)) else {
            throw failure(NSFileReadCorruptFileError)
        }
        return (string(from: document, files: files), attributes(of: document, type: rtfdType, uti: "com.apple.rtfd"))
    }

    // MARK: Writing

    static func write(_ string: NSAttributedString, range: NSRange, attributes a: [DocKey: Any]) throws -> Data {
        let type = typeName(a[documentTypeKey]) ?? fileType(a[fileTypeKey] as? String) ?? plainType
        switch type {
        case rtfType:
            var ignored: [(String, NSTextAttachment)] = []
            var document = document(from: string, range: range, attachments: &ignored, keepAttachments: false)
            apply(a, to: &document)
            return Data(RichTextFormat.write(document))
        case rtfdType:
            guard let data = try wrapper(string, range: range, attributes: a).serializedRepresentation else { throw failure(NSFileWriteUnknownError) }
            return data
        case htmlType:
            var ignored: [(String, NSTextAttachment)] = []
            var document = document(from: string, range: range, attachments: &ignored, keepAttachments: false)
            apply(a, to: &document)
            let html = HTMLTextFormat.write(document)
            let encoding = (a[encodingKey] as? NSNumber).map { String.Encoding(rawValue: $0.uintValue) } ?? .utf8
            guard let data = html.data(using: encoding, allowLossyConversion: true) else { throw failure(NSFileWriteInapplicableStringEncodingError) }
            return data
        case plainType:
            let text = (string.string as NSString).substring(with: range)
            let encoding = (a[encodingKey] as? NSNumber).map { String.Encoding(rawValue: $0.uintValue) } ?? .utf8
            guard let data = text.data(using: encoding) else { throw failure(NSFileWriteInapplicableStringEncodingError) }
            return data
        default:
            throw failure(NSFileWriteUnknownError)
        }
    }

    static func fileType(_ uti: String?) -> String? {
        switch uti {
        case "public.rtf"?: return rtfType
        case "com.apple.rtfd"?, "com.apple.flat-rtfd"?: return rtfdType
        case "public.html"?: return htmlType
        case "public.plain-text"?, "public.utf8-plain-text"?: return plainType
        case let other?: return other
        default: return nil
        }
    }

    static func wrapper(_ string: NSAttributedString, range: NSRange, attributes a: [DocKey: Any]) throws -> FileWrapper {
        let type = typeName(a[documentTypeKey]) ?? fileType(a[fileTypeKey] as? String) ?? plainType
        guard type == rtfdType else { return FileWrapper(regularFileWithContents: try write(string, range: range, attributes: a)) }
        var attachments: [(String, NSTextAttachment)] = []
        var document = document(from: string, range: range, attachments: &attachments, keepAttachments: true)
        apply(a, to: &document)
        var files: [String: FileWrapper] = [:]
        let text = FileWrapper(regularFileWithContents: Data(RichTextFormat.write(document)))
        text.preferredFilename = "TXT.rtf"
        files["TXT.rtf"] = text
        for (name, attachment) in attachments {
            let file = attachmentWrapper(attachment, name: name)
            file.preferredFilename = name
            files[name] = file
        }
        return FileWrapper(directoryWithFileWrappers: files)
    }
}

/// Puts a document's attributes where the caller asked for them.
private func give(_ attributes: [DocKey: Any], to pointer: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
    pointer?.pointee = attributes.reduce(into: [String: Any]()) { $0[$1.key.rawValue] = $1.value } as NSDictionary
}

@objc(NSAttributedStringDocumentFormats) @implementation
extension NSAttributedString {
    /// Reads the file at the URL: a directory as RTFD, a file by its type.
    @objc(initWithURL:options:documentAttributes:error:)
    convenience init(url: URL, options: [NSAttributedString.DocumentReadingOptionKey: Any] = [:],
                     documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) throws {
        let wrapper = try FileWrapper(url: url, options: .immediate)
        let read = try wrapper.isDirectory ? TextDocuments.read(wrapper) : TextDocuments.read(wrapper.regularFileContents ?? Data(), options: options)
        give(read.1, to: dict)
        self.init(attributedString: read.0)
    }

    /// Reads the data.
    @objc(initWithData:options:documentAttributes:error:)
    convenience init(data: Data, options: [NSAttributedString.DocumentReadingOptionKey: Any] = [:],
                     documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) throws {
        let read = try TextDocuments.read(data, options: options)
        give(read.1, to: dict)
        self.init(attributedString: read.0)
    }

    /// The range as a document.
    @objc(dataFromRange:documentAttributes:error:)
    func data(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) throws -> Data {
        try TextDocuments.write(self, range: range, attributes: dict)
    }

    /// The range as a file wrapper.
    @objc(fileWrapperFromRange:documentAttributes:error:)
    func fileWrapper(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) throws -> FileWrapper {
        try TextDocuments.wrapper(self, range: range, attributes: dict)
    }
}

@objc(NSMutableAttributedStringDocumentFormats) @implementation
extension NSMutableAttributedString {
    /// Adds the file's text at the end.
    /// QUIRK: the text read is appended to what the string holds, not put in its place; observed on macOS 27.0.1,
    /// pinned by TextDocumentTests.
    @objc(readFromURL:options:documentAttributes:error:)
    func read(from url: URL, options opts: [NSAttributedString.DocumentReadingOptionKey: Any] = [:],
              documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) throws {
        let wrapper = try FileWrapper(url: url, options: .immediate)
        let read = try wrapper.isDirectory ? TextDocuments.read(wrapper) : TextDocuments.read(wrapper.regularFileContents ?? Data(), options: opts)
        give(read.1, to: dict)
        append(read.0)
    }

    /// Adds the data's text at the end, as reading a file does.
    @objc(readFromData:options:documentAttributes:error:)
    func read(from data: Data, options opts: [NSAttributedString.DocumentReadingOptionKey: Any] = [:],
              documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) throws {
        let read = try TextDocuments.read(data, options: opts)
        give(read.1, to: dict)
        append(read.0)
    }
}

@objc(NSAttributedStringKitAdditions) @implementation
extension NSAttributedString {
    /// Whether an attachment is in the range.
    @objc(containsAttachmentsInRange:) func containsAttachments(in range: NSRange) -> Bool {
        var found = false
        enumerateAttribute(.attachment, in: range, options: []) { value, _, stop in
            if value != nil { found = true; stop.pointee = true }
        }
        return found
    }

    /// Whether an attachment or an adaptive image glyph is in the range.
    @objc(prefersRTFDInRange:) func prefersRTFD(in range: NSRange) -> Bool {
        if containsAttachments(in: range) { return true }
        var found = false
        enumerateAttribute(adaptiveGlyphKey, in: range, options: []) { value, _, stop in
            if value != nil { found = true; stop.pointee = true }
        }
        return found
    }
}

@objc(NSAttributedStringAttributeFixing) @implementation
extension NSMutableAttributedString {
    /// Fixes fonts, paragraph styles and attachments.
    @objc(fixAttributesInRange:) func fixAttributes(in range: NSRange) {
        fixFontAttribute(in: range)
        fixParagraphStyleAttribute(in: range)
        fixAttachmentAttribute(in: range)
    }
}

@objc(NSAttributedStringAppKitAttributeFixing) @implementation
extension NSMutableAttributedString {
    /// Gives characters a font that has glyphs for them: the font's own cascade, as CoreText finds it.
    @objc(fixFontAttributeInRange:) func fixFontAttribute(in range: NSRange) {
        let text = string as NSString
        var fixes: [(NSRange, NSFont)] = []
        enumerateAttribute(.font, in: range, options: []) { value, run, _ in
            guard let font = value as? NSFont else { return }
            let ct = coreTextFont(font)
            var index = run.location
            while index < NSMaxRange(run) {
                let composed = text.rangeOfComposedCharacterSequence(at: index)
                let piece = text.substring(with: composed)
                var units = Array(piece.utf16)
                var glyphs = [CGGlyph](repeating: 0, count: units.count)
                let covered = CTFontGetGlyphsForCharacters(ct, &units, &glyphs, units.count)
                let isControl = units.count == 1 && (units[0] < 0x20 || units[0] == 0xFFFC || units[0] == 0x2028 || units[0] == 0x2029)
                if !covered && !isControl {
                    let other = CTFontCreateForString(ct, piece as CFString, CFRange(location: 0, length: (piece as NSString).length))
                    let name = CTFontCopyPostScriptName(other) as String
                    if name != font.fontName, let replacement = NSFont.font(withName: name, size: font.pointSize) { fixes.append((composed, replacement)) }
                }
                index = NSMaxRange(composed)
            }
        }
        for (r, f) in fixes { addAttribute(.font, value: f, range: r) }
    }

    /// Each paragraph takes the paragraph style of its first character.
    @objc(fixParagraphStyleAttributeInRange:) func fixParagraphStyleAttribute(in range: NSRange) {
        let text = string as NSString
        guard length > 0 else { return }
        var location = range.location
        let end = min(NSMaxRange(range), length)
        repeat {
            let paragraph = text.paragraphRange(for: NSRange(location: min(location, length - 1), length: 0))
            let first = attribute(.paragraphStyle, at: paragraph.location, effectiveRange: nil)
            var whole = NSRange()
            let here = attribute(.paragraphStyle, at: paragraph.location, longestEffectiveRange: &whole, in: paragraph)
            if !(whole.location == paragraph.location && whole.length == paragraph.length) || (here as AnyObject?) !== (first as AnyObject?) {
                if let first { addAttribute(.paragraphStyle, value: first, range: paragraph) } else { removeAttribute(.paragraphStyle, range: paragraph) }
            }
            location = NSMaxRange(paragraph)
        } while location < end
    }

    /// An attachment stays only on the attachment character.
    @objc(fixAttachmentAttributeInRange:) func fixAttachmentAttribute(in range: NSRange) {
        let text = string as NSString
        var stray: [NSRange] = []
        enumerateAttribute(.attachment, in: range, options: []) { value, run, _ in
            guard value != nil else { return }
            for i in run.location..<NSMaxRange(run) where text.character(at: i) != 0xFFFC { stray.append(NSRange(location: i, length: 1)) }
        }
        for r in stray { removeAttribute(.attachment, range: r) }
    }
}

@objc(NSAttributedStringAppKitDocumentFormats) @implementation
extension NSAttributedString {
    @objc(initWithRTF:documentAttributes:) convenience init?(rtf data: Data, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        guard let read = try? TextDocuments.read(data, options: [.init(rawValue: "DocumentType"): rtfType]) else { return nil }
        give(read.1, to: dict)
        self.init(attributedString: read.0)
    }

    @objc(initWithRTFD:documentAttributes:) convenience init?(rtfd data: Data, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        guard let read = try? TextDocuments.read(data, options: [.init(rawValue: "DocumentType"): rtfdType]) else { return nil }
        give(read.1, to: dict)
        self.init(attributedString: read.0)
    }

    @objc(initWithHTML:documentAttributes:) convenience init?(html data: Data, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        self.init(html: data, options: [:], documentAttributes: dict)
    }

    @objc(initWithHTML:baseURL:documentAttributes:) convenience init?(html data: Data, baseURL base: URL, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        self.init(html: data, options: [.init(rawValue: "BaseURL"): base], documentAttributes: dict)
    }

    /// Word documents are not read.
    @objc(initWithDocFormat:documentAttributes:) convenience init?(docFormat data: Data, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        return nil
    }

    @objc(initWithHTML:options:documentAttributes:) convenience init?(html data: Data, options: [NSAttributedString.DocumentReadingOptionKey: Any] = [:], documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        var all = options
        all[.init(rawValue: "DocumentType")] = htmlType
        guard let read = try? TextDocuments.read(data, options: all) else { return nil }
        let base = options[.init(rawValue: "BaseURL")] as? URL
        let result = NSMutableAttributedString(attributedString: read.0)
        if let base {
            result.enumerateAttribute(linkKey, in: NSRange(location: 0, length: result.length), options: []) { value, range, _ in
                let text = (value as? URL)?.relativeString ?? (value as? String)
                if let text, let resolved = URL(string: text, relativeTo: base)?.absoluteURL { result.addAttribute(linkKey, value: resolved, range: range) }
            }
        }
        give(read.1, to: dict)
        self.init(attributedString: result)
    }

    @objc(initWithRTFDFileWrapper:documentAttributes:) convenience init?(rtfdFileWrapper wrapper: FileWrapper, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        guard let read = try? TextDocuments.read(wrapper) else { return nil }
        give(read.1, to: dict)
        self.init(attributedString: read.0)
    }

    @objc(RTFFromRange:documentAttributes:) func rtf(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) -> Data? {
        var all = dict
        all[documentTypeKey] = rtfType
        return try? TextDocuments.write(self, range: range, attributes: all)
    }

    @objc(RTFDFromRange:documentAttributes:) func rtfd(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) -> Data? {
        var all = dict
        all[documentTypeKey] = rtfdType
        return try? TextDocuments.write(self, range: range, attributes: all)
    }

    @objc(RTFDFileWrapperFromRange:documentAttributes:) func rtfdFileWrapper(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) -> FileWrapper? {
        var all = dict
        all[documentTypeKey] = rtfdType
        return try? TextDocuments.wrapper(self, range: range, attributes: all)
    }

    /// Word documents are not written.
    @objc(docFormatFromRange:documentAttributes:) func docFormat(from range: NSRange, documentAttributes dict: [NSAttributedString.DocumentAttributeKey: Any] = [:]) -> Data? { nil }
}

@objc(NSAttributedStringAppKitAdditions) @implementation
extension NSAttributedString {
    /// Everything but the paragraph style, at the start of the range.
    @objc(fontAttributesInRange:) func fontAttributes(in range: NSRange) -> [NSAttributedString.Key: Any] {
        guard length > 0 else { return [:] }
        var a = attributes(at: min(range.location, length - 1), effectiveRange: nil)
        a[.paragraphStyle] = nil
        return a
    }

    /// The paragraph style, at the start of the range.
    @objc(rulerAttributesInRange:) func rulerAttributes(in range: NSRange) -> [NSAttributedString.Key: Any] {
        guard length > 0, let style = attribute(.paragraphStyle, at: min(range.location, length - 1), effectiveRange: nil) else { return [:] }
        return [.paragraphStyle: style]
    }

    @objc(lineBreakBeforeIndex:withinRange:) func lineBreak(before location: UInt, within aRange: NSRange) -> UInt {
        UInt(TextWords.lineBreak(Array(string.utf16), before: Int(location), within: (aRange.location, aRange.length)) ?? NSNotFound)
    }

    @objc(lineBreakByHyphenatingBeforeIndex:withinRange:) func lineBreakByHyphenating(before location: UInt, within aRange: NSRange) -> UInt {
        let units = Array(string.utf16)
        let plain = TextWords.lineBreak(units, before: Int(location), within: (aRange.location, aRange.length))
        if let split = TextWords.hyphenationPoint(units, before: Int(location), within: (aRange.location, aRange.length)), split > (plain ?? -1) { return UInt(split) }
        return UInt(plain ?? NSNotFound)
    }

    @objc(doubleClickAtIndex:) func doubleClick(at location: UInt) -> NSRange {
        let word = TextWords.wordRange(Array(string.utf16), at: Int(location))
        return NSRange(location: word.location, length: word.length)
    }

    @objc(nextWordFromIndex:forward:) func nextWord(from location: UInt, forward isForward: Bool) -> UInt {
        let units = Array(string.utf16)
        return UInt(isForward ? TextWords.nextWord(units, from: Int(location)) : TextWords.previousWord(units, from: Int(location)))
    }

    /// The paragraphs around the location whose styles hold the block.
    @objc(rangeOfTextBlock:atIndex:) func range(of block: NSTextBlock, at location: UInt) -> NSRange {
        paragraphRun(at: Int(location)) { ($0?.textBlocks ?? []).contains { $0 === block } }
    }

    /// The paragraphs around the location whose styles hold a cell of the table.
    @objc(rangeOfTextTable:atIndex:) func range(of table: NSTextTable, at location: UInt) -> NSRange {
        paragraphRun(at: Int(location)) { ($0?.textBlocks ?? []).contains { ($0 as? NSTextTableBlock)?.table === table } }
    }

    /// The paragraphs around the location whose styles hold the list.
    @objc(rangeOfTextList:atIndex:) func range(of list: NSTextList, at location: UInt) -> NSRange {
        paragraphRun(at: Int(location)) { ($0?.textLists ?? []).contains { $0 === list } }
    }

    /// The list item's number: the list's start plus the items of the list before it at the same nesting.
    @objc(itemNumberInTextList:atIndex:) func itemNumber(in list: NSTextList, at index: UInt) -> Int {
        let location = Int(index)
        let whole = range(of: list, at: index)
        guard whole.location != NSNotFound else { return list.startingItemNumber }
        let text = string as NSString
        let target = text.paragraphRange(for: NSRange(location: min(location, max(length - 1, 0)), length: 0))
        let depth = ((attribute(.paragraphStyle, at: target.location, effectiveRange: nil) as? NSParagraphStyle)?.textLists.count) ?? 0
        var number = list.startingItemNumber
        var at = whole.location
        while at < target.location {
            let paragraph = text.paragraphRange(for: NSRange(location: at, length: 0))
            let lists = (attribute(.paragraphStyle, at: paragraph.location, effectiveRange: nil) as? NSParagraphStyle)?.textLists ?? []
            if lists.count == depth, lists.last === list { number += 1 }
            at = NSMaxRange(paragraph)
        }
        return number
    }

    @nonobjc private final func paragraphRun(at location: Int, matching test: (NSParagraphStyle?) -> Bool) -> NSRange {
        guard length > 0, location <= length else { return NSRange(location: NSNotFound, length: 0) }
        let text = string as NSString
        func style(_ i: Int) -> NSParagraphStyle? { attribute(.paragraphStyle, at: i, effectiveRange: nil) as? NSParagraphStyle }
        let here = text.paragraphRange(for: NSRange(location: min(location, length - 1), length: 0))
        guard test(style(here.location)) else { return NSRange(location: NSNotFound, length: 0) }
        var start = here.location, end = NSMaxRange(here)
        while start > 0 {
            let before = text.paragraphRange(for: NSRange(location: start - 1, length: 0))
            guard test(style(before.location)) else { break }
            start = before.location
        }
        while end < length {
            let after = text.paragraphRange(for: NSRange(location: end, length: 0))
            guard test(style(after.location)) else { break }
            end = NSMaxRange(after)
        }
        return NSRange(location: start, length: end - start)
    }
}

@objc(NSAttributedStringPasteboardAdditions) @implementation
extension NSAttributedString {
    @objc class var textTypes: [String] { documentReadableTypes }
    @objc class var textUnfilteredTypes: [String] { documentReadableTypes }
}

@objc(NSMutableAttributedStringAppKitAdditions) @implementation
extension NSMutableAttributedString {
    @nonobjc private final func stepScript(_ range: NSRange, by step: Int?) {
        var changes: [(NSRange, Int)] = []
        enumerateAttribute(NSAttributedString.Key("NSSuperScript"), in: range, options: []) { value, run, _ in
            let level = (value as? Int) ?? 0
            changes.append((run, step.map { level + $0 } ?? 0))
        }
        beginEditing()
        for (run, level) in changes {
            if level == 0 { removeAttribute(NSAttributedString.Key("NSSuperScript"), range: run) }
            else { addAttribute(NSAttributedString.Key("NSSuperScript"), value: level, range: run) }
        }
        endEditing()
    }

    @objc(superscriptRange:) func superscriptRange(_ range: NSRange) { stepScript(range, by: 1) }
    @objc(subscriptRange:) func subscriptRange(_ range: NSRange) { stepScript(range, by: -1) }
    @objc(unscriptRange:) func unscriptRange(_ range: NSRange) {
        stepScript(range, by: nil)
        removeAttribute(.baselineOffset, range: range)
    }

    /// Each font of the range takes the traits through the shared font manager.
    @objc(applyFontTraits:range:) func applyFontTraits(_ traitMask: NSFontTraitMask, range: NSRange) {
        var changes: [(NSRange, NSFont)] = []
        enumerateAttribute(.font, in: range, options: []) { value, run, _ in
            let font = value as? NSFont ?? NSFont.font(withName: "Helvetica", size: 12)!
            var converted = font
            let manager = NSFontManager.shared
            for bit in [NSFontTraitMask.boldFontMask, .unboldFontMask, .italicFontMask, .unitalicFontMask, .narrowFontMask, .expandedFontMask,
                        .condensedFontMask, .smallCapsFontMask, .fixedPitchFontMask, .nonStandardCharacterSetFontMask, .posterFontMask,
                        .compressedFontMask] where traitMask.contains(bit) {
                if bit == .unboldFontMask { converted = manager.convert(converted, toNotHaveTrait: .boldFontMask) }
                else if bit == .unitalicFontMask { converted = manager.convert(converted, toNotHaveTrait: .italicFontMask) }
                else { converted = manager.convert(converted, toHaveTrait: bit) }
            }
            if converted != font { changes.append((run, converted)) }
        }
        beginEditing()
        for (run, font) in changes { addAttribute(.font, value: font, range: run) }
        endEditing()
    }

    /// Changes the paragraph styles in exactly the range.
    /// QUIRK: the range is not widened to whole paragraphs; observed on macOS 27.0.1, pinned by TextDocumentTests.
    @nonobjc private final func changeParagraphs(in range: NSRange, _ change: (NSMutableParagraphStyle) -> Void) {
        guard length > 0 else { return }
        let paragraphs = NSIntersectionRange(range, NSRange(location: 0, length: length))
        var changes: [(NSRange, NSParagraphStyle)] = []
        enumerateAttribute(.paragraphStyle, in: paragraphs, options: []) { value, run, _ in
            let style = ((value as? NSParagraphStyle) ?? NSParagraphStyle.default).mutableCopy() as! NSMutableParagraphStyle
            change(style)
            changes.append((run, style))
        }
        beginEditing()
        for (run, style) in changes { addAttribute(.paragraphStyle, value: style, range: run) }
        endEditing()
    }

    @objc(setAlignment:range:) func setAlignment(_ alignment: NSTextAlignment, range: NSRange) {
        changeParagraphs(in: range) { $0.alignment = alignment }
    }

    @objc(setBaseWritingDirection:range:) func setBaseWritingDirection(_ writingDirection: NSWritingDirection, range: NSRange) {
        changeParagraphs(in: range) { $0.baseWritingDirection = writingDirection }
    }
}

@objc(NSDeprecatedKitAdditions) @implementation
extension NSAttributedString {
    @objc var containsAttachments: Bool { containsAttachments(in: NSRange(location: 0, length: length)) }
    @objc class func textFileTypes() -> [Any] { ["txt", "rtf", "rtfd", "html", "htm"] }
    @objc class func textPasteboardTypes() -> [Any] { ["NSStringPboardType", "NeXT Rich Text Format v1.0 pasteboard type", "NeXT RTFD pasteboard type", "Apple HTML pasteboard type"] }
    @objc class func textUnfilteredFileTypes() -> [Any] { textFileTypes() }
    @objc class func textUnfilteredPasteboardTypes() -> [Any] { textPasteboardTypes() }

    @objc(initWithURL:documentAttributes:) convenience init?(url: URL, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        try? self.init(url: url, options: [:], documentAttributes: dict)
    }

    @objc(initWithPath:documentAttributes:) convenience init?(path: String, documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) {
        try? self.init(url: URL(fileURLWithPath: path), options: [:], documentAttributes: dict)
    }

    /// A link attribute at the location, or a web address written in the text there.
    @objc(URLAtIndex:effectiveRange:) func url(at index: UInt, effectiveRange: NSRangePointer) -> URL? {
        let location = Int(index)
        guard location < length else { return nil }
        var range = NSRange()
        if let value = attribute(linkKey, at: location, effectiveRange: &range) {
            effectiveRange.pointee = range
            return value as? URL ?? (value as? String).flatMap { URL(string: $0) }
        }
        let units = Array(string.utf16)
        var start = location, end = location
        while start > 0, !TextWords.isBlankOrBreak(units[start - 1]) { start -= 1 }
        while end < units.count, !TextWords.isBlankOrBreak(units[end]) { end += 1 }
        let word = (string as NSString).substring(with: NSRange(location: start, length: end - start))
        let trimmed = word.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?)(\"'<>"))
        guard trimmed.contains("://") || trimmed.hasPrefix("www.") || trimmed.hasPrefix("mailto:"),
              let url = URL(string: trimmed.hasPrefix("www.") ? "http://" + trimmed : trimmed) else { return nil }
        let offset = (word as NSString).range(of: trimmed).location
        effectiveRange.pointee = NSRange(location: start + offset, length: (trimmed as NSString).length)
        return url
    }
}

@objc(NSDeprecatedKitAdditions) @implementation
extension NSMutableAttributedString {
    @objc(readFromURL:options:documentAttributes:) func read(fromURL url: URL, options: [AnyHashable: Any] = [:], documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) -> Bool {
        let opts = options.reduce(into: [NSAttributedString.DocumentReadingOptionKey: Any]()) { if let k = $1.key as? String { $0[.init(rawValue: k)] = $1.value } }
        return (try? read(from: url, options: opts, documentAttributes: dict)) != nil
    }

    @objc(readFromData:options:documentAttributes:) func read(fromData data: Data, options: [AnyHashable: Any] = [:], documentAttributes dict: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) -> Bool {
        let opts = options.reduce(into: [NSAttributedString.DocumentReadingOptionKey: Any]()) { if let k = $1.key as? String { $0[.init(rawValue: k)] = $1.value } }
        return (try? read(from: data, options: opts, documentAttributes: dict)) != nil
    }
}

@objc(NSAttributedStringAttachmentAttributes) @implementation
extension NSAttributedString {
    @objc(attributedStringWithAttachment:attributes:) convenience init(attachment: NSTextAttachment, attributes: [NSAttributedString.Key: Any]) {
        var all = attributes
        all[.attachment] = attachment
        self.init(string: "\u{FFFC}", attributes: all)
    }
}

@objc(NSMutableAttributedStringAttachmentConveniences) @implementation
extension NSMutableAttributedString {
    /// Reloads attachments whose files are in the directory.
    @objc(updateAttachmentsFromPath:) func updateAttachments(fromPath path: String) {
        var reloads: [(NSRange, NSTextAttachment)] = []
        enumerateAttribute(.attachment, in: NSRange(location: 0, length: length), options: []) { value, range, _ in
            guard let attachment = value as? NSTextAttachment, let name = attachment.fileWrapper?.filename ?? attachment.fileWrapper?.preferredFilename else { return }
            let url = URL(fileURLWithPath: path).appendingPathComponent(name)
            guard let wrapper = try? FileWrapper(url: url, options: .immediate) else { return }
            reloads.append((range, NSTextAttachment(fileWrapper: wrapper)))
        }
        beginEditing()
        for (range, attachment) in reloads { addAttribute(.attachment, value: attachment, range: range) }
        endEditing()
    }
}

@objc(NSAttributedStringAdaptiveImageGlyphConveniences) @implementation
extension NSAttributedString {
    @objc(attributedStringWithAdaptiveImageGlyph:attributes:) convenience init(adaptiveImageGlyph: NSAdaptiveImageGlyph, attributes: [NSAttributedString.Key: Any]) {
        var all = attributes
        all[NSAttributedString.Key("CTAdaptiveImageProvider")] = adaptiveImageGlyph
        self.init(string: "\u{FFFC}", attributes: all)
    }
}
#endif
