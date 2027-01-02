#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
import PrintCorePrivate

// The PDF file a document is drawn into. Core Graphics writes it where there is a Swift interface to it; elsewhere
// no document goes to a file yet.

#if canImport(CoreGraphics)
final class DocumentFile {
    /// Where the file is.
    let location: URL
    private let drawing: CGContext

    /// Starts a file at a place, for pages of a size unless a page says another, with a title if there is one.
    init(_ location: URL, width: Double, height: Double, title: String?) throws(PrintStatus) {
        var box = CGRect(x: 0, y: 0, width: width, height: height)
        var info: [CFString: Any] = [:]
        if let title { info[kCGPDFContextTitle] = title }
        guard let file = CGDataConsumer(url: location as CFURL),
              let context = CGContext(consumer: file, mediaBox: &box, info as CFDictionary) else { throw .openFailed }
        self.location = location
        drawing = context
    }

    /// The context that draws in the page, as an object for a caller.
    var context: AnyObject { drawing }

    func beginPage(width: Double, height: Double) {
        var box = CGRect(x: 0, y: 0, width: width, height: height)
        let data = withUnsafeBytes(of: &box) { Data($0) }
        drawing.beginPDFPage([kCGPDFContextMediaBox: data] as CFDictionary)
    }

    func endPage() { drawing.endPDFPage() }

    func close() { drawing.closePDF() }
}
#else
final class DocumentFile {
    let location: URL

    /// No file is started: the destination isn't written yet.
    init(_ location: URL, width: Double, height: Double, title: String?) throws(PrintStatus) { throw .notImplemented }

    var context: AnyObject { self }
    func beginPage(width: Double, height: Double) {}
    func endPage() {}
    func close() {}
}
#endif
