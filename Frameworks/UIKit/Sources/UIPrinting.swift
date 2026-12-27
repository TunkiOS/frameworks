import Foundation
import CoreGraphics
import UIKitPrivate

// Printing. The settings, papers, printers, formatters and page renderers are
// whole; no print system is reachable here, so the print controller and the
// printer picker report printing as unavailable, the documented answer for a
// device that cannot print.

@objc @implementation
extension UIPrintInfo {
    @nonobjc final var settings = PrintSettings()

    /// QUIRK: print settings come from `printInfo()` and
    /// `printInfoWithDictionary:`, and making them with nothing raises
    /// NSGenericException; observed on Mac Catalyst 27.0, pinned by
    /// runClassCreationTests.
    @objc override init() {
        super.init()
        guard !InitGate.isOpen else { return }
        NSException(name: .genericException, reason: "Print settings are not made with init: use UIPrintInfo.printInfo().").raise()
    }

    /// Settings of the values, for the class itself.
    @nonobjc private static func make(settings: PrintSettings) -> UIPrintInfo {
        let made = InitGate.make { UIPrintInfo() }
        made.settings = settings
        return made
    }

    /// Settings read back, under the keys of the settings' dictionary; those the archive leaves out are the defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        var archived: [String: Any] = [:]
        for (key, type) in PrintSettings.archivedKeys {
            guard coder.containsValue(forKey: key) else { continue }
            switch type {
            case .text: archived[key] = coder.decodeObject(of: NSString.self, forKey: key) as String?
            case .number: archived[key] = coder.decodeInteger(forKey: key)
            }
        }
        settings = PrintSettings(dictionary: archived)
    }

    /// Writes the settings under the keys of their dictionary.
    ///
    /// QUIRK: an archive always has one copy and the sides printed on, which
    /// the dictionary leaves out at their defaults; observed on Mac Catalyst
    /// 27.0, pinned by runNewValueTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        for (key, value) in settings.dictionary {
            if let number = value as? Int { coder.encode(number, forKey: key) } else { coder.encode(value, forKey: key) }
        }
        coder.encode(settings.duplex, forKey: PrintSettings.Key.duplex)
        coder.encode(1, forKey: PrintSettings.Key.copies)
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { UIPrintInfo.make(settings: settings) }

    @objc class func printInfo() -> UIPrintInfo { make(settings: PrintSettings()) }

    @objc(printInfoWithDictionary:) class func printInfo(dictionary: [AnyHashable: Any]?) -> UIPrintInfo {
        make(settings: PrintSettings(dictionary: dictionary as? [String: Any]))
    }

    @objc var printerID: String? {
        get { settings.printerID }
        set { settings.printerID = newValue }
    }

    @objc var jobName: String {
        get { settings.jobName }
        set { settings.jobName = newValue }
    }

    @objc var outputType: UIPrintInfo.OutputType {
        get { UIPrintInfo.OutputType(rawValue: settings.outputType) ?? .general }
        set { settings.outputType = newValue.rawValue }
    }

    @objc var orientation: UIPrintInfo.Orientation {
        get { UIPrintInfo.Orientation(rawValue: settings.orientation) ?? .portrait }
        set { settings.orientation = newValue.rawValue }
    }

    @objc var duplex: UIPrintInfo.Duplex {
        get { UIPrintInfo.Duplex(rawValue: settings.duplex) ?? .none }
        set { settings.duplex = newValue.rawValue }
    }

    @objc var dictionaryRepresentation: [AnyHashable: Any] { settings.dictionary }
}

@objc @implementation
extension UIPrintPaper {
    @nonobjc final var size = CGSize.zero
    @nonobjc final var printable = CGRect.zero

    @objc(bestPaperForPageSize:withPapersFromArray:)
    class func bestPaper(forPageSize contentSize: CGSize, withPapersFrom paperList: [UIPrintPaper]) -> UIPrintPaper {
        if let index = PrintPaperChoice.best(for: contentSize, among: paperList.map(\.paperSize)) { return paperList[index] }
        let letter = UIPrintPaper()
        letter.size = PrintPaperChoice.letter.size
        letter.printable = PrintPaperChoice.letter.printable
        return letter
    }

    @objc var paperSize: CGSize { size }
    @objc var printableRect: CGRect { printable }
}

@objc(Deprecated_Nonfunctional) @implementation
extension UIPrintPaper {
    @objc func printRect() -> CGRect { .zero }
}

@objc @implementation
extension UIPrinter {
    @nonobjc final var address = NSURL(fileURLWithPath: "/")

    /// QUIRK: a printer comes from its address, and making one with nothing
    /// raises NSGenericException; observed on Mac Catalyst 27.0, pinned by
    /// runClassCreationTests.
    @objc override init() {
        super.init()
        guard !InitGate.isOpen else { return }
        NSException(name: .genericException, reason: "A printer is not made with init: use UIPrinter(url:).").raise()
    }

    /// The printer at the address, for the class itself.
    @nonobjc private static func make(address: NSURL) -> UIPrinter {
        let made = InitGate.make { UIPrinter() }
        made.address = address
        return made
    }

    @objc(printerWithURL:) class func printer(url: URL) -> UIPrinter { make(address: url as NSURL) }

    @objc(URL) var url: URL { address as URL }
    @objc var displayName: String { "" }
    @objc var displayLocation: String? { nil }
    @objc var supportedJobTypes: UIPrinter.JobTypes { [] }
    @objc var makeAndModel: String? { nil }
    @objc var supportsColor: Bool { false }
    @objc var supportsDuplex: Bool { false }

    /// Answers that the printer is not there: no printer can be reached here.
    @objc(contactPrinter:) func contactPrinter(_ completionHandler: ((Bool) -> Void)?) {
        guard let completionHandler else { return }
        DispatchQueue.main.async { completionHandler(false) }
    }
}

@objc @implementation
extension UIPrinterDestination {
    @nonobjc final var address: NSURL?
    @nonobjc final var name: String?
    @nonobjc final var record: NSData?

    /// QUIRK: a destination made with nothing has no address, though the
    /// property is declared non-null, and takes one when it is set; observed on
    /// Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc override init() { super.init() }

    @objc(initWithURL:) init(url: URL) {
        address = url as NSURL
        super.init()
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let values = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSData.self], forKey: DestinationKey.values) as? [String: Any]
        guard let values, let text = values[DestinationKey.address] as? String, let url = NSURL(string: text) else { return nil }
        address = url
        name = values[DestinationKey.name] as? String
        record = values[DestinationKey.record] as? NSData
        super.init()
    }

    /// Writes one dictionary of the values the destination has.
    ///
    /// QUIRK: a destination with no address is written and not read back;
    /// observed on Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var values: [String: Any] = [:]
        values[DestinationKey.address] = address?.absoluteString
        values[DestinationKey.name] = name
        values[DestinationKey.record] = record
        coder.encode(values as NSDictionary, forKey: DestinationKey.values)
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(URL) var url: URL! {
        get { address as URL? }
        set { address = newValue as NSURL? }
    }
    @objc var displayName: String? {
        get { name }
        set { name = newValue }
    }
    @objc var txtRecord: Data? {
        get { record as Data? }
        set { record = newValue as NSData? }
    }
}

/// The keys of a destination's archive, as the system's UIKit writes them.
private enum DestinationKey {
    static let values = "asDict"
    static let address = "uri"
    static let name = "display-name"
    static let record = "txt"
}

@objc @implementation
extension UIPrintServiceExtension {
    @objc(printerDestinationsForPrintInfo:) func printerDestinations(for printInfo: UIPrintInfo) -> [UIPrinterDestination] { [] }
}

/// The error every print request gets here.
private func printingNotAvailable() -> NSError {
    NSError(domain: UIPrintErrorDomain, code: UIPrintError.Code.notAvailable.rawValue)
}

@objc @implementation
extension UIPrintInteractionController {
    @nonobjc private static let sharedController = UIPrintInteractionController()

    @nonobjc final var info: UIPrintInfo?
    @nonobjc final var renderer: UIPrintPageRenderer?
    @nonobjc final var formatter: UIPrintFormatter?
    @nonobjc final var item: Any?
    @nonobjc final var items: [Any]?
    @nonobjc final var pageRange = false
    @nonobjc final var copies = true
    @nonobjc final var loadedPapers = false
    @nonobjc final var paperOrientation = true

    @objc(printingAvailable) class var isPrintingAvailable: Bool {
        @objc(isPrintingAvailable) get { false }
    }
    @objc class var printableUTIs: Set<String> { [] }
    @objc(canPrintURL:) class func canPrint(_ url: URL) -> Bool { false }
    @objc(canPrintData:) class func canPrint(_ data: Data) -> Bool { false }
    @objc(sharedPrintController) class var shared: UIPrintInteractionController { sharedController }

    @objc var printInfo: UIPrintInfo? {
        get { info }
        set { info = newValue }
    }
    @objc weak var delegate: (any UIPrintInteractionControllerDelegate)?
    @objc var showsPageRange: Bool {
        get { pageRange }
        set { pageRange = newValue }
    }
    @objc var showsNumberOfCopies: Bool {
        get { copies }
        set { copies = newValue }
    }
    @objc var showsPaperSelectionForLoadedPapers: Bool {
        get { loadedPapers }
        set { loadedPapers = newValue }
    }
    @objc var showsPaperOrientation: Bool {
        get { paperOrientation }
        set { paperOrientation = newValue }
    }
    @objc var printPaper: UIPrintPaper? { nil }
    @objc var printPageRenderer: UIPrintPageRenderer? {
        get { renderer }
        set { renderer = newValue }
    }
    @objc var printFormatter: UIPrintFormatter? {
        get { formatter }
        set { formatter = newValue }
    }
    @objc var printingItem: Any? {
        get { item }
        set { item = (newValue as? NSCopying)?.copy(with: nil) ?? newValue }
    }
    @objc var printingItems: [Any]? {
        get { items }
        set { items = newValue }
    }

    @objc(presentAnimated:completionHandler:)
    func present(animated: Bool, completionHandler completion: UIPrintInteractionController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(presentFromRect:inView:animated:completionHandler:)
    func present(from rect: CGRect, in view: UIView, animated: Bool,
                 completionHandler completion: UIPrintInteractionController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(presentFromBarButtonItem:animated:completionHandler:)
    func present(from item: UIBarButtonItem, animated: Bool,
                 completionHandler completion: UIPrintInteractionController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(printToPrinter:completionHandler:)
    func print(to printer: UIPrinter, completionHandler completion: UIPrintInteractionController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(dismissAnimated:) func dismiss(animated: Bool) {}

    /// Turns a request down: the block hears that nothing was printed, and why.
    @nonobjc private final func refuse(_ completion: UIPrintInteractionController.CompletionHandler?) -> Bool {
        completion?(self, false, printingNotAvailable())
        return false
    }
}

@objc @implementation
extension UIPrinterPickerController {
    @nonobjc final var selected: UIPrinter?

    @objc(printerPickerControllerWithInitiallySelectedPrinter:)
    class func picker(initiallySelectedPrinter printer: UIPrinter?) -> UIPrinterPickerController {
        let picker = UIPrinterPickerController()
        picker.selected = printer
        return picker
    }

    @objc var selectedPrinter: UIPrinter? { selected }
    @objc weak var delegate: (any UIPrinterPickerControllerDelegate)?

    @objc(presentAnimated:completionHandler:)
    func present(animated: Bool, completionHandler completion: UIPrinterPickerController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(presentFromRect:inView:animated:completionHandler:)
    func present(from rect: CGRect, in view: UIView, animated: Bool,
                 completionHandler completion: UIPrinterPickerController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(presentFromBarButtonItem:animated:completionHandler:)
    func present(from item: UIBarButtonItem, animated: Bool,
                 completionHandler completion: UIPrinterPickerController.CompletionHandler?) -> Bool {
        refuse(completion)
    }

    @objc(dismissAnimated:) func dismiss(animated: Bool) {}

    @nonobjc private final func refuse(_ completion: UIPrinterPickerController.CompletionHandler?) -> Bool {
        completion?(self, false, printingNotAvailable())
        return false
    }
}

@objc @implementation
extension UIPrintFormatter {
    @nonobjc final var maximumHeight = CGFloat.greatestFiniteMagnitude

    @objc override init() { super.init() }
    @nonobjc final var maximumWidth = CGFloat.greatestFiniteMagnitude
    @nonobjc final var wholeInsets = UIEdgeInsets.zero
    @nonobjc final var pageInsets = UIEdgeInsets.zero
    @nonobjc final var start = NSNotFound

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIPrintFormatter
        copy.maximumHeight = maximumHeight
        copy.maximumWidth = maximumWidth
        copy.wholeInsets = wholeInsets
        copy.pageInsets = pageInsets
        copy.copyContent(from: self)
        return copy
    }

    @nonobjc final weak var renderer: UIPrintPageRenderer?

    /// The renderer, held weakly; read and set through printPageRenderer
    /// (UnretainedReferences.m).
    /// QUIRK: setting it only records the renderer; the renderer's list of formatters is left alone. Observed
    /// on Mac Catalyst 27.0 by calling the private setPrintPageRenderer: on the system's UIKit and reading
    /// printFormatters; pinned by testSetters (runPropertyAttributeTests).
    @objc(_compatPrintPageRenderer) private var compatPrintPageRenderer: UIPrintPageRenderer? {
        get { renderer }
        set { renderer = newValue }
    }

    /// Takes the formatter out of its renderer; it keeps its start page.
    @objc func removeFromPrintPageRenderer() {
        guard let owner = renderer else { return }
        owner.formatters.removeAll { $0 === self }
        renderer = nil
    }

    /// QUIRK: the content is not limited until a limit is set (both limits start at the largest double, not
    /// zero); observed by reading a new formatter on Mac Catalyst 27.0, pinned by testPrintFormatters.
    @objc var maximumContentHeight: CGFloat {
        get { maximumHeight }
        set { maximumHeight = newValue }
    }
    @objc var maximumContentWidth: CGFloat {
        get { maximumWidth }
        set { maximumWidth = newValue }
    }
    @objc var contentInsets: UIEdgeInsets {
        get { wholeInsets }
        set { wholeInsets = newValue }
    }
    @objc var perPageContentInsets: UIEdgeInsets {
        get { pageInsets }
        set { pageInsets = newValue }
    }
    @objc var startPage: Int {
        get { start }
        set { start = newValue }
    }

    /// The pages the content takes in the renderer's content area; zero outside a renderer or before a job sets
    /// its paper.
    @objc var pageCount: Int {
        guard let page = contentRect(), page.height > 0 else { return 0 }
        return PrintPages.pageCount(contentHeight: contentHeight(width: min(page.width, maximumWidth)),
                                    pageHeight: page.height, maximum: maximumHeight)
    }

    @objc var requiresMainThread: Bool { true }

    @objc(rectForPageAtIndex:) func rectForPage(at pageIndex: Int) -> CGRect {
        guard start != NSNotFound, PrintPages.covers(start: start, count: pageCount, page: pageIndex),
              let page = contentRect() else { return .zero }
        return page
    }

    /// Draws the slice of the content that falls on a page.
    @objc(drawInRect:forPageAtIndex:) func draw(in rect: CGRect, forPageAt pageIndex: Int) {
        guard start != NSNotFound, pageIndex >= start, let context = UIGraphicsGetCurrentContext() else { return }
        let perPage = min(rect.height, maximumHeight)
        context.saveGState()
        context.clip(to: rect)
        context.translateBy(x: rect.minX, y: rect.minY - CGFloat(pageIndex - start) * perPage)
        drawContent(width: min(rect.width, maximumWidth))
        context.restoreGState()
    }
}

extension UIPrintFormatter {
    /// The renderer's content area for this formatter's pages.
    @nonobjc final func contentRect() -> CGRect? {
        guard let renderer = printPageRenderer, renderer.paperRect.height > 0 else { return nil }
        return PrintPages.contentRect(paper: renderer.paperRect, printable: renderer.printableRect,
                                      header: renderer.headerHeight, footer: renderer.footerHeight,
                                      insets: (pageInsets.top, pageInsets.left, pageInsets.bottom, pageInsets.right))
    }

    /// The height the content takes at a width; nothing for a plain formatter.
    @nonobjc func contentHeight(width: CGFloat) -> CGFloat {
        if let text = self as? UISimpleTextPrintFormatter, let string = text.attributedText {
            return string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                       options: [.usesLineFragmentOrigin], context: nil).height.rounded(.up)
        }
        if let view = (self as? UIViewPrintFormatter)?.view { return view.bounds.height }
        return 0
    }

    /// Draws the whole content from the origin.
    @nonobjc func drawContent(width: CGFloat) {
        if let text = self as? UISimpleTextPrintFormatter, let string = text.attributedText {
            string.draw(with: CGRect(x: 0, y: 0, width: width, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin], context: nil)
        } else if let formatter = self as? UIViewPrintFormatter {
            formatter.view.draw(formatter.view.bounds, for: formatter)
        }
    }

    /// Takes the content of another formatter of the same class.
    @nonobjc func copyContent(from other: UIPrintFormatter) {
        if let text = self as? UISimpleTextPrintFormatter, let source = other as? UISimpleTextPrintFormatter {
            text.textRecord = source.textRecord
        } else if let markup = self as? UIMarkupTextPrintFormatter, let source = other as? UIMarkupTextPrintFormatter {
            markup.markup = source.markup
        } else if let view = self as? UIViewPrintFormatter, let source = other as? UIViewPrintFormatter {
            view.printed = source.printed
        }
    }
}

/// A text formatter's text and the attributes it is drawn with.
struct PrintTextRecord {
    var text: NSAttributedString?
    var font: UIFont?
    var color: UIColor? = UIColor.black
    var alignment = NSTextAlignment.natural
    /// Whether the text came as a plain string, so the font, color and alignment apply to it.
    var plain = true

    var attributed: NSAttributedString? {
        guard let text else { return nil }
        guard plain else { return text }
        var attributes: [NSAttributedString.Key: Any] = [:]
        if let font { attributes[.font] = font }
        if let color { attributes[.foregroundColor] = color }
        if alignment != .natural {
            let style = NSMutableParagraphStyle()
            style.alignment = alignment
            attributes[.paragraphStyle] = style
        }
        return NSAttributedString(string: text.string, attributes: attributes)
    }
}

@objc @implementation
extension UISimpleTextPrintFormatter {
    @nonobjc final var textRecord = PrintTextRecord()

    @objc override init() { super.init() }

    @objc(initWithText:) convenience init(text: String) {
        self.init()
        textRecord.text = NSAttributedString(string: text)
    }

    @objc(initWithAttributedText:) convenience init(attributedText: NSAttributedString) {
        self.init()
        textRecord.text = attributedText.copy() as? NSAttributedString
        textRecord.plain = false
    }

    @objc var text: String? {
        get { textRecord.text?.string }
        set {
            textRecord.text = newValue.map { NSAttributedString(string: $0) }
            textRecord.plain = true
        }
    }

    /// The text with its attributes; plain text gets the formatter's font, color and alignment.
    @objc var attributedText: NSAttributedString? {
        get { textRecord.attributed }
        set {
            textRecord.text = newValue?.copy() as? NSAttributedString
            textRecord.plain = false
        }
    }

    @objc var font: UIFont? {
        get { textRecord.font }
        set { textRecord.font = newValue }
    }

    @objc var color: UIColor? {
        get { textRecord.color }
        set { textRecord.color = newValue }
    }

    @objc var textAlignment: NSTextAlignment {
        get { textRecord.alignment }
        set { textRecord.alignment = newValue }
    }
}

@objc @implementation
extension UIMarkupTextPrintFormatter {
    @nonobjc final var markup: String?

    @objc override init() { super.init() }

    @objc(initWithMarkupText:) convenience init(markupText: String) {
        self.init()
        markup = markupText
    }

    @objc var markupText: String? {
        get { markup }
        set { markup = newValue }
    }
}

@objc @implementation
extension UIViewPrintFormatter {
    @nonobjc final var printed: UIView?

    @objc override init() { super.init() }

    @objc var view: UIView { printed ?? UIView() }
}

@objc(UIPrintFormatter) @implementation
extension UIView {
    @objc func viewPrintFormatter() -> UIViewPrintFormatter {
        let formatter = UIViewPrintFormatter()
        formatter.printed = self
        return formatter
    }

    @objc(drawRect:forViewPrintFormatter:) func draw(_ rect: CGRect, for formatter: UIViewPrintFormatter) {
        draw(rect)
    }
}

@objc @implementation
extension UIPrintPageRenderer {
    @nonobjc final var formatters: [UIPrintFormatter] = []
    @nonobjc final var header: CGFloat = 0
    @nonobjc final var footer: CGFloat = 0
    @nonobjc final var paper = CGRect.zero
    @nonobjc final var printable = CGRect.zero

    @objc var headerHeight: CGFloat {
        get { header }
        set { header = newValue }
    }
    @objc var footerHeight: CGFloat {
        get { footer }
        set { footer = newValue }
    }

    /// The paper; a job sets it, and a program that draws pages itself sets it by key.
    @objc var paperRect: CGRect { paper }
    @objc var printableRect: CGRect { printable }

    @objc var numberOfPages: Int {
        PrintPages.numberOfPages(formatters.filter { $0.startPage != NSNotFound }.map { ($0.startPage, $0.pageCount) })
    }

    @objc var printFormatters: [UIPrintFormatter]? {
        get { formatters }
        set {
            for formatter in formatters { formatter.renderer = nil }
            formatters = newValue ?? []
            for formatter in formatters { formatter.renderer = self }
        }
    }

    @objc(printFormattersForPageAtIndex:) func printFormattersForPage(at pageIndex: Int) -> [UIPrintFormatter]? {
        let found = formatters.filter { $0.startPage != NSNotFound && PrintPages.covers(start: $0.startPage, count: $0.pageCount, page: pageIndex) }
        return found.isEmpty ? nil : found
    }

    @objc(addPrintFormatter:startingAtPageAtIndex:) func addPrintFormatter(_ formatter: UIPrintFormatter, startingAtPageAt pageIndex: Int) {
        formatter.removeFromPrintPageRenderer()
        formatter.startPage = pageIndex
        formatter.renderer = self
        formatters.append(formatter)
    }

    @objc(currentRenderingQualityForRequestedRenderingQuality:)
    func currentRenderingQuality(forRequested requestedRenderingQuality: UIPrintRenderingQuality) -> UIPrintRenderingQuality { .best }

    @objc(prepareForDrawingPages:) func prepare(forDrawingPages range: NSRange) {}

    @objc(drawPageAtIndex:inRect:) func drawPage(at pageIndex: Int, in printableRect: CGRect) {
        let content = CGRect(x: printableRect.minX, y: printableRect.minY + header,
                             width: printableRect.width, height: max(0, printableRect.height - header - footer))
        if header > 0 {
            drawHeaderForPage(at: pageIndex, in: CGRect(x: printableRect.minX, y: printableRect.minY, width: printableRect.width, height: header))
        }
        drawContentForPage(at: pageIndex, in: content)
        for formatter in printFormattersForPage(at: pageIndex) ?? [] {
            drawPrintFormatter(formatter, forPageAt: pageIndex)
        }
        if footer > 0 {
            drawFooterForPage(at: pageIndex, in: CGRect(x: printableRect.minX, y: printableRect.maxY - footer, width: printableRect.width, height: footer))
        }
    }

    @objc(drawPrintFormatter:forPageAtIndex:) func drawPrintFormatter(_ printFormatter: UIPrintFormatter, forPageAt pageIndex: Int) {
        printFormatter.draw(in: printFormatter.rectForPage(at: pageIndex), forPageAt: pageIndex)
    }

    @objc(drawHeaderForPageAtIndex:inRect:) func drawHeaderForPage(at pageIndex: Int, in headerRect: CGRect) {}
    @objc(drawContentForPageAtIndex:inRect:) func drawContentForPage(at pageIndex: Int, in contentRect: CGRect) {}
    @objc(drawFooterForPageAtIndex:inRect:) func drawFooterForPage(at pageIndex: Int, in footerRect: CGRect) {}
}

extension UIPrintPageRenderer {
    /// Sets the paper by key, as programs that draw pages into a PDF context do.
    @objc public override func setValue(_ value: Any?, forKey key: String) {
        guard key == "paperRect" || key == "printableRect", let rect = Self.rect(from: value) else {
            return super.setValue(value, forKey: key)
        }
        switch key {
        case "paperRect": paper = rect
        case "printableRect": printable = rect
        default: super.setValue(value, forKey: key)
        }
    }

    /// The rectangle a value holds: a rectangle, or a value object of one.
    @nonobjc static func rect(from value: Any?) -> CGRect? {
        if let rect = value as? CGRect { return rect }
        guard let boxed = value as? NSValue, String(cString: boxed.objCType).hasPrefix("{CGRect") else { return nil }
        var rect = CGRect.zero
        boxed.getValue(&rect, size: MemoryLayout<CGRect>.size)
        return rect
    }
}
