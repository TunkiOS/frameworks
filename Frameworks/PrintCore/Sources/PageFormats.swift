import Foundation
import PrintCorePrivate

/// A new page format with nothing in it.
@_cdecl("PMCreatePageFormat") public func createPageFormat(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(PageFormat()) }
}

/// A new page format of a paper, upright and at its own size.
@_cdecl("PMCreatePageFormatWithPMPaper")
public func createPageFormat(_ out: ObjectOut, _ paperObject: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try paper(paperObject).model
        try place(out).pointee = owned(PageFormat(PageFormatModel(paper: model)))
    }
}

/// Makes a page format hold what another does.
@_cdecl("PMCopyPageFormat") public func copyPageFormat(_ source: AnyObject?, _ target: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let source = try pageFormat(source)
        try pageFormat(target).model = source.model
    }
}

/// The page format as data to keep in a file.
@_cdecl("PMPageFormatCreateDataRepresentation")
public func createPageFormatData(_ object: AnyObject?, _ out: ObjectOut, _ format: Int32) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(try savedData(model.ticket, format)) }
    }
}

/// A page format from kept data.
@_cdecl("PMPageFormatCreateWithDataRepresentation")
public func createPageFormat(_ data: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let data = bytes(data) else { throw .invalidParameter }
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            owned(PageFormat(PageFormatModel(saved: try savedRecord(data))))
        }
    }
}

private func rect(_ object: AnyObject?, _ out: Out<Edges>, _ which: PageFormatModel.Rect) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out, otherwise: .zero) { () throws(PrintStatus) in try model.rect(which) }
    }
}

/// The printable part of the page, turned and scaled as of the last validation.
@_cdecl("PMGetAdjustedPageRect") public func getAdjustedPageRect(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    rect(object, out?.assumingMemoryBound(to: Edges.self), .adjustedPage)
}

/// The sheet around the printable part, turned and scaled as of the last validation.
@_cdecl("PMGetAdjustedPaperRect") public func getAdjustedPaperRect(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    rect(object, out?.assumingMemoryBound(to: Edges.self), .adjustedPaper)
}

/// The printable part of the upright sheet at its own size.
@_cdecl("PMGetUnadjustedPageRect") public func getPageRect(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    rect(object, out?.assumingMemoryBound(to: Edges.self), .page)
}

/// The upright sheet at its own size, around the printable part.
@_cdecl("PMGetUnadjustedPaperRect") public func getPaperRect(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    rect(object, out?.assumingMemoryBound(to: Edges.self), .paper)
}

/// Which way the page lies: upright when it was never set.
@_cdecl("PMGetOrientation") public func getOrientation(_ object: AnyObject?, _ out: Out<UInt16>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out, otherwise: 1) { () throws(PrintStatus) in try model.orientation() }
    }
}

/// Sets which way the page lies.
@_cdecl("PMSetOrientation") public func setOrientation(_ object: AnyObject?, _ orientation: UInt16, _ lock: UInt8) -> Int32 {
    status { () throws(PrintStatus) in try pageFormat(object).model.setOrientation(orientation) }
}

/// The scale in percent: 100 when it was never set.
@_cdecl("PMGetScale") public func getScale(_ object: AnyObject?, _ out: Out<Double>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        try store(out, otherwise: 100) { () throws(PrintStatus) in try model.scale() }
    }
}

/// Sets the scale in percent.
@_cdecl("PMSetScale") public func setScale(_ object: AnyObject?, _ scale: Double) -> Int32 {
    status { () throws(PrintStatus) in try pageFormat(object).model.setScale(scale) }
}

/// A program's own data in a page format, and its size. Either may be left out.
///
/// QUIRK: all of the data is copied, whatever size the caller says there is room for. Observed on macOS 27.0;
/// pinned by TestExtendedData in Tests/main.m.
@_cdecl("PMGetPageFormatExtendedData")
public func getExtendedData(_ object: AnyObject?, _ code: UInt32, _ size: Out<UInt32>, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try pageFormat(object).model
        size?.pointee = 0
        let bytes = try model.extendedData(code)
        size?.pointee = UInt32(bytes.count)
        bytes.withUnsafeBytes { if let out, let base = $0.baseAddress { out.copyMemory(from: base, byteCount: $0.count) } }
    }
}

/// Keeps a program's own data in a page format, under a code of its choice.
@_cdecl("PMSetPageFormatExtendedData")
public func setExtendedData(_ object: AnyObject?, _ code: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        guard let data else { throw .invalidParameter }
        format.model.setExtendedData(code, Array(UnsafeRawBufferPointer(start: data, count: Int(size))))
    }
}

/// The ID of the printer the format was made for, if it was for one.
@_cdecl("PMPageFormatGetPrinterID") public func getPageFormatPrinter(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let format = try pageFormat(object)
        try place(out).pointee = format.hold(format.model.printerID.map(stringObject), "printer")
    }
}

/// The format's paper, which the format owns.
@_cdecl("PMGetPageFormatPaper") public func getPageFormatPaper(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let format = object as? PageFormat else { throw .invalidParameter }
        try place(out).pointee = Unmanaged.passUnretained(format.currentPaper())
    }
}

// MARK: Papers

/// A paper of a program's own making. No size or margin is refused.
@_cdecl("PMPaperCreateCustom")
public func createPaper(
    _ printer: AnyObject?, _ id: AnyObject?, _ name: AnyObject?, _ width: Double, _ height: Double,
    _ margins: UnsafeRawPointer?, _ out: ObjectOut
) -> Int32 {
    status { () throws(PrintStatus) in
        guard let margins else { throw .invalidParameter }
        let model = PaperModel.custom(
            id: string(id), name: string(name), width: width, height: height,
            margins: margins.load(as: Edges.self), printerID: " ")
        try place(out).pointee = owned(Paper(model))
    }
}

/// The paper's width in points.
@_cdecl("PMPaperGetWidth") public func getWidth(_ object: AnyObject?, _ out: Out<Double>) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = try paper(object).model.width }
}

/// The paper's height in points.
@_cdecl("PMPaperGetHeight") public func getHeight(_ object: AnyObject?, _ out: Out<Double>) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = try paper(object).model.height }
}

/// The edges of the paper that can't be printed on.
@_cdecl("PMPaperGetMargins") public func getMargins(_ object: AnyObject?, _ out: UnsafeMutableRawPointer?) -> Int32 {
    status { () throws(PrintStatus) in
        try place(out?.assumingMemoryBound(to: Edges.self)).pointee = try paper(object).model.margins
    }
}

/// The paper's ID.
@_cdecl("PMPaperGetID") public func getPaperID(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let paper = try paper(object)
        try place(out).pointee = paper.hold(stringObject(paper.model.id), "id")
    }
}

/// The paper's name in a printer's description, which custom papers have none of.
@_cdecl("PMPaperGetPPDPaperName") public func getDescriptionName(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let paper = try paper(object)
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let name = paper.model.descriptionName else { throw .noSuchEntry }
            return paper.hold(stringObject(name), "description")
        }
    }
}

/// The name of the paper to show, in English.
@_cdecl("PMPaperCreateLocalizedName")
public func createPaperName(_ object: AnyObject?, _ printer: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(stringObject(try paper(object).model.name)) }
}

/// The ID of the printer the paper belongs to, if there is one.
@_cdecl("PMPaperGetPrinterID") public func getPaperPrinter(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let paper = try paper(object)
        try place(out).pointee = paper.hold(paper.model.printerID.map(stringObject), "printer")
    }
}

/// Whether the paper is of a program's own making.
@_cdecl("PMPaperIsCustom") public func isCustom(_ object: AnyObject?) -> UInt8 { (object as? Paper)?.model.isCustom == true ? 1 : 0 }
