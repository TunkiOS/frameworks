#if os(macOS)
import AppKitPrivate
import ApplicationServices
import Foundation

/// The text of the PostScript printer description of the system's printer of the name.
func systemPrinterDescriptionText(named name: String) -> String? {
    var list: Unmanaged<CFArray>?
    guard PMServerCreatePrinterList(nil, &list) == noErr, let printers = list?.takeRetainedValue() else { return nil }
    for index in 0..<CFArrayGetCount(printers) {
        let printer = PMPrinter(CFArrayGetValueAtIndex(printers, index))!
        guard PMPrinterGetName(printer) as String? == name else { continue }
        var url: Unmanaged<CFURL>?
        guard PMPrinterCopyDescriptionURL(printer, kPMPPDDescriptionType as CFString, &url) == noErr,
              let file = url?.takeRetainedValue() as URL?, let data = try? Data(contentsOf: file) else { return nil }
        return String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1)
    }
    return nil
}

/// The printers the system's print server lists: name and make and model.
private func systemPrinters() -> [(name: String, type: String)] {
    var list: Unmanaged<CFArray>?
    guard PMServerCreatePrinterList(nil, &list) == noErr, let printers = list?.takeRetainedValue() else { return [] }
    return (0..<CFArrayGetCount(printers)).map { index in
        let printer = PMPrinter(CFArrayGetValueAtIndex(printers, index))!
        let name = PMPrinterGetName(printer) as String? ?? ""
        var model: Unmanaged<CFString>?
        _ = PMPrinterGetMakeAndModelName(printer, &model)
        return (name, model?.takeUnretainedValue() as String? ?? "")
    }
}

private final class PrinterState {
    var name = ""
    var type = ""
    var descriptionRead = false
    var description: PrinterDescription?
}

@objc @implementation
extension NSPrinter {
    @nonobjc private var state = PrinterState()

    /// The names of the system's printers.
    @objc class var printerNames: [String] { systemPrinters().map(\.name) }

    /// The make and model of each of the system's printers.
    @objc class var printerTypes: [NSPrinter.TypeName] { systemPrinters().map { NSPrinter.TypeName(rawValue: $0.type) } }

    @nonobjc fileprivate static func make(_ entry: (name: String, type: String)) -> NSPrinter {
        let printer = NSPrinter()
        printer.state.name = entry.name
        printer.state.type = entry.type
        return printer
    }

    /// The printer's name.
    @objc var name: String { state.name }

    /// The printer's PostScript description, read when first needed.
    @nonobjc final var printerDescription: PrinterDescription? {
        if !state.descriptionRead {
            state.descriptionRead = true
            state.description = systemPrinterDescriptionText(named: state.name).map(PrinterDescription.init(text:))
        }
        return state.description
    }

    /// The printer's make and model.
    @objc var type: NSPrinter.TypeName { NSPrinter.TypeName(rawValue: state.type) }

    /// No PostScript level is known.
    @objc var languageLevel: Int { 0 }

    /// The size of a standard paper, upright; zero for one not known.
    @objc(pageSizeForPaper:) func pageSize(forPaper paperName: NSPrinter.PaperName) -> NSSize {
        PaperSizes.paper(named: paperName.rawValue).map { NSSize(width: $0.width, height: $0.height) } ?? .zero
    }

    /// The printer as a device: a printer.
    @objc var deviceDescription: [NSDeviceDescriptionKey: Any] { [NSDeviceDescriptionKey(rawValue: "NSDeviceIsPrinter"): "YES"] }

    /// A printer stands for itself.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }

    /// Writes the name and kind.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(state.name as NSString, forKey: "NSPrinterName")
        coder.encode(state.type as NSString, forKey: "NSPrinterType")
    }

    /// A printer with no name or kind.
    override init() {
        super.init()
    }

    /// Reads the name and kind.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        state.name = coder.decodeObject(of: NSString.self, forKey: "NSPrinterName") as String? ?? ""
        state.type = coder.decodeObject(of: NSString.self, forKey: "NSPrinterType") as String? ?? ""
    }
}
#endif

#if os(macOS)
/// The entries the Objective-C factories use to find a printer.
extension NSPrinter {
    @objc(_appKitPrinterWithName:) class func _appKitPrinter(name: String) -> NSPrinter? {
        systemPrinters().first { $0.name == name }.map(make)
    }

    @objc(_appKitPrinterWithType:) class func _appKitPrinter(type: String) -> NSPrinter? {
        systemPrinters().first { $0.type == type }.map(make)
    }
}
#endif
