import Foundation
import PrintCorePrivate

// There are no print queues here, so the only printer is the generic one, which stands for a printer that nothing
// is known of. What it answers is what the system's does (observed on macOS 27.0, pinned by TestGenericPrinter in
// Tests/main.m).

/// The printer that stands for any.
@_cdecl("PMCreateGenericPrinter") public func createPrinter(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(Printer()) }
}

/// The printer with an ID, which there never is.
@_cdecl("PMPrinterCreateFromPrinterID") public func createPrinter(_ id: AnyObject?) -> Unmanaged<AnyObject>? { nil }

/// The printers of this computer, of which there are none.
@_cdecl("PMServerCreatePrinterList") public func createPrinters(_ server: UnsafeRawPointer?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(NSArray()) }
}

/// There is no printer browser to open.
@_cdecl("PMServerLaunchPrinterBrowser") public func openBrowser(_ server: UnsafeRawPointer?, _ options: AnyObject?) -> Int32 {
    PrintStatus.notImplemented.code
}

/// Gives a result that every generic printer has.
private func answer<Value>(_ object: AnyObject?, _ out: Out<Value>, _ value: Value) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try place(out).pointee = value
    }
}

/// Gives no object, and the reason.
private func refuse(_ object: AnyObject?, _ out: ObjectOut, _ reason: PrintStatus) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try place(out).pointee = nil
        throw reason
    }
}

/// The printer's ID: a space.
@_cdecl("PMPrinterGetID") public func getID(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    (object as? Printer)?.hold(stringObject(" "), "id")
}

/// The printer's name: a space.
@_cdecl("PMPrinterGetName") public func getName(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    (object as? Printer)?.hold(stringObject(" "), "name")
}

/// Where the printer is, which nobody knows.
@_cdecl("PMPrinterGetLocation") public func getLocation(_ object: AnyObject?) -> Unmanaged<AnyObject>? { nil }

/// The printer's make and model, which only one with a queue has.
@_cdecl("PMPrinterGetMakeAndModelName") public func getModel(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    refuse(object, out, .queueNotFound)
}

/// The printer's address, which only one with a queue has.
@_cdecl("PMPrinterCopyDeviceURI") public func copyAddress(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    refuse(object, out, .queueNotFound)
}

/// The computer the printer is on, which only one with a queue has.
@_cdecl("PMPrinterCopyHostName") public func copyHost(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    refuse(object, out, .queueNotFound)
}

/// The printer's description file. There is none.
@_cdecl("PMPrinterCopyDescriptionURL")
public func copyDescription(_ object: AnyObject?, _ type: AnyObject?, _ out: ObjectOut) -> Int32 { refuse(object, out, .noSuchEntry) }

/// Whether the printer is idle, busy or stopped, which only one with a queue has.
@_cdecl("PMPrinterGetState") public func getState(_ object: AnyObject?, _ out: Out<UInt16>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try store(out, otherwise: 0) { () throws(PrintStatus) in throw .queueNotFound }
    }
}

/// What is known of the printer's state: nothing.
@_cdecl("PMPrinterCopyState") public func copyState(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try place(out).pointee = owned(NSDictionary())
    }
}

/// The printer's presets, of which there are none.
@_cdecl("PMPrinterCopyPresets") public func copyPresets(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try place(out).pointee = owned(NSArray())
    }
}

/// The document formats the printer takes, of which it names none. The array is the printer's.
@_cdecl("PMPrinterGetMimeTypes") public func getFormats(_ object: AnyObject?, _ settings: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let printer = try printer(object)
        try place(out).pointee = printer.hold(NSArray(), "formats")
    }
}

/// The papers of a generic printer. The array is the printer's.
@_cdecl("PMPrinterGetPaperList") public func getPapers(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let printer = object as? Printer else { throw .invalidParameter }
        try place(out).pointee = Unmanaged.passUnretained(printer.papers)
    }
}

/// Whether the printer takes control characters and eight bit data: neither. Either answer may be left out.
@_cdecl("PMPrinterGetCommInfo")
public func getConnection(_ object: AnyObject?, _ control: Out<UInt8>, _ eightBit: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        control?.pointee = 0
        eightBit?.pointee = 0
    }
}

/// The maker's code of the driver, which printers no longer have.
@_cdecl("PMPrinterGetDriverCreator") public func getCreator(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    PrintStatus.notImplemented.code
}

/// The driver's version: 1.0. The rest of the record is cleared.
@_cdecl("PMPrinterGetDriverReleaseInfo") public func getVersion(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        guard let out else { throw .invalidParameter }
        // A VersRec is four version bytes, a region of two, and two strings of 256; the bytes are in order of weight.
        out.initializeMemory(as: UInt8.self, repeating: 0, count: 518)
        out.storeBytes(of: 0x0100_8000 as UInt32, as: UInt32.self)
    }
}

/// The printer's language: PostScript of level 3, version 3011.104, release 0.
@_cdecl("PMPrinterGetLanguageInfo") public func getLanguage(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        guard let out else { throw .invalidParameter }
        // Three strings with a length byte, in 33 bytes each.
        for (index, text) in ["3", "3011.104", "0"].enumerated() {
            let field = UnsafeMutableRawBufferPointer(start: out + index * 33, count: 33)
            field.initializeMemory(as: UInt8.self, repeating: 0)
            field.copyBytes(from: [UInt8(text.utf8.count)] + Array(text.utf8))
        }
    }
}

// MARK: Resolution

/// The number of resolutions the printer has: one.
@_cdecl("PMPrinterGetPrinterResolutionCount") public func countResolutions(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    answer(object, out, 1)
}

/// The printer's only resolution, number 1: 300 dots an inch.
@_cdecl("PMPrinterGetIndexedPrinterResolution")
public func getResolution(_ object: AnyObject?, _ index: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        try store(out?.assumingMemoryBound(to: (Double, Double).self), otherwise: (72, 72)) { () throws(PrintStatus) in
            guard index == 1 else { throw .valueOutOfRange }
            return (300, 300)
        }
    }
}

/// The resolution the settings choose.
///
/// QUIRK: a generic printer finds none, even after PMPrinterSetOutputResolution. Observed on macOS 27.0; pinned by
/// TestGenericPrinter in Tests/main.m.
@_cdecl("PMPrinterGetOutputResolution")
public func getResolution(_ object: AnyObject?, _ other: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        _ = try settings(other)
        try store(out?.assumingMemoryBound(to: (Double, Double).self), otherwise: (0, 0)) { () throws(PrintStatus) in throw .keyNotFound }
    }
}

/// Has settings choose a resolution.
@_cdecl("PMPrinterSetOutputResolution")
public func setResolution(_ object: AnyObject?, _ other: AnyObject?, _ resolution: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        let settings = try settings(other)
        guard let resolution = resolution?.load(as: (Double, Double).self) else { throw .invalidParameter }
        settings.model.setResolution(horizontal: resolution.0, vertical: resolution.1)
    }
}

// MARK: Kinds of printer

/// Whether this is the printer used unless another is chosen. It isn't.
@_cdecl("PMPrinterIsDefault") public func isDefault(_ object: AnyObject?) -> UInt8 { 0 }

/// Whether the printer is among those a person likes to see. The generic one is.
@_cdecl("PMPrinterIsFavorite") public func isFavorite(_ object: AnyObject?) -> UInt8 { object is Printer ? 1 : 0 }

/// Whether PostScript can be printed, whoever turns it into dots. It can.
@_cdecl("PMPrinterIsPostScriptCapable") public func takesPostScript(_ object: AnyObject?) -> UInt8 { object is Printer ? 1 : 0 }

/// Whether the printer itself understands PostScript. It doesn't.
@_cdecl("PMPrinterIsPostScriptPrinter") public func isPostScript(_ object: AnyObject?, _ out: Out<UInt8>) -> Int32 {
    answer(object, out, 0)
}

/// Whether the printer is shared by another computer. It isn't.
@_cdecl("PMPrinterIsRemote") public func isRemote(_ object: AnyObject?, _ out: Out<UInt8>) -> Int32 { answer(object, out, 0) }

/// The generic printer can't be the one used unless another is chosen.
@_cdecl("PMPrinterSetDefault") public func setDefault(_ object: AnyObject?) -> Int32 { PrintStatus.invalidPrinter.code }

// MARK: Printing without a session

/// Says why nothing is printed: a printer has to have a queue for that.
private func refuse(_ object: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        _ = try printer(object)
        throw .notImplemented
    }
}

/// Printing a file needs a print queue, and there is none.
@_cdecl("PMPrinterPrintWithFile")
public func printFile(_ object: AnyObject?, _ settings: AnyObject?, _ format: AnyObject?, _ type: AnyObject?, _ file: AnyObject?) -> Int32 {
    refuse(object)
}

/// Printing data needs a print queue, and there is none.
@_cdecl("PMPrinterPrintWithProvider")
public func printData(_ object: AnyObject?, _ settings: AnyObject?, _ format: AnyObject?, _ type: AnyObject?, _ data: AnyObject?) -> Int32 {
    refuse(object)
}

/// There is nothing here that turns a document into PostScript.
@_cdecl("PMPrinterWritePostScriptToURL")
public func writePostScript(
    _ object: AnyObject?, _ settings: AnyObject?, _ format: AnyObject?, _ type: AnyObject?, _ source: AnyObject?, _ target: AnyObject?
) -> Int32 { refuse(object) }

/// Sending a command needs a print queue, and there is none.
@_cdecl("PMPrinterSendCommand")
public func sendCommand(_ object: AnyObject?, _ command: AnyObject?, _ title: AnyObject?, _ options: AnyObject?) -> Int32 {
    refuse(object)
}

// MARK: Presets

// No printer has a preset, so nothing that is passed to these can be one.

/// The preset's name.
@_cdecl("PMPresetCopyName") public func copyName(_ preset: UnsafeRawPointer?, _ out: ObjectOut) -> Int32 {
    PrintStatus.invalidPreset.code
}

/// Print settings as the preset has them.
@_cdecl("PMPresetCreatePrintSettings")
public func createSettings(_ preset: UnsafeRawPointer?, _ session: AnyObject?, _ out: ObjectOut) -> Int32 { PrintStatus.invalidPreset.code }

/// What the preset says of itself.
@_cdecl("PMPresetGetAttributes") public func getAttributes(_ preset: UnsafeRawPointer?, _ out: ObjectOut) -> Int32 {
    PrintStatus.invalidPreset.code
}

// MARK: Printer descriptions and workflows

/// The printer description files of a part of the system. None come with this one.
@_cdecl("PMCopyAvailablePPDs") public func copyDescriptions(_ domain: UInt16, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            // All, the system's, the computer's and the person's. The system has none of the others either.
            guard [1, 2, 3, 5].contains(domain) else { throw .notImplemented }
            return owned(NSArray())
        }
    }
}

/// The description file in the language a person reads: the file itself, whether or not it is there.
@_cdecl("PMCopyLocalizedPPD") public func copyLocalized(_ file: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let file = file as? NSURL else { throw .invalidParameter }
        try place(out).pointee = owned(file)
    }
}

/// What a description file holds.
@_cdecl("PMCopyPPDData") public func copyDescriptionData(_ file: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let file = location(file) else { throw .invalidParameter }
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let data = NSData(contentsOf: file) else { throw PrintStatus(code: -1) }
            return owned(data)
        }
    }
}

/// The PDF workflows of the print dialog, of which there are none.
@_cdecl("PMWorkflowCopyItems") public func copyWorkflows(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(NSArray()) }
}

/// There is nothing here that runs a PDF workflow.
@_cdecl("PMWorkflowSubmitPDFWithOptions")
public func runWorkflow(_ item: AnyObject?, _ title: AnyObject?, options: UnsafePointer<CChar>?, _ file: AnyObject?) -> Int32 {
    PrintStatus.notImplemented.code
}

/// There is nothing here that runs a PDF workflow.
@_cdecl("PMWorkflowSubmitPDFWithSettings")
public func runWorkflow(_ item: AnyObject?, settings: AnyObject?, _ file: AnyObject?) -> Int32 { PrintStatus.notImplemented.code }

/// An image for an EPS file. Nothing here reads PostScript, so it is the preview that was given.
@_cdecl("PMCGImageCreateWithEPSDataProvider")
public func createImage(_ data: AnyObject?, _ preview: AnyObject?) -> Unmanaged<AnyObject>? {
    preview.map { Unmanaged.passRetained($0) }
}
