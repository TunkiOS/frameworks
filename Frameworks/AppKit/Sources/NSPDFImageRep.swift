#if os(macOS)
import CoreGraphics
import Foundation

private final class PDFImageRepState {
    var data = Data()
    var document: CGPDFDocument?
    var currentPage = 0
}

@objc @implementation
extension NSPDFImageRep {
    @nonobjc private var pdf = PDFImageRepState()

    /// A representation of the data, sized to its first page.
    /// QUIRK: data that is not PDF still makes a representation, of no
    /// pages and no size, as the system's did on macOS 27.0.1; pinned by ImageRepTests.
    @objc(initWithData:) init?(data pdfData: Data) {
        super.init()
        pdf.data = pdfData
        if let provider = CGDataProvider(data: pdfData as CFData) { pdf.document = CGPDFDocument(provider) }
        size = bounds.size
    }

    /// The data given.
    @objc(PDFRepresentation) var pdfRepresentation: Data { pdf.data }

    /// The current page's media box, moved to the origin.
    @objc var bounds: NSRect {
        guard let page = pdf.document?.page(at: pdf.currentPage + 1) else { return .zero }
        return NSRect(origin: .zero, size: page.getBoxRect(.mediaBox).size)
    }

    /// The page drawn; setting a page that is not there changes nothing.
    @objc var currentPage: Int {
        get { pdf.currentPage }
        set {
            guard newValue >= 0, newValue < pageCount else { return }
            pdf.currentPage = newValue
            size = bounds.size
        }
    }

    /// The pages in the document.
    @objc var pageCount: Int { pdf.document?.numberOfPages ?? 0 }

    /// Draws the current page at the origin of the current context.
    @objc public override func draw() -> Bool {
        guard let context = NSGraphicsContext.current, let page = pdf.document?.page(at: pdf.currentPage + 1) else { return false }
        let cg = context.cgContext
        let box = page.getBoxRect(.mediaBox)
        cg.saveGState()
        cg.translateBy(x: -box.minX, y: -box.minY)
        cg.drawPDFPage(page)
        cg.restoreGState()
        return true
    }
}
#endif
