// The calls of the 32-bit PMCore.h that later releases dropped: the ones that go without a session between
// PMBegin and PMEnd, the ones that take handles and Pascal strings, and older names of calls that are elsewhere
// here. Only a 32-bit program has them.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import PrintCorePrivate

// MARK: The session of PMBegin

/// The session that the calls without one use, from PMBegin to PMEnd.
private var implicit: PrintSession?

private func implicitSession() throws(PrintStatus) -> PrintSession {
    guard let implicit else { throw .outOfScope }
    return implicit
}

/// The printer of the session that PMBegin made.
private func currentPrinter() throws(PrintStatus) -> Printer {
    guard let printer = try implicitSession().printer else { throw .noDefaultPrinter }
    return printer
}

/// Gives a call on a printer the current one, or the reason there is none.
private func onCurrentPrinter(_ body: (Printer) -> Int32) -> Int32 {
    do throws(PrintStatus) {
        return body(try currentPrinter())
    } catch {
        return error.code
    }
}

/// Starts the session that the calls without one use. A second start keeps the first session.
@_cdecl("PMBegin") public func begin() -> Int32 {
    if implicit == nil { implicit = PrintSession() }
    return PrintStatus.success.code
}

/// Ends the session that PMBegin started.
@_cdecl("PMEnd") public func end() -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        implicit = nil
    }
}

/// The error the session of PMBegin holds.
@_cdecl("PMError") public func currentError() -> Int32 {
    implicit?.state.error.code ?? PrintStatus.outOfScope.code
}

/// Sets the error the session of PMBegin holds.
@_cdecl("PMSetError") public func setCurrentError(_ error: Int32) -> Int32 {
    status { () throws(PrintStatus) in try implicitSession().state.error = PrintStatus(code: error) }
}

/// A new page format with nothing in it.
@_cdecl("PMNewPageFormat") public func newPageFormat(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            _ = try implicitSession()
            return owned(PageFormat())
        }
    }
}

/// New print settings with nothing in them.
@_cdecl("PMNewPrintSettings") public func newSettings(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            _ = try implicitSession()
            return owned(PrintSettings())
        }
    }
}

/// Gives up a page format. Nothing else is one.
@_cdecl("PMDisposePageFormat") public func disposePageFormat(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in Unmanaged.passUnretained(try pageFormat(object)).release() }
}

/// Gives up print settings. Nothing else is any.
@_cdecl("PMDisposePrintSettings") public func disposeSettings(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in Unmanaged.passUnretained(try settings(object)).release() }
}

/// Makes a page format US Letter, upright, at its own size.
@_cdecl("PMDefaultPageFormat") public func setDefaults(format: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        try pageFormat(format).model = .standard
    }
}

/// Makes print settings one collated copy of every page.
@_cdecl("PMDefaultPrintSettings") public func setDefaults(settings other: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        try settings(other).model = .standard
    }
}

/// Brings a page format up to date, and says whether it had to be replaced.
@_cdecl("PMValidatePageFormat") public func validate(format: AnyObject?, _ changed: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        let format = try pageFormat(format)
        changed?.pointee = 0
        if try format.model.validate() { changed?.pointee = 1 }
    }
}

/// Repairs settings that can't be printed, and says whether anything was.
@_cdecl("PMValidatePrintSettings") public func validate(settings other: AnyObject?, _ changed: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        let repaired = try settings(other).model.validate()
        changed?.pointee = repaired ? 1 : 0
    }
}

/// The procedure to call while printing, which Mac OS X never calls.
@_cdecl("PMSetIdleProc") public func setIdle(_ procedure: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in _ = try implicitSession() }
}

/// The procedure to call while a session prints, which Mac OS X never calls.
@_cdecl("PMSessionSetIdleProc") public func setIdle(_ object: AnyObject?, _ procedure: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in _ = try session(object) }
}

/// The QuickDraw port of a printing context. Nothing here makes a printing context, so nothing given is one.
@_cdecl("PMGetGrafPtr") public func getPort(_ context: UnsafeRawPointer?, _ out: Out<UnsafeMutableRawPointer?>) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            _ = try implicitSession()
            throw .invalidParameter
        }
    }
}

// MARK: The classic Printing Manager

/// The classic Printing Manager's PrGeneral, which has nothing to answer with here.
@_cdecl("PMGeneral") public func general(_ data: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        throw .notImplemented
    }
}

/// The classic Printing Manager's PrGeneral for a session, which has nothing to answer with here.
@_cdecl("PMSessionGeneral") public func general(_ object: AnyObject?, _ data: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        throw .notImplemented
    }
}

/// Settings and a page format from a print record of the classic Printing Manager. Its records aren't read here.
@_cdecl("PMConvertOldPrintRecord")
public func convertRecord(_ record: UnsafeRawPointer?, _ settingsOut: ObjectOut, _ formatOut: ObjectOut) -> Int32 {
    settingsOut?.pointee = nil
    formatOut?.pointee = nil
    return status { () throws(PrintStatus) in
        _ = try implicitSession()
        throw .notImplemented
    }
}

/// Settings and a page format from a print record of the classic Printing Manager. Its records aren't read here.
@_cdecl("PMSessionConvertOldPrintRecord")
public func convertRecord(_ object: AnyObject?, _ record: UnsafeRawPointer?, _ settingsOut: ObjectOut, _ formatOut: ObjectOut) -> Int32 {
    settingsOut?.pointee = nil
    formatOut?.pointee = nil
    return status { () throws(PrintStatus) in
        _ = try session(object)
        throw .notImplemented
    }
}

/// A print record of the classic Printing Manager from settings and a page format. Its records aren't written here.
@_cdecl("PMMakeOldPrintRecord")
public func makeRecord(_ other: AnyObject?, _ format: AnyObject?, _ out: Out<UnsafeMutableRawPointer?>) -> Int32 {
    out?.pointee = nil
    return status { () throws(PrintStatus) in
        _ = try implicitSession()
        throw .notImplemented
    }
}

/// A print record of the classic Printing Manager from settings and a page format. Its records aren't written here.
@_cdecl("PMSessionMakeOldPrintRecord")
public func makeRecord(_ object: AnyObject?, _ other: AnyObject?, _ format: AnyObject?, _ out: Out<UnsafeMutableRawPointer?>) -> Int32 {
    out?.pointee = nil
    return status { () throws(PrintStatus) in
        _ = try session(object)
        throw .notImplemented
    }
}

// MARK: ColorSync and PostScript in a page

/// A session that is inside a page, which is where these calls belong.
private func inPage(_ session: PrintSession) throws(PrintStatus) {
    guard session.state.stage == .page else { throw .outOfScope }
}

/// Color matching for the page. Nothing draws with QuickDraw here, so there is nothing to turn on.
@_cdecl("PMEnableColorSync") public func enableColorMatching() -> Int32 {
    status { () throws(PrintStatus) in try inPage(try implicitSession()) }
}

/// Color matching for the page. Nothing draws with QuickDraw here, so there is nothing to turn off.
@_cdecl("PMDisableColorSync") public func disableColorMatching() -> Int32 {
    status { () throws(PrintStatus) in try inPage(try implicitSession()) }
}

/// Color matching for a session's page. Nothing draws with QuickDraw here, so there is nothing to turn on.
@_cdecl("PMSessionEnableColorSync") public func enableColorMatching(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in try inPage(try session(object)) }
}

/// Color matching for a session's page. Nothing draws with QuickDraw here, so there is nothing to turn off.
@_cdecl("PMSessionDisableColorSync") public func disableColorMatching(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in try inPage(try session(object)) }
}

/// A color profile for what QuickDraw draws next, which nothing does here.
@_cdecl("PMSetProfile") public func setProfile(_ object: AnyObject?, _ tag: UInt32, _ profile: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in _ = try settings(object) }
}

/// PostScript in a page needs a document in the PICT with PostScript format, which no document here has.
private func postScript(_ session: PrintSession) throws(PrintStatus) {
    try inPage(session)
    throw .notImplemented
}

@_cdecl("PMPostScriptBegin") public func beginPostScript() -> Int32 {
    status { () throws(PrintStatus) in try postScript(try implicitSession()) }
}

@_cdecl("PMPostScriptEnd") public func endPostScript() -> Int32 {
    status { () throws(PrintStatus) in try postScript(try implicitSession()) }
}

@_cdecl("PMPostScriptData") public func sendPostScript(_ data: UnsafeRawPointer?, _ size: Int) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try implicitSession()) }
}

@_cdecl("PMPostScriptFile") public func sendPostScript(file: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try implicitSession()) }
}

@_cdecl("PMPostScriptHandle") public func sendPostScript(handle: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try implicitSession()) }
}

@_cdecl("PMSessionPostScriptBegin") public func beginPostScript(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try session(object)) }
}

@_cdecl("PMSessionPostScriptEnd") public func endPostScript(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try session(object)) }
}

@_cdecl("PMSessionPostScriptData") public func sendPostScript(_ object: AnyObject?, _ data: UnsafeRawPointer?, _ size: Int) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try session(object)) }
}

@_cdecl("PMSessionPostScriptFile") public func sendPostScript(_ object: AnyObject?, file: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try session(object)) }
}

@_cdecl("PMSessionPostScriptHandle") public func sendPostScript(_ object: AnyObject?, handle: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in try postScript(try session(object)) }
}

/// PostScript to put into the document at named places, which needs the same format.
@_cdecl("PMSessionSetPSInjectionData")
public func setInjections(_ object: AnyObject?, _ other: AnyObject?, _ injections: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        _ = try settings(other)
        throw .notImplemented
    }
}

// MARK: The current printer

/// The maker's code of the current printer's driver.
@_cdecl("PMGetDriverCreator") public func getCreator(_ out: Out<UInt32>) -> Int32 {
    onCurrentPrinter { getCreator($0, out) }
}

/// The version of the current printer's driver.
@_cdecl("PMGetDriverReleaseInfo") public func getVersion(_ out: UnsafeMutableRawPointer?) -> Int32 {
    onCurrentPrinter { getVersion($0, out) }
}

/// How many resolutions the current printer has.
@_cdecl("PMGetPrinterResolutionCount") public func countResolutions(_ out: Out<UInt32>) -> Int32 {
    onCurrentPrinter { countResolutions($0, out) }
}

/// One of the current printer's resolutions, counted from 1.
@_cdecl("PMGetIndexedPrinterResolution") public func getResolution(_ index: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    onCurrentPrinter { getResolution($0, index, out) }
}

/// The one of the current printer's resolutions that a code asks for.
@_cdecl("PMGetPrinterResolution") public func getResolution(tag: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    onCurrentPrinter { getResolution($0, tag: tag, out) }
}

/// The PostScript language of the current printer.
@_cdecl("PMGetLanguageInfo") public func getLanguage(_ out: UnsafeMutableRawPointer?) -> Int32 {
    onCurrentPrinter { getLanguage($0, out) }
}

/// Whether the current driver is a PostScript one, which Mac OS X has none of.
@_cdecl("PMIsPostScriptDriver") public func isPostScript(_ out: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try implicitSession()
        try place(out).pointee = 0
    }
}

/// The one of a printer's resolutions that a code asks for: the lowest, the highest, either of those among the
/// ones that are the same both ways, or the usual one. The generic printer has one, 300 dots an inch.
@_cdecl("PMPrinterGetPrinterResolution")
public func getResolution(_ object: AnyObject?, tag: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try store(out?.assumingMemoryBound(to: (Double, Double).self), otherwise: (72, 72)) { () throws(PrintStatus) in
            guard let choice = ResolutionChoice(rawValue: tag) else { throw .invalidParameter }
            guard let picked = choice.pick(from: [(300, 300)]) else { throw .valueOutOfRange }
            return picked
        }
    }
}

/// The printer's description file, under the name the call had first.
@_cdecl("PMPrinterGetDescriptionURL")
public func getDescription(_ object: AnyObject?, _ type: AnyObject?, _ out: ObjectOut) -> Int32 { copyDescription(object, type, out) }

/// The printer's address, under the name the call had first.
@_cdecl("PMPrinterGetDeviceURI") public func getAddress(_ object: AnyObject?, _ out: ObjectOut) -> Int32 { copyAddress(object, out) }

/// Makes the printer with a name the session's. There are no print queues, so no name is a printer's.
@_cdecl("PMSessionSetCurrentPrinter") public func setPrinter(_ object: AnyObject?, name: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        guard string(name) != nil else { throw .invalidParameter }
        throw .invalidPrinter
    }
}

// MARK: Documents

private let portableDocument = "application/pdf", usualDocument = "com.apple.documentformat.default"

/// Starts a document, under the name the call had before documents were drawn with Core Graphics only.
@_cdecl("PMSessionBeginDocumentNoDialog")
public func beginDocument(_ object: AnyObject?, legacy other: AnyObject?, _ format: AnyObject?) -> Int32 {
    beginDocument(object, other, format)
}

/// The context to draw the current page in. The kind asked for makes no difference.
@_cdecl("PMSessionGetGraphicsContext")
public func getContext(_ object: AnyObject?, _ kind: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    getContext(object, out?.assumingMemoryBound(to: Unmanaged<AnyObject>?.self))
}

/// The formats a session's document can be kept in while it waits to print: PDF. The caller owns the array.
@_cdecl("PMSessionGetDocumentFormatGeneration") public func copyDocumentFormats(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            _ = try session(object)
            return owned(NSArray(array: [stringObject(portableDocument)]))
        }
    }
}

/// Chooses the format a session's document is kept in, and what draws it. PDF is the only format.
@_cdecl("PMSessionSetDocumentFormatGeneration")
public func setDocumentFormat(_ object: AnyObject?, _ format: AnyObject?, _ contexts: AnyObject?, _ options: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try session(object)
        guard let format = string(format) else { throw .invalidParameter }
        guard format == portableDocument || format == usualDocument else { throw .notImplemented }
    }
}

/// The formats the session's printer takes documents in. The generic printer names none. The caller owns the array.
@_cdecl("PMSessionGetDocumentFormatSupported")
public func copyPrinterFormats(_ object: AnyObject?, _ out: ObjectOut, _ limit: UInt32) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard try session(object).printer != nil else { throw .noDefaultPrinter }
            return owned(NSArray())
        }
    }
}

/// Whether the session's printer takes documents in a format. The generic printer names none.
@_cdecl("PMSessionIsDocumentFormatSupported")
public func takesFormat(_ object: AnyObject?, _ format: AnyObject?, _ out: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: 0) { () throws(PrintStatus) in
            let session = try session(object)
            guard string(format) != nil else { throw .invalidParameter }
            guard session.printer != nil else { throw .noDefaultPrinter }
            return 0
        }
    }
}

// MARK: Print settings

/// Where the document goes, and the file when it goes to one. The URL is the settings'.
@_cdecl("PMGetDestination") public func getDestination(_ object: AnyObject?, _ type: Out<UInt16>, _ location: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        location?.pointee = nil
        let settings = try settings(object)
        try place(type).pointee = settings.model.destination()
        guard let location else { return }
        guard case .text(let text)? = settings.model.ticket.values[SettingsModel.Key.file], let place = NSURL(string: text) else { return }
        location.pointee = settings.hold(place, "destination")
    }
}

/// The text of the job's name, or the reason there is none.
private func jobName(_ settings: PrintSettings) throws(PrintStatus) -> String {
    guard let value = settings.model.ticket.values[SettingsModel.Key.jobName] else { throw .keyNotFound }
    guard case .text(let text) = value else { throw .invalidType }
    return text
}

/// The job's name as a string with a length byte, in a buffer of 256 bytes.
@_cdecl("PMGetJobName") public func getJobName(_ object: AnyObject?, pascal out: UnsafeMutablePointer<UInt8>?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let out else { throw .invalidParameter }
        out.pointee = 0
        let bytes = PascalText.bytes(try jobName(settings))
        UnsafeMutableBufferPointer(start: out, count: bytes.count).update(fromContentsOf: bytes)
    }
}

/// Sets the job's name from a string with a length byte. An empty one is refused.
@_cdecl("PMSetJobName") public func setJobName(_ object: AnyObject?, pascal name: UnsafePointer<UInt8>?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let name, name.pointee > 0 else { throw .invalidParameter }
        let text = PascalText.text(Array(UnsafeBufferPointer(start: name, count: Int(name.pointee) + 1)))
        settings.model.ticket.values[SettingsModel.Key.jobName] = .text(text)
    }
}

/// The job's name as a string the caller owns.
@_cdecl("PMGetJobNameCFString") public func copyJobName(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(stringObject(try jobName(settings))) }
    }
}

/// Sets the job's name. An empty one is refused.
@_cdecl("PMSetJobNameCFString") public func setJobName(_ object: AnyObject?, text name: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let name = string(name), !name.isEmpty else { throw .invalidParameter }
        settings.model.ticket.values[SettingsModel.Key.jobName] = .text(name)
    }
}

/// Whether the job prints in color. Mac OS X keeps no such setting, so nothing is answered.
@_cdecl("PMGetColorMode") public func getColorMode(_ object: AnyObject?, _ out: Out<UInt16>) -> Int32 {
    status { () throws(PrintStatus) in _ = try settings(object) }
}

/// Whether the job prints in color. Mac OS X keeps no such setting, so nothing is kept.
@_cdecl("PMSetColorMode") public func setColorMode(_ object: AnyObject?, _ mode: UInt16) -> Int32 {
    status { () throws(PrintStatus) in _ = try settings(object) }
}

/// A program's own data in print settings. With a buffer and its size, as much as fits is copied and counted;
/// with no buffer, the size is the data's.
@_cdecl("PMGetPrintSettingsExtendedData")
public func getSettingsData(_ object: AnyObject?, _ code: UInt32, _ size: Out<UInt32>, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        let room = size?.pointee
        size?.pointee = 0
        let bytes = try model.extendedData(code)
        guard let out else {
            size?.pointee = UInt32(bytes.count)
            return
        }
        let count = min(bytes.count, room.map(Int.init) ?? bytes.count)
        bytes.withUnsafeBytes { if let base = $0.baseAddress { out.copyMemory(from: base, byteCount: count) } }
        size?.pointee = UInt32(count)
    }
}

/// Keeps a program's own data in print settings, under a code of its choice.
@_cdecl("PMSetPrintSettingsExtendedData")
public func setSettingsData(_ object: AnyObject?, _ code: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let data else { throw .invalidParameter }
        settings.model.setExtendedData(code, Array(UnsafeRawBufferPointer(start: data, count: Int(size))))
    }
}

// MARK: Page formats and papers

/// The resolution a program draws at.
@_cdecl("PMGetResolution") public func getDrawingResolution(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out?.assumingMemoryBound(to: (Double, Double).self), otherwise: (72, 72)) { () throws(PrintStatus) in
            try model.resolution()
        }
    }
}

/// Sets the resolution a program draws at.
@_cdecl("PMSetResolution") public func setDrawingResolution(_ object: AnyObject?, _ resolution: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        guard let resolution else { throw .invalidParameter }
        let (horizontal, vertical) = resolution.load(as: (Double, Double).self)
        try format.model.setResolution(horizontal: horizontal, vertical: vertical)
    }
}

/// The whole sheet from its own corner, however the page is turned or scaled.
@_cdecl("PMGetPhysicalPaperSize") public func getPhysicalPaper(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out?.assumingMemoryBound(to: Edges.self), otherwise: .zero) { () throws(PrintStatus) in try model.physicalPaper() }
    }
}

/// The printable part of the sheet, however the page is turned or scaled.
@_cdecl("PMGetPhysicalPageSize") public func getPhysicalPage(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out?.assumingMemoryBound(to: Edges.self), otherwise: .zero) { () throws(PrintStatus) in try model.rect(.page) }
    }
}

/// Puts the format on a sheet the size of a rectangle, with the margins it had.
@_cdecl("PMSetPhysicalPaperSize") public func setPhysicalPaper(_ object: AnyObject?, _ rect: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        guard let sheet = rect?.load(as: Edges.self) else { throw .invalidParameter }
        try format.model.setPaperSize(width: sheet.right - sheet.left, height: sheet.bottom - sheet.top)
    }
}

/// Puts the format on the sheet a rectangle describes, measured from the corner of the printable part.
@_cdecl("PMSetUnadjustedPaperRect") public func setPaperRect(_ object: AnyObject?, _ rect: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        guard let sheet = rect?.load(as: Edges.self) else { throw .invalidParameter }
        try format.model.setPaperRect(sheet)
    }
}

/// Puts the format on a sheet whose printable part, turned and scaled as the format has it, is a rectangle's size.
@_cdecl("PMSetAdjustedPageRect") public func setAdjustedPage(_ object: AnyObject?, _ rect: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        guard let page = rect?.load(as: Edges.self) else { throw .invalidParameter }
        try format.model.setAdjustedPageSize(width: page.right - page.left, height: page.bottom - page.top)
    }
}

/// A paper that isn't marked as a program's own.
@_cdecl("PMPaperCreate")
public func createPlainPaper(
    _ printer: AnyObject?, _ id: AnyObject?, _ name: AnyObject?, _ width: Double, _ height: Double,
    _ margins: UnsafeRawPointer?, _ out: ObjectOut
) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let margins else { throw .invalidParameter }
            return owned(Paper(PaperModel(
                id: string(id) ?? "Unknown", name: string(name) ?? "Unknown", descriptionName: nil, width: width,
                height: height, margins: margins.load(as: Edges.self), printerID: " ")))
        }
    }
}

/// The name a person reads for a paper. The string is the paper's.
@_cdecl("PMPaperGetName") public func getPaperName(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let paper = try paper(object)
        try place(out).pointee = paper.hold(stringObject(paper.model.name), "name")
    }
}

// MARK: For the Print library

// Print, the library with the dialogs, is given references by programs and has to tell what they are. These
// four exports are ours, for it alone.

/// What a reference is: 1 for a session, 2 for print settings, 3 for a page format, and 0 for anything else.
@_cdecl("PrintCoreObjectKind") public func objectKind(_ object: AnyObject?) -> Int32 {
    switch object {
    case is PrintSession: 1
    case is PrintSettings: 2
    case is PageFormat: 3
    default: 0
    }
}

/// The session of PMBegin, which stays PrintCore's, or nothing outside PMBegin and PMEnd.
@_cdecl("PrintCoreCurrentSession") public func currentSession() -> Unmanaged<AnyObject>? {
    implicit.map { Unmanaged.passUnretained($0) }
}

/// Keeps the window a session's dialogs come down from as sheets, and the procedure to call when one is
/// dismissed. With no window the dialogs are no longer sheets.
@_cdecl("PrintCoreSessionSetSheet")
public func setSheet(_ object: AnyObject?, _ window: UnsafeMutableRawPointer?, _ done: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in try session(object).sheet = window == nil ? nil : (window, done) }
}

/// Whether a session's dialogs are sheets, with their window and procedure.
@_cdecl("PrintCoreSessionGetSheet")
public func getSheet(_ object: AnyObject?, _ window: Out<UnsafeMutableRawPointer?>, _ done: Out<UnsafeMutableRawPointer?>) -> UInt8 {
    let sheet = (object as? PrintSession)?.sheet
    window?.pointee = sheet?.window
    done?.pointee = sheet?.done
    return sheet == nil ? 0 : 1
}

// MARK: Handles

@_silgen_name("NewHandle") private func makeHandle(_ size: Int) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>?
@_silgen_name("GetHandleSize") private func handleSize(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int

typealias HandleOut = UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?

/// A ticket's property list in a handle of the Memory Manager's, which the caller disposes of.
private func flatten(_ ticket: Ticket, _ out: HandleOut) throws(PrintStatus) {
    let out = try place(out)
    out.pointee = nil
    let data = Data(referencing: try savedData(ticket, 0))
    guard let handle = makeHandle(data.count), let bytes = handle.pointee else { throw PrintStatus(code: -108) }
    data.withUnsafeBytes { if let base = $0.baseAddress { bytes.copyMemory(from: base, byteCount: $0.count) } }
    out.pointee = handle
}

/// The record in a handle that a ticket was flattened into. Anything else is an invalid parameter.
private func unflatten(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) throws(PrintStatus) -> [String: TicketValue] {
    guard let handle, let bytes = handle.pointee else { throw .invalidParameter }
    let size = handleSize(handle)
    guard size > 0, let record = try? savedRecord(Data(bytes: bytes, count: size)) else { throw .invalidParameter }
    return record
}

/// A page format as a property list in a handle.
@_cdecl("PMFlattenPageFormat") public func flatten(format object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    let out = out?.assumingMemoryBound(to: UnsafeMutablePointer<UnsafeMutableRawPointer?>?.self)
    out?.pointee = nil
    return status { () throws(PrintStatus) in try flatten(try pageFormat(object).model.ticket, out) }
}

/// Print settings as a property list in a handle.
@_cdecl("PMFlattenPrintSettings") public func flatten(settings object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    let out = out?.assumingMemoryBound(to: UnsafeMutablePointer<UnsafeMutableRawPointer?>?.self)
    out?.pointee = nil
    return status { () throws(PrintStatus) in try flatten(try settings(object).model.ticket, out) }
}

/// A page format from a handle one was flattened into.
@_cdecl("PMUnflattenPageFormat")
public func unflattenFormat(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(PageFormat(PageFormatModel(saved: try unflatten(handle)))) }
    }
}

/// Print settings from a handle some were flattened into.
@_cdecl("PMUnflattenPrintSettings")
public func unflattenSettings(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(PrintSettings(SettingsModel(saved: try unflatten(handle)))) }
    }
}
#endif
