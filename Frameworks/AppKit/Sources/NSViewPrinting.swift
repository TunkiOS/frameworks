#if os(macOS)
import Foundation
import CoreGraphics

/// The pasteboard type of Encapsulated PostScript.
private let epsType = NSPasteboard.PasteboardType("com.adobe.encapsulated-postscript")

/// The attributes of the page header and footer: 9 point Helvetica with a right tab at the start.
private func headerAttributes() -> [NSAttributedString.Key: Any] {
    let style = NSMutableParagraphStyle()
    style.tabStops = [NSTextTab(textAlignment: .right, location: 0, options: [:])]
    var attributes: [NSAttributedString.Key: Any] = [.paragraphStyle: style]
    if let font = NSFont.font(withName: "Helvetica", size: 9) { attributes[.font] = font }
    return attributes
}

/// An Encapsulated PostScript file that shows the image, an RGB bitmap of the given size in points.
private func encapsulatedPostScript(of bitmap: NSBitmapImageRep, size: NSSize) -> Data {
    let width = bitmap.pixelsWide, height = bitmap.pixelsHigh
    var text = "%!PS-Adobe-3.0 EPSF-3.0\n"
    text += "%%BoundingBox: 0 0 \(Int(size.width.rounded(.up))) \(Int(size.height.rounded(.up)))\n"
    text += "%%Creator: AppKit\n%%EndComments\n"
    text += "gsave\n\(size.width) \(size.height) scale\n"
    text += "/line \(width * 3) string def\n"
    text += "\(width) \(height) 8 [\(width) 0 0 -\(height) 0 \(height)]\n"
    text += "{currentfile line readhexstring pop} false 3 colorimage\n"
    let digits = Array("0123456789abcdef".utf8)
    var bytes = Array(text.utf8)
    for y in 0..<height {
        var column = 0
        for x in 0..<width {
            let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)
            let alpha = color?.alphaComponent ?? 0
            for part in [color?.redComponent ?? 1, color?.greenComponent ?? 1, color?.blueComponent ?? 1] {
                // What is see-through shows as white paper.
                let value = UInt8(max(0, min(255, ((part * alpha + (1 - alpha)) * 255).rounded())))
                bytes.append(digits[Int(value >> 4)])
                bytes.append(digits[Int(value & 15)])
                column += 2
                if column >= 72 { bytes.append(10); column = 0 }
            }
        }
        if column > 0 { bytes.append(10) }
    }
    bytes.append(contentsOf: Array("grestore\nshowpage\n%%EOF\n".utf8))
    return Data(bytes)
}

@objc(NSPrinting) @implementation
extension NSView {
    @objc(writeEPSInsideRect:toPasteboard:) func writeEPS(inside rect: NSRect, to pasteboard: NSPasteboard) {
        pasteboard.declareTypes([epsType], owner: nil)
        pasteboard.setData(dataWithEPS(inside: rect), forType: epsType)
    }

    /// An image of the rectangle at one pixel a point, in a PostScript wrapper.
    @objc(dataWithEPSInsideRect:) func dataWithEPS(inside rect: NSRect) -> Data {
        guard rect.width > 0, rect.height > 0,
              let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(rect.width.rounded(.up)), pixelsHigh: Int(rect.height.rounded(.up)),
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                            colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"), bytesPerRow: 0, bitsPerPixel: 0)
        else { return encapsulatedPostScript(of: NSBitmapImageRep(), size: .zero) }
        bitmap.size = rect.size
        cacheDisplay(in: rect, to: bitmap)
        return encapsulatedPostScript(of: bitmap, size: rect.size)
    }

    @objc(writePDFInsideRect:toPasteboard:) func writePDF(inside rect: NSRect, to pasteboard: NSPasteboard) {
        pasteboard.declareTypes([.pdf], owner: nil)
        pasteboard.setData(dataWithPDF(inside: rect), forType: .pdf)
    }

    /// The rectangle drawn as a page of PDF through a PDF operation.
    @objc(dataWithPDFInsideRect:) func dataWithPDF(inside rect: NSRect) -> Data {
        let data = NSMutableData()
        let operation = NSPrintOperation.pdfOperation(with: self, inside: rect, to: data)
        operation.showsPrintPanel = false
        operation.showsProgressPanel = false
        _ = operation.run()
        return data as Data
    }

    @objc(print:) func printView(_ sender: Any?) {
        let operation = NSPrintOperation(view: self)
        _ = operation.run()
    }

    @objc(knowsPageRange:) func knowsPageRange(_ range: NSRangePointer) -> Bool { false }

    @objc var heightAdjustLimit: CGFloat { 0.2 }

    @objc var widthAdjustLimit: CGFloat { 0.2 }

    @objc(adjustPageWidthNew:left:right:limit:) func adjustPageWidthNew(_ newRight: UnsafeMutablePointer<CGFloat>, left oldLeft: CGFloat, right oldRight: CGFloat, limit rightLimit: CGFloat) {
        newRight.pointee = oldRight
    }

    @objc(adjustPageHeightNew:top:bottom:limit:) func adjustPageHeightNew(_ newBottom: UnsafeMutablePointer<CGFloat>, top oldTop: CGFloat, bottom oldBottom: CGFloat, limit bottomLimit: CGFloat) {
        newBottom.pointee = oldBottom
    }

    @objc(rectForPage:) func rectForPage(_ page: Int) -> NSRect { .zero }

    /// The page's top left corner inside the margins, less the rectangle's height.
    /// QUIRK: outside a print operation the place is the origin less the rectangle's height, as if
    /// the paper had no size (observed on macOS 27.0.1); pinned by ViewAdditionTests.
    @objc(locationOfPrintRect:) func locationOfPrintRect(_ rect: NSRect) -> NSPoint {
        guard let info = NSPrintOperation.current?.printInfo else { return NSPoint(x: 0, y: -rect.height) }
        return NSPoint(x: info.leftMargin, y: info.paperSize.height - info.topMargin - rect.height)
    }

    /// Draws the header at the top and the footer at the bottom of the page, when the print settings ask for them.
    @objc(drawPageBorderWithSize:) func drawPageBorder(with borderSize: NSSize) {
        guard let info = NSPrintOperation.current?.printInfo,
              (info.dictionary()[NSPrintInfo.AttributeKey("NSPrintHeaderAndFooter")] as? Bool) == true else { return }
        let width = borderSize.width - info.leftMargin - info.rightMargin
        let header = NSMutableAttributedString(attributedString: pageHeader)
        let footer = NSMutableAttributedString(attributedString: pageFooter)
        for text in [header, footer] {
            let style = NSMutableParagraphStyle()
            style.tabStops = [NSTextTab(textAlignment: .right, location: width, options: [:])]
            text.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: text.length))
        }
        header.draw(at: NSPoint(x: info.leftMargin, y: borderSize.height - info.topMargin / 2))
        footer.draw(at: NSPoint(x: info.leftMargin, y: info.bottomMargin / 2))
    }

    /// The job's title, a tab, and the date and time.
    @objc var pageHeader: NSAttributedString {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return NSAttributedString(string: printJobTitle + "\t" + formatter.string(from: Date()), attributes: headerAttributes())
    }

    /// A tab, then the page number and the page count.
    /// QUIRK: outside a print operation they are 0 and -1 (observed on macOS 27.0.1); pinned by ViewAdditionTests.
    @objc var pageFooter: NSAttributedString {
        let operation = NSPrintOperation.current
        let page = operation?.currentPage ?? 0
        let count = operation.map { $0.pageRange.length } ?? -1
        return NSAttributedString(string: "\tPage \(page) of \(count)", attributes: headerAttributes())
    }

    @objc(drawSheetBorderWithSize:) func drawSheetBorder(with borderSize: NSSize) {}

    /// The window's title, or Untitled.
    @objc var printJobTitle: String {
        if let title = window?.title, !title.isEmpty { return title }
        return "Untitled"
    }

    @objc func beginDocument() {}

    @objc func endDocument() {}

    @objc(beginPageInRect:atPlacement:) func beginPage(in rect: NSRect, atPlacement location: NSPoint) {}

    @objc func endPage() {}
}
#endif
