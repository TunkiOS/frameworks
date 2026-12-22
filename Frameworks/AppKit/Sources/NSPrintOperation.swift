#if os(macOS)
import AppKitPrivate
import CoreGraphics
import Foundation
import ObjectiveC

/// Where an operation's PDF goes.
private enum PrintDestination {
    case printer
    case data(NSMutableData, rect: NSRect)
    case file(String, rect: NSRect)
    case eps(NSMutableData?, path: String?, rect: NSRect)
}

private final class PrintOperationState {
    var view: NSView?
    var printInfo = NSPrintInfo.shared.copy() as! NSPrintInfo
    var destination = PrintDestination.printer
    var jobTitle: String?
    var showsPrintPanel = true
    var showsProgressPanel = true
    var printPanel: NSPrintPanel?
    var canSpawnSeparateThread = false
    var pageOrder = NSPrintOperation.PageOrder.ascendingPageOrder
    var context: NSGraphicsContext?
    var currentPage = 0
    var pageRange = NSRange(location: 1, length: 0)
}

nonisolated(unsafe) private var currentPrintOperation: NSPrintOperation?

@objc @implementation
extension NSPrintOperation {
    @nonobjc private var state = PrintOperationState()

    /// Sets up a new operation; the factories in NSPrintingFactories.m call it.
    @nonobjc static func make(_ view: NSView, _ printInfo: NSPrintInfo?, toData data: NSMutableData?, path: String?, rect: NSRect, eps: Bool = false) -> NSPrintOperation {
        let operation = NSPrintOperation()
        operation.state.view = view
        if let printInfo { operation.state.printInfo = printInfo.copy() as! NSPrintInfo }
        if eps { operation.state.destination = .eps(data, path: path, rect: rect) }
        else if let data { operation.state.destination = .data(data, rect: rect) }
        else if let path { operation.state.destination = .file(path, rect: rect) }
        return operation
    }

    /// The operation that is running.
    @objc(currentOperation) class var current: NSPrintOperation? {
        get { currentPrintOperation }
        set { currentPrintOperation = newValue }
    }

    /// Whether the operation writes PDF.
    @objc(copyingOperation) var isCopyingOperation: Bool {
        @objc(isCopyingOperation) get {
            if case .printer = state.destination { return false }
            return true
        }
    }

    /// The best quality.
    @objc var preferredRenderingQuality: NSPrintOperation.RenderingQuality { .best }

    /// The title of the job.
    @objc var jobTitle: String? {
        get { state.jobTitle }
        set { state.jobTitle = newValue }
    }

    /// Whether the print panel would be shown.
    @objc var showsPrintPanel: Bool {
        get { state.showsPrintPanel }
        set { state.showsPrintPanel = newValue }
    }

    /// Whether the progress panel would be shown.
    @objc var showsProgressPanel: Bool {
        get { state.showsProgressPanel }
        set { state.showsProgressPanel = newValue }
    }

    /// The print panel, made when first asked for.
    @objc var printPanel: NSPrintPanel {
        get {
            if let panel = state.printPanel { return panel }
            let panel = NSPrintPanel()
            state.printPanel = panel
            return panel
        }
        set { state.printPanel = newValue }
    }

    /// Whether the operation may run on another thread.
    @objc var canSpawnSeparateThread: Bool {
        get { state.canSpawnSeparateThread }
        set { state.canSpawnSeparateThread = newValue }
    }

    /// The order pages are printed in.
    @objc var pageOrder: NSPrintOperation.PageOrder {
        get { state.pageOrder }
        set { state.pageOrder = newValue }
    }

    /// Runs the operation, then sends the delegate `printOperationDidRun:success:contextInfo:`.
    @objc(runOperationModalForWindow:delegate:didRunSelector:contextInfo:)
    func runModal(for docWindow: NSWindow, delegate: Any?, didRun didRunSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let success = run()
        sendDocumentCallback(delegate, didRunSelector, self, success, contextInfo)
    }

    /// Writes the pages as PDF. A job for a printer is written as PDF when
    /// its disposition is to save, to the saving URL or path; other jobs
    /// fail, as there is no print path here.
    @objc(runOperation) func run() -> Bool {
        guard let view = state.view else { return false }
        let target: (consumer: CGDataConsumer, data: NSMutableData?, rect: NSRect?)
        var scratch: NSMutableData?
        switch state.destination {
        case let .eps(_, _, rect):
            // The page is drawn as PDF first, then written as PostScript.
            let pdf = NSMutableData()
            guard let consumer = CGDataConsumer(data: pdf as CFMutableData) else { return false }
            scratch = pdf
            target = (consumer, pdf, rect)
        case let .data(data, rect):
            guard let consumer = CGDataConsumer(data: data as CFMutableData) else { return false }
            target = (consumer, data, rect)
        case let .file(path, rect):
            guard let consumer = CGDataConsumer(url: URL(fileURLWithPath: path) as CFURL) else { return false }
            target = (consumer, nil, rect)
        case .printer:
            let attributes = state.printInfo.dictionary()
            guard state.printInfo.jobDisposition == .save else { return false }
            let url = attributes["NSJobSavingURL"] as? URL
                ?? (attributes["NSSavePath"] as? String).flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0) }
            guard let url, let consumer = CGDataConsumer(url: url as CFURL) else { return false }
            target = (consumer, nil, nil)
        }
        let previous = currentPrintOperation
        currentPrintOperation = self
        defer {
            currentPrintOperation = previous
            state.currentPage = 0
        }
        let pages = target.rect.map { [(1, $0)] } ?? pageRects(of: view)
        guard !pages.isEmpty else { return false }
        state.pageRange = NSRange(location: pages[0].0, length: pages.count)
        var mediaBox = CGRect(origin: .zero, size: target.rect?.size ?? state.printInfo.paperSize)
        guard mediaBox.width > 0, mediaBox.height > 0, let cg = CGContext(consumer: target.consumer, mediaBox: &mediaBox, nil) else { return false }
        state.context = NSGraphicsContext(cgContext: cg, flipped: false)
        let ordered = state.pageOrder == .descendingPageOrder ? pages.reversed() : pages
        for (number, rect) in ordered {
            state.currentPage = number
            cg.beginPDFPage(nil)
            drawPage(of: view, rect: rect, on: mediaBox.size, into: cg)
            cg.endPDFPage()
        }
        cg.closePDF()
        state.context = nil
        if case let .eps(data, path, _) = state.destination, let scratch {
            guard let eps = encapsulatedPostScript(fromPDF: scratch as Data, title: state.jobTitle) else { return false }
            if let data { data.setData(eps) }
            if let path { return (try? eps.write(to: URL(fileURLWithPath: path), options: .atomic)) != nil }
        }
        return true
    }

    /// The first page of the PDF, drawn at twice its size on white, as Encapsulated PostScript.
    @nonobjc private final func encapsulatedPostScript(fromPDF pdf: Data, title: String?) -> Data? {
        guard let provider = CGDataProvider(data: pdf as CFData), let document = CGPDFDocument(provider),
              let page = document.page(at: 1) else { return nil }
        let box = page.getBoxRect(.mediaBox)
        let scale = 2.0
        let wide = max(Int((box.width * scale).rounded(.up)), 1), high = max(Int((box.height * scale).rounded(.up)), 1)
        var pixels = [UInt8](repeating: 255, count: wide * high * 4)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: wide * 4,
                                          space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            context.setFillColor(gray: 1, alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: wide, height: high))
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -box.minX, y: -box.minY)
            context.drawPDFPage(page)
            return true
        }
        guard drawn else { return nil }
        var rgb = [UInt8]()
        rgb.reserveCapacity(wide * high * 3)
        for index in stride(from: 0, to: pixels.count, by: 4) { rgb.append(contentsOf: pixels[index..<(index + 3)]) }
        return EncapsulatedPostScript.file(width: box.width, height: box.height, pixelsWide: wide, pixelsHigh: high, rgb: rgb, title: title)
    }

    /// The pages of the view: those it gives when it knows its page range, else its bounds.
    @nonobjc private final func pageRects(of view: NSView) -> [(Int, NSRect)] {
        // NSView's own pagination is not written yet; only a view that
        // gives its pages itself is paginated.
        let selector = #selector(NSView.knowsPageRange(_:))
        guard class_getMethodImplementation(type(of: view), selector) != class_getMethodImplementation(NSView.self, selector) else {
            return [(1, view.bounds)]
        }
        var range = NSRange(location: 1, length: 0)
        guard view.knowsPageRange(&range) else { return [(1, view.bounds)] }
        guard range.location > 0, range.length > 0 else { return [] }
        return (range.location..<(range.location + range.length)).map { ($0, view.rectForPage($0)) }
    }

    /// Draws one page's rectangle of the view, scaled to fit the page and centered on it.
    @nonobjc private final func drawPage(of view: NSView, rect: NSRect, on page: CGSize, into cg: CGContext) {
        guard rect.width > 0, rect.height > 0 else { return }
        let scale = min(page.width / rect.width, page.height / rect.height, 1)
        cg.saveGState()
        cg.translateBy(x: (page.width - rect.width * scale) / 2, y: (page.height - rect.height * scale) / 2)
        cg.scaleBy(x: scale, y: scale)
        if view.isFlipped {
            cg.translateBy(x: 0, y: rect.height)
            cg.scaleBy(x: 1, y: -1)
        }
        cg.translateBy(x: -rect.minX, y: -rect.minY)
        ViewRenderer.draw(view, base: view, into: cg, region: rect)
        cg.restoreGState()
    }

    /// The view printed.
    @objc var view: NSView? { state.view }

    /// The settings of the job.
    @objc var printInfo: NSPrintInfo {
        get { state.printInfo }
        set { state.printInfo = newValue.copy() as! NSPrintInfo }
    }

    /// The context pages are drawn in while the operation runs.
    @objc var context: NSGraphicsContext? { state.context }

    /// The pages of the last run.
    @objc var pageRange: NSRange { state.pageRange }

    /// The page being drawn, 0 when none is.
    @objc var currentPage: Int { state.currentPage }

    /// The context of the running operation.
    @objc func createContext() -> NSGraphicsContext? { state.context }

    /// Lets the context go.
    @objc func destroyContext() { state.context = nil }

    /// The result was written while the operation ran.
    @objc func deliverResult() -> Bool { true }

    /// Clears the running operation if it is this one.
    @objc(cleanUpOperation) func cleanUp() {
        if currentPrintOperation === self { currentPrintOperation = nil }
    }
}
#endif

#if os(macOS)
/// The entry the Objective-C factories use to make an operation.
extension NSPrintOperation {
    @objc(_appKitOperationWithView:printInfo:data:path:rect:)
    class func _appKitOperation(view: NSView, printInfo: NSPrintInfo?, data: NSMutableData?, path: String?, rect: NSRect) -> NSPrintOperation {
        make(view, printInfo, toData: data, path: path, rect: rect)
    }

    @objc(_appKitEPSOperationWithView:printInfo:data:path:rect:)
    class func _appKitEPSOperation(view: NSView, printInfo: NSPrintInfo?, data: NSMutableData?, path: String?, rect: NSRect) -> NSPrintOperation {
        make(view, printInfo, toData: data, path: path, rect: rect, eps: true)
    }
}
#endif
