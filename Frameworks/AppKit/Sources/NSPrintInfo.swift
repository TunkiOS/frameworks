#if os(macOS)
import AppKitPrivate
import Foundation

/// The attribute keys, by the values the system's constants hold.
private enum PrintKey {
    static let paperName = "NSPaperName", paperSize = "NSPaperSize", orientation = "NSOrientation"
    static let scalingFactor = "NSScalingFactor", leftMargin = "NSLeftMargin", rightMargin = "NSRightMargin"
    static let topMargin = "NSTopMargin", bottomMargin = "NSBottomMargin"
    static let horizontallyCentered = "NSHorizontallyCentered", verticallyCentered = "NSVerticallyCentered"
    // QUIRK: the system's constant for horizontal pagination is spelled "NSHorizonalPagination"; read from its data symbol on macOS 27.0.1, pinned by PrintingTests.
    static let horizontalPagination = "NSHorizonalPagination", verticalPagination = "NSVerticalPagination"
    static let jobDisposition = "NSJobDisposition", selectionOnly = "NSPrintSelectionOnly", printer = "NSPrinter"
}

/// The settings new print info starts with, as the system's defaults read on macOS 27.0.1.
private func defaultPrintAttributes() -> NSMutableDictionary {
    let letter = PaperSizes.paper(named: "na-letter")!
    return NSMutableDictionary(dictionary: [
        PrintKey.paperName: letter.name, PrintKey.paperSize: NSValue(size: NSSize(width: letter.width, height: letter.height)),
        PrintKey.orientation: 0, PrintKey.scalingFactor: 1.0,
        PrintKey.leftMargin: 0.0, PrintKey.rightMargin: 0.0, PrintKey.topMargin: 0.0, PrintKey.bottomMargin: 0.0,
        PrintKey.horizontallyCentered: true, PrintKey.verticallyCentered: true,
        PrintKey.horizontalPagination: 2, PrintKey.verticalPagination: 0,
        PrintKey.jobDisposition: "NSPrintSpoolJob", PrintKey.selectionOnly: false,
        "NSCopies": 1, "NSFirstPage": 1, "NSLastPage": Int(Int32.max), "NSPrintAllPages": true, "NSMustCollate": true,
        "NSPagesAcross": 1, "NSPagesDown": 1, "NSDetailedErrorReporting": false, "NSPrintProtected": false,
        "NSJobSavingFileNameExtensionHidden": false, "NSSavePath": "", "NSFaxNumber": "",
        "NSDestinationFormat": "com.apple.documentformat.default",
    ])
}

nonisolated(unsafe) private var sharedInfo: NSPrintInfo?

@objc @implementation
extension NSPrintInfo {
    @nonobjc private var attributes = defaultPrintAttributes()

    /// The settings used when none are given, made on first use.
    @objc(sharedPrintInfo) class var shared: NSPrintInfo {
        get {
            if let sharedInfo { return sharedInfo }
            let made = NSPrintInfo()
            sharedInfo = made
            return made
        }
        set { sharedInfo = newValue }
    }

    /// The defaults with the attributes given laid over them.
    @objc(initWithDictionary:) init(dictionary attributes: [NSPrintInfo.AttributeKey: Any]) {
        super.init()
        for (key, value) in attributes { self.attributes[key.rawValue] = value }
    }

    /// The attributes of an archive laid over the defaults.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        let decoded = coder.allowsKeyedCoding ? coder.decodeObject(forKey: "NSAttributes") : coder.decodeObject()
        if let decoded = decoded as? [AnyHashable: Any] {
            for (key, value) in decoded { attributes[key] = value }
        }
    }

    /// The default settings.
    @objc convenience override init() { self.init(dictionary: [:]) }

    /// Writes the attributes under NSAttributes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let plain = attributes.mutableCopy() as! NSMutableDictionary
        plain.removeObject(forKey: PrintKey.printer)
        if coder.allowsKeyedCoding { coder.encode(plain, forKey: "NSAttributes") } else { coder.encode(plain) }
    }

    /// Another print info of the same attributes.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSPrintInfo()
        copy.attributes = attributes.mutableCopy() as! NSMutableDictionary
        return copy
    }

    /// The attributes, live.
    @objc func dictionary() -> NSMutableDictionary { attributes }

    @nonobjc private final func number(_ key: String) -> NSNumber? { attributes[key] as? NSNumber }

    /// The name of the paper. Naming a known paper sets its size, turned for
    /// the orientation.
    /// QUIRK: a name the system does not know is ignored, leaving the name and
    /// size as they were; observed on macOS 27.0.1, pinned by PrintingTests.
    @objc var paperName: NSPrinter.PaperName? {
        get { (attributes[PrintKey.paperName] as? String).map(NSPrinter.PaperName.init(rawValue:)) }
        set {
            guard let name = newValue?.rawValue, let paper = PaperSizes.paper(named: name) else { return }
            attributes[PrintKey.paperName] = name
            let size = PaperSizes.oriented(width: paper.width, height: paper.height, landscape: orientation == .landscape)
            attributes[PrintKey.paperSize] = NSValue(size: NSSize(width: size.width, height: size.height))
        }
    }

    /// The size of the paper as it lies. Its shape sets the orientation, and
    /// the size of a known paper names it.
    /// QUIRK: a size on its side makes the orientation landscape and an
    /// upright one portrait, whatever the orientation was; observed on
    /// macOS 27.0.1, pinned by PrintingTests.
    @objc var paperSize: NSSize {
        get { (attributes[PrintKey.paperSize] as? NSValue)?.sizeValue ?? NSSize(width: 612, height: 792) }
        set {
            attributes[PrintKey.paperSize] = NSValue(size: newValue)
            attributes[PrintKey.orientation] = (newValue.width > newValue.height ? NSPrintInfo.PaperOrientation.landscape : .portrait).rawValue
            if let paper = PaperSizes.paper(width: newValue.width, height: newValue.height) {
                attributes[PrintKey.paperName] = paper.name
            } else {
                attributes.removeObject(forKey: PrintKey.paperName)
            }
        }
    }

    /// Portrait or landscape; changing it turns the paper.
    @objc var orientation: NSPrintInfo.PaperOrientation {
        get { NSPrintInfo.PaperOrientation(rawValue: number(PrintKey.orientation)?.intValue ?? 0) ?? .portrait }
        set {
            let size = paperSize
            let turned = PaperSizes.oriented(width: size.width, height: size.height, landscape: newValue == .landscape)
            attributes[PrintKey.paperSize] = NSValue(size: NSSize(width: turned.width, height: turned.height))
            attributes[PrintKey.orientation] = newValue.rawValue
        }
    }

    /// How much the printing is scaled.
    @objc var scalingFactor: CGFloat {
        get { CGFloat(number(PrintKey.scalingFactor)?.doubleValue ?? 1) }
        set { attributes[PrintKey.scalingFactor] = Double(newValue) }
    }

    /// The left margin.
    @objc var leftMargin: CGFloat {
        get { CGFloat(number(PrintKey.leftMargin)?.doubleValue ?? 0) }
        set { attributes[PrintKey.leftMargin] = Double(newValue) }
    }

    /// The right margin.
    @objc var rightMargin: CGFloat {
        get { CGFloat(number(PrintKey.rightMargin)?.doubleValue ?? 0) }
        set { attributes[PrintKey.rightMargin] = Double(newValue) }
    }

    /// The top margin.
    @objc var topMargin: CGFloat {
        get { CGFloat(number(PrintKey.topMargin)?.doubleValue ?? 0) }
        set { attributes[PrintKey.topMargin] = Double(newValue) }
    }

    /// The bottom margin.
    @objc var bottomMargin: CGFloat {
        get { CGFloat(number(PrintKey.bottomMargin)?.doubleValue ?? 0) }
        set { attributes[PrintKey.bottomMargin] = Double(newValue) }
    }

    /// Whether the image is centered across the page.
    @objc(horizontallyCentered) var isHorizontallyCentered: Bool {
        @objc(isHorizontallyCentered) get { number(PrintKey.horizontallyCentered)?.boolValue ?? true }
        @objc(setHorizontallyCentered:) set { attributes[PrintKey.horizontallyCentered] = newValue }
    }

    /// Whether the image is centered down the page.
    @objc(verticallyCentered) var isVerticallyCentered: Bool {
        @objc(isVerticallyCentered) get { number(PrintKey.verticallyCentered)?.boolValue ?? true }
        @objc(setVerticallyCentered:) set { attributes[PrintKey.verticallyCentered] = newValue }
    }

    /// How the image is split across pages.
    @objc var horizontalPagination: NSPrintInfo.PaginationMode {
        get { NSPrintInfo.PaginationMode(rawValue: number(PrintKey.horizontalPagination)?.uintValue ?? 2) ?? .clip }
        set { attributes[PrintKey.horizontalPagination] = newValue.rawValue }
    }

    /// How the image is split down pages.
    @objc var verticalPagination: NSPrintInfo.PaginationMode {
        get { NSPrintInfo.PaginationMode(rawValue: number(PrintKey.verticalPagination)?.uintValue ?? 0) ?? .automatic }
        set { attributes[PrintKey.verticalPagination] = newValue.rawValue }
    }

    /// What becomes of the job.
    @objc var jobDisposition: NSPrintInfo.JobDisposition {
        get { NSPrintInfo.JobDisposition(rawValue: attributes[PrintKey.jobDisposition] as? String ?? "NSPrintSpoolJob") }
        set { attributes[PrintKey.jobDisposition] = newValue.rawValue }
    }

    /// Nothing is missing from the settings.
    @objc func setUpPrintOperationDefaultValues() {}

    /// The paper less the edges a printer cannot reach.
    /// QUIRK: 18 points left, right and top and 40 at the bottom, as the system gave for US Letter with the default printer on macOS 27.0.1; pinned by PrintingTests.
    @objc var imageablePageBounds: NSRect {
        let size = paperSize
        let bounds = PaperSizes.imageableBounds(width: size.width, height: size.height)
        return NSRect(x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height)
    }

    /// The name of the paper shown to the user.
    @objc var localizedPaperName: String? { paperName.flatMap { PaperSizes.paper(named: $0.rawValue)?.localizedName } }

    /// Whether only the selection is printed.
    @objc(selectionOnly) var isSelectionOnly: Bool {
        @objc(isSelectionOnly) get { number(PrintKey.selectionOnly)?.boolValue ?? false }
        @objc(setSelectionOnly:) set { attributes[PrintKey.selectionOnly] = newValue }
    }
}
#endif
