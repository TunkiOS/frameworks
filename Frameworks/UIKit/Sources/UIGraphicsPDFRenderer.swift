import Foundation
import CoreGraphics

// PDF documents drawn with UIKit's top-left origin: the renderer and its
// context, and the older PDF context functions, over one document type.

/// A PDF document being drawn: its Core Graphics context, where the bytes
/// go, and the page open now.
final class PDFDocumentSession {
    /// US Letter, the page size of empty bounds.
    static let letter = CGRect(x: 0, y: 0, width: 612, height: 792)

    let context: CGContext
    let defaultBounds: CGRect
    private(set) var pageBounds: CGRect
    private(set) var pageOpen = false
    private(set) var pages = 0
    private var closed = false

    /// A document writing to a consumer, or nil when Core Graphics cannot make one.
    init?(consumer: CGDataConsumer, bounds: CGRect, info: [String: Any]?) {
        let page = bounds.isEmpty ? PDFDocumentSession.letter : bounds
        var media = page
        guard let context = CGContext(consumer: consumer, mediaBox: &media, info as CFDictionary?) else { return nil }
        self.context = context
        defaultBounds = page
        pageBounds = page
    }

    /// Ends the open page, if any, and begins one, flipped so that y grows downward.
    func beginPage(bounds: CGRect?, info: [String: Any]?) {
        endPage()
        let page = bounds.map { $0.isEmpty ? defaultBounds : $0 } ?? defaultBounds
        var details = info ?? [:]
        details[kCGPDFContextMediaBox as String] = Data(bytes: [page], count: MemoryLayout<CGRect>.size) as CFData
        context.beginPDFPage(details as CFDictionary)
        context.translateBy(x: 0, y: page.maxY + page.minY)
        context.scaleBy(x: 1, y: -1)
        ContextBase.settle(context, as: CGAffineTransform(scaleX: 1, y: -1))
        pageBounds = page
        pageOpen = true
        pages += 1
    }

    func endPage() {
        guard pageOpen else { return }
        context.endPDFPage()
        pageOpen = false
    }

    /// Ends the page and the document.
    func close() {
        guard !closed else { return }
        endPage()
        context.closePDF()
        closed = true
    }

    /// A rectangle of the page in the document's own unflipped space.
    func defaultSpace(_ rect: CGRect) -> CGRect { rect.applying(context.ctm) }

    func link(_ url: URL, _ rect: CGRect) {
        guard pageOpen else { return }
        context.setURL(url as CFURL, for: defaultSpace(rect))
    }

    func addDestination(_ name: String, _ point: CGPoint) {
        guard pageOpen else { return }
        context.addDestination(name as CFString, at: point)
    }

    func linkDestination(_ name: String, _ rect: CGRect) {
        guard pageOpen else { return }
        context.setDestination(name as CFString, for: defaultSpace(rect))
    }
}

/// The document the next PDF renderer context is made for.
enum PDFRendering {
    private static let key = "_compatPDFRenderingTarget"

    /// The data a renderer is writing into, set on this thread while it runs.
    static var target: NSMutableData? {
        get { Thread.current.threadDictionary[key] as? NSMutableData }
        set { Thread.current.threadDictionary[key] = newValue }
    }

    /// The documents by their contexts, for the contexts handed to drawing code.
    nonisolated(unsafe) static var sessions: [ObjectIdentifier: PDFDocumentSession] = [:]
    static let lock = NSLock()

    static func session(for context: CGContext) -> PDFDocumentSession? {
        lock.lock(); defer { lock.unlock() }
        return sessions[ObjectIdentifier(context)]
    }

    static func register(_ session: PDFDocumentSession?, for context: CGContext) {
        lock.lock(); defer { lock.unlock() }
        sessions[ObjectIdentifier(context)] = session
    }
}

@objc @implementation
extension UIGraphicsPDFRendererFormat {
    /// The document's information.
    @objc var documentInfo: [String: Any] {
        get { formatRecord.documentInfo }
        set { formatRecord.documentInfo = newValue }
    }
}

@objc @implementation
extension UIGraphicsPDFRendererContext {
    @nonobjc private final var session: PDFDocumentSession? { contextRecord.context.flatMap { PDFRendering.session(for: $0) } }

    @objc var pdfContextBounds: CGRect { session?.pageBounds ?? contextRecord.bounds }

    @objc func beginPage() { session?.beginPage(bounds: nil, info: nil) }

    @objc(beginPageWithBounds:pageInfo:) func beginPage(withBounds bounds: CGRect, pageInfo: [String: Any]) {
        session?.beginPage(bounds: bounds, info: pageInfo)
    }

    @objc(setURL:forRect:) func setURL(_ url: URL, for rect: CGRect) { session?.link(url, rect) }

    @objc(addDestinationWithName:atPoint:) func addDestination(withName name: String, at point: CGPoint) {
        session?.addDestination(name, point)
    }

    @objc(setDestinationWithName:forRect:) func setDestinationWithName(_ name: String, for rect: CGRect) {
        session?.linkDestination(name, rect)
    }
}

@objc @implementation
extension UIGraphicsPDFRenderer {
    /// A renderer of US Letter pages in the default PDF format, whose bounds are empty.
    @objc override init() {
        super.init(bounds: .zero, format: UIGraphicsPDFRendererFormat.default())
    }

    /// A renderer of pages of the bounds; empty bounds give US Letter pages.
    @objc(initWithBounds:format:) override init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        let own = (format as? UIGraphicsPDFRendererFormat) ?? UIGraphicsPDFRendererFormat.default()
        super.init(bounds: bounds.isEmpty ? PDFDocumentSession.letter : bounds, format: own)
    }

    @objc public override class func rendererContextClass() -> AnyClass { UIGraphicsPDFRendererContext.self }

    /// A PDF context writing into the data of the renderer that is running.
    @objc(contextWithFormat:) public override class func context(with format: UIGraphicsRendererFormat) -> CGContext? {
        let data = PDFRendering.target ?? NSMutableData()
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let session = PDFDocumentSession(consumer: consumer, bounds: format.bounds,
                                               info: (format as? UIGraphicsPDFRendererFormat)?.documentInfo) else { return nil }
        PDFRendering.register(session, for: session.context)
        return session.context
    }

    /// The document's bytes; empty when the drawing code began no page.
    /// QUIRK: a document of no pages is no data at all; observed on Mac
    /// Catalyst 27.0, pinned by runRendererExtrasTests.
    @objc(PDFDataWithActions:) func pdfData(actions: (UIGraphicsPDFRendererContext) -> Void) -> Data {
        let data = NSMutableData()
        let previous = PDFRendering.target
        PDFRendering.target = data
        defer { PDFRendering.target = previous }
        var pages = 0
        try? runDrawingActions({ actions($0 as! UIGraphicsPDFRendererContext) }, completionActions: { handed in
            guard let session = PDFRendering.session(for: handed.cgContext) else { return }
            session.close()
            pages = session.pages
            PDFRendering.register(nil, for: handed.cgContext)
        })
        return pages > 0 ? data as Data : Data()
    }

    @objc(writePDFToURL:withActions:error:) func writePDF(to url: URL, withActions actions: (UIGraphicsPDFRendererContext) -> Void) throws {
        try pdfData(actions: actions).write(to: url, options: .atomic)
    }
}

// The older functions keep a stack of documents beside the context stack.

private enum PDFContexts {
    private static let key = "_compatPDFContextStack"

    static var stack: [PDFDocumentSession] {
        get { Thread.current.threadDictionary[key] as? [PDFDocumentSession] ?? [] }
        set { Thread.current.threadDictionary[key] = newValue }
    }

    static func begin(_ session: PDFDocumentSession) {
        stack.append(session)
        GraphicsContexts.stack.contexts.append(session.context)
    }
}

@_cdecl("UIGraphicsBeginPDFContextToData")
public func _compatBeginPDFContextToData(_ data: NSMutableData, _ bounds: CGRect, _ documentInfo: NSDictionary?) {
    guard let consumer = CGDataConsumer(data: data as CFMutableData),
          let session = PDFDocumentSession(consumer: consumer, bounds: bounds, info: documentInfo as? [String: Any]) else { return }
    PDFContexts.begin(session)
}

/// QUIRK: a file that cannot be made raises an internal inconsistency
/// exception; observed on Mac Catalyst 27.0, pinned by runRendererExtrasTests.
@_cdecl("UIGraphicsBeginPDFContextToFile")
public func _compatBeginPDFContextToFile(_ path: NSString, _ bounds: CGRect, _ documentInfo: NSDictionary?) -> Bool {
    guard let consumer = CGDataConsumer(url: URL(fileURLWithPath: path as String) as CFURL),
          let session = PDFDocumentSession(consumer: consumer, bounds: bounds, info: documentInfo as? [String: Any]) else {
        NSException(name: .internalInconsistencyException,
                    reason: "UIGraphicsBeginPDFContextToFile() failed to allocate CGPDFContext: bounds={{\(bounds.minX), \(bounds.minY)}, {\(bounds.width), \(bounds.height)}}, path=\(path), documentInfo=\(documentInfo.map { "\($0)" } ?? "(null)"). Use UIGraphicsPDFRenderer to avoid this assert.").raise()
        return false
    }
    PDFContexts.begin(session)
    return true
}

@c @implementation
public func UIGraphicsBeginPDFPage() { PDFContexts.stack.last?.beginPage(bounds: nil, info: nil) }

@_cdecl("UIGraphicsBeginPDFPageWithInfo")
public func _compatBeginPDFPageWithInfo(_ bounds: CGRect, _ pageInfo: NSDictionary?) {
    PDFContexts.stack.last?.beginPage(bounds: bounds, info: pageInfo as? [String: Any])
}

@c @implementation
public func UIGraphicsEndPDFContext() {
    guard let session = PDFContexts.stack.popLast() else { return }
    session.close()
    let contexts = GraphicsContexts.stack
    if let index = contexts.contexts.lastIndex(where: { $0 === session.context }) { contexts.contexts.remove(at: index) }
}

@c @implementation
public func UIGraphicsGetPDFContextBounds() -> CGRect { PDFContexts.stack.last?.pageBounds ?? .zero }

@_cdecl("UIGraphicsSetPDFContextURLForRect")
public func _compatSetPDFContextURLForRect(_ url: NSURL, _ rect: CGRect) { PDFContexts.stack.last?.link(url as URL, rect) }

@_cdecl("UIGraphicsAddPDFContextDestinationAtPoint")
public func _compatAddPDFContextDestinationAtPoint(_ name: NSString, _ point: CGPoint) {
    PDFContexts.stack.last?.addDestination(name as String, point)
}

@_cdecl("UIGraphicsSetPDFContextDestinationForRect")
public func _compatSetPDFContextDestinationForRect(_ name: NSString, _ rect: CGRect) {
    PDFContexts.stack.last?.linkDestination(name as String, rect)
}
