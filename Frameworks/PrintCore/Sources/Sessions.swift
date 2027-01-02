import Foundation
import PrintCorePrivate

/// A new session, without a current printer.
@_cdecl("PMCreateSession") public func createSession(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(PrintSession()) }
}

/// The error the session holds.
@_cdecl("PMSessionError") public func getError(_ object: AnyObject?) -> Int32 {
    (object as? PrintSession)?.state.error.code ?? PrintStatus.invalidSession.code
}

/// Has the session hold an error, for whoever asks next.
@_cdecl("PMSessionSetError") public func setError(_ object: AnyObject?, _ error: Int32) -> Int32 {
    status { () throws(PrintStatus) in try session(object).state.error = PrintStatus(code: error) }
}

/// Makes a page format US Letter, upright, at its own size.
@_cdecl("PMSessionDefaultPageFormat") public func setDefaults(_ object: AnyObject?, format: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        try pageFormat(format).model = .standard
    }
}

/// Makes print settings one collated copy of every page.
@_cdecl("PMSessionDefaultPrintSettings") public func setDefaults(_ object: AnyObject?, settings other: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        try settings(other).model = .standard
    }
}

/// Brings a page format up to date with its paper, orientation and scale, and says whether it had to be replaced.
@_cdecl("PMSessionValidatePageFormat")
public func validate(_ object: AnyObject?, format: AnyObject?, _ changed: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        let format = try pageFormat(format)
        changed?.pointee = 0
        if try format.model.validate() { changed?.pointee = 1 }
    }
}

/// Repairs settings that can't be printed, and says whether anything was.
@_cdecl("PMSessionValidatePrintSettings")
public func validate(_ object: AnyObject?, settings other: AnyObject?, _ changed: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        let repaired = try settings(other).model.validate()
        changed?.pointee = repaired ? 1 : 0
    }
}

// MARK: Destination

/// Where the document goes.
@_cdecl("PMSessionGetDestinationType")
public func getDestination(_ object: AnyObject?, _ other: AnyObject?, _ out: Out<UInt16>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        let model = try settings(other).model
        try place(out).pointee = model.destination()
    }
}

/// The text the settings have under a key.
private func text(_ model: SettingsModel, _ key: String) -> String? {
    if case .text(let text)? = model.ticket.values[key] { text } else { nil }
}

/// The format of the document at its destination, or nothing when it was never set.
@_cdecl("PMSessionCopyDestinationFormat")
public func copyFormat(_ object: AnyObject?, _ other: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        let model = try settings(other).model
        try place(out).pointee = text(model, SettingsModel.Key.outputType).map { owned(stringObject($0)) }
    }
}

/// The file the document goes to, or nothing when it was never set.
@_cdecl("PMSessionCopyDestinationLocation")
public func copyLocation(_ object: AnyObject?, _ other: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        let model = try settings(other).model
        try place(out).pointee = text(model, SettingsModel.Key.file).flatMap(NSURL.init(string:)).map(owned)
    }
}

/// Sets where the document goes, in what format, and to which file.
@_cdecl("PMSessionSetDestination")
public func setDestination(_ object: AnyObject?, _ other: AnyObject?, _ type: UInt16, _ format: AnyObject?, _ location: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        try settings(other).model.setDestination(type, format: string(format), location: (location as? NSURL)?.absoluteString)
    }
}

/// The document formats a kind of destination takes.
@_cdecl("PMSessionCopyOutputFormatList")
public func copyFormats(_ object: AnyObject?, _ type: UInt16, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(NSArray(array: try Destination.formats(type).map(stringObject))) }
    }
}

// MARK: Printers

/// A page format for each paper of a printer. Without a printer, the generic one's.
@_cdecl("PMSessionCreatePageFormatList")
public func createFormats(_ object: AnyObject?, _ printerObject: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        if printerObject != nil { _ = try printer(printerObject) }
        try place(out).pointee = owned(NSArray(array: PaperModel.generic.map { PageFormat(PageFormatModel(paper: $0)) }))
    }
}

/// The names of the printers, of which there are none, and the place of the current one among them.
@_cdecl("PMSessionCreatePrinterList")
public func createPrinters(_ object: AnyObject?, _ out: ObjectOut, _ index: Out<Int>, _ current: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        try place(out).pointee = owned(NSArray())
        index?.pointee = -1
        current?.pointee = session.printer.map { Unmanaged.passUnretained($0) }
    }
}

/// The session's printer, or an error when none was set, as there is no usual one.
@_cdecl("PMSessionGetCurrentPrinter") public func getPrinter(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let printer = session.printer else { throw .noDefaultPrinter }
            return Unmanaged.passUnretained(printer)
        }
    }
}

/// Sets the session's printer.
@_cdecl("PMSessionSetCurrentPMPrinter") public func setPrinter(_ object: AnyObject?, _ printerObject: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in try session(object).printer = try printer(printerObject) }
}

// MARK: Data

/// What a program keeps in the session under a key.
@_cdecl("PMSessionGetDataFromSession")
public func getData(_ object: AnyObject?, _ key: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        guard let key = string(key) else { throw .invalidParameter }
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let data = session.data[key] else { throw .noSuchEntry }
            return Unmanaged.passUnretained(data)
        }
    }
}

/// Keeps something of a program's in the session, under a key.
@_cdecl("PMSessionSetDataInSession") public func setData(_ object: AnyObject?, _ key: AnyObject?, _ data: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        guard let key = string(key), let data = data as? NSObject else { throw .invalidParameter }
        session.data[key] = data
    }
}

// MARK: Documents

/// The document that settings send to a file, which has to be a PDF file, with pages the size of a format's sheet.
private func document(_ model: SettingsModel, _ format: PageFormatModel) throws(PrintStatus) -> DocumentFile {
    switch model.destination() {
    case Destination.printer: throw .noDefaultPrinter
    case Destination.file: break
    default: throw .notImplemented
    }
    let kind = text(model, SettingsModel.Key.outputType) ?? "application/pdf"
    guard kind == "application/pdf" || kind == "com.apple.documentformat.default" else { throw .notImplemented }
    guard let location = text(model, SettingsModel.Key.file).flatMap(URL.init(string:)) else { throw .invalidParameter }
    guard let size = format.sheetSize else { throw .invalidPageFormat }
    return try DocumentFile(location, width: size.width, height: size.height, title: text(model, SettingsModel.Key.jobName))
}

/// Starts a document. One that goes to a printer fails, as there is none, and the session holds the error.
@_cdecl("PMSessionBeginCGDocumentNoDialog")
public func beginDocument(_ object: AnyObject?, _ other: AnyObject?, _ format: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        let model = try settings(other).model, format = try pageFormat(format).model
        try session.state.beginDocument()
        do throws(PrintStatus) {
            session.document = try document(model, format)
            session.format = format
        } catch {
            session.state.failDocument(error)
            throw error
        }
    }
}

/// Ends the document, which completes its file.
///
/// QUIRK: when the session holds an error, that is the result, and the file is taken away. Observed on macOS 27.0;
/// pinned by TestDocument in Tests/main.m.
@_cdecl("PMSessionEndDocumentNoDialog") public func endDocument(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        let hasPage = session.state.stage == .page
        let result = try session.state.endDocument()
        if hasPage { session.document?.endPage() }
        session.document?.close()
        let file = session.document?.location
        (session.document, session.format) = (nil, nil)
        guard result == .success else {
            if let file { try? FileManager.default.removeItem(at: file) }
            throw result
        }
    }
}

/// Starts a page the size of its format's sheet, or of the document's format when none is given.
///
/// QUIRK: the frame doesn't change the page's size. Observed on macOS 27.0; pinned by TestDocument in Tests/main.m.
@_cdecl("PMSessionBeginPageNoDialog")
public func beginPage(_ object: AnyObject?, _ format: AnyObject?, _ frame: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        let format = format == nil ? session.format : try pageFormat(format).model
        // The place in the document is checked before the format, and an unusable format starts no page.
        var state = session.state
        try state.beginPage()
        guard let size = (format ?? .standard).sheetSize else { throw .invalidPageFormat }
        session.state = state
        session.document?.beginPage(width: size.width, height: size.height)
    }
}

/// Ends the page.
@_cdecl("PMSessionEndPageNoDialog") public func endPage(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        try session.state.endPage()
        session.document?.endPage()
    }
}

/// The context to draw the current page in. There is one only between a page's start and end.
@_cdecl("PMSessionGetCGGraphicsContext") public func getContext(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let session = try session(object)
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard session.state.stage == .page, let context = session.document?.context else { throw .outOfScope }
            return Unmanaged.passUnretained(context)
        }
    }
}
