#if os(macOS)
import AppKitPrivate
import ApplicationServices
import Foundation
import ObjectiveC

@objc(NSDeprecated) @implementation
extension NSPrinter {
    /// The printer's description when the table is the PPD one.
    @nonobjc private final func table(_ name: String) -> PrinterDescription? {
        name == "PPD" ? printerDescription : nil
    }

    /// OK for the PPD table of a printer that has a description.
    @objc(statusForTable:) func status(forTable tableName: String) -> NSPrinter.TableStatus {
        table(tableName) != nil ? .OK : .notFound
    }

    /// Whether the description has the key.
    @objc(isKey:inTable:) func isKey(_ key: String?, inTable table: String) -> Bool {
        guard let key else { return false }
        return self.table(table)?.contains(key) ?? false
    }

    /// Whether the value is True or a number other than zero.
    @objc(booleanForKey:inTable:) func boolean(forKey key: String?, inTable table: String) -> Bool {
        guard let key else { return false }
        return self.table(table)?.flag(for: key) ?? false
    }

    /// The value's leading number.
    @objc(floatForKey:inTable:) func float(forKey key: String?, inTable table: String) -> Float {
        guard let key else { return 0 }
        return Float(self.table(table)?.number(for: key) ?? 0)
    }

    /// The value's leading whole number.
    @objc(intForKey:inTable:) func int(forKey key: String?, inTable table: String) -> Int32 {
        guard let key else { return 0 }
        return Int32(clamping: Int(self.table(table)?.number(for: key) ?? 0))
    }

    /// The value's four numbers as a rectangle.
    @objc(rectForKey:inTable:) func rect(forKey key: String?, inTable table: String) -> NSRect {
        guard let key, let numbers = self.table(table)?.numbers(for: key), numbers.count == 4 else { return .zero }
        return NSRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3])
    }

    /// The value's two numbers as a size.
    @objc(sizeForKey:inTable:) func size(forKey key: String?, inTable table: String) -> NSSize {
        guard let key, let numbers = self.table(table)?.numbers(for: key), numbers.count == 2 else { return .zero }
        return NSSize(width: numbers[0], height: numbers[1])
    }

    /// The value of the plain entry.
    @objc(stringForKey:inTable:) func string(forKey key: String?, inTable table: String) -> String? {
        guard let key else { return nil }
        return self.table(table)?.string(for: key)
    }

    /// The options of the key, or its value.
    @objc(stringListForKey:inTable:) func stringList(forKey key: String?, inTable table: String) -> [Any]? {
        guard let key else { return nil }
        return self.table(table)?.strings(for: key)
    }

    /// The whole of the paper.
    @objc(imageRectForPaper:) func imageRect(forPaper paperName: String?) -> NSRect {
        guard let paperName else { return .zero }
        return NSRect(origin: .zero, size: pageSize(forPaper: NSPrinter.PaperName(rawValue: paperName)))
    }
    /// Not known.
    @objc func acceptsBinary() -> Bool { false }
    /// The description's ColorDevice entry.
    @objc func isColor() -> Bool { printerDescription?.flag(for: "ColorDevice") ?? false }
    /// Not known.
    @objc(isFontAvailable:) func isFontAvailable(_ faceName: String?) -> Bool { false }
    /// Not known.
    @objc func isOutputStackInReverseOrder() -> Bool { false }
    /// No domain.
    @objc func domain() -> String { "" }
    /// No host.
    @objc func host() -> String { "" }
    /// No note.
    @objc func note() -> String { "" }
}

/// The Printing Manager's objects of a print info, released with it.
private final class PrintingManagerObjects {
    var session: PMPrintSession?
    var format: PMPageFormat?
    var settings: PMPrintSettings?

    deinit {
        if let session { PMRelease(PMObject(session)) }
        if let format { PMRelease(PMObject(format)) }
        if let settings { PMRelease(PMObject(settings)) }
    }
}

nonisolated(unsafe) private var printingObjectsKey: UInt8 = 0
nonisolated(unsafe) private var accessoryViewKey: UInt8 = 0

@objc(NSPrintInfoPrintingManager) @implementation
extension NSPrintInfo {
    @nonobjc private final var printingObjects: PrintingManagerObjects {
        if let made = objc_getAssociatedObject(self, &printingObjectsKey) as? PrintingManagerObjects { return made }
        let made = PrintingManagerObjects()
        objc_setAssociatedObject(self, &printingObjectsKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// The session, made once.
    @objc(PMPrintSession) func pmPrintSession() -> UnsafeMutableRawPointer {
        let objects = printingObjects
        if objects.session == nil {
            var session: PMPrintSession?
            _ = PMCreateSession(&session)
            objects.session = session
        }
        return UnsafeMutableRawPointer(objects.session!)
    }

    /// The page format, made once with the session's defaults.
    @objc(PMPageFormat) func pmPageFormat() -> UnsafeMutableRawPointer {
        let objects = printingObjects
        if objects.format == nil {
            var format: PMPageFormat?
            _ = PMCreatePageFormat(&format)
            if let format { _ = PMSessionDefaultPageFormat(OpaquePointer(pmPrintSession()), format) }
            objects.format = format
        }
        return UnsafeMutableRawPointer(objects.format!)
    }

    /// The print settings, made once with the session's defaults.
    @objc(PMPrintSettings) func pmPrintSettings() -> UnsafeMutableRawPointer {
        let objects = printingObjects
        if objects.settings == nil {
            var settings: PMPrintSettings?
            _ = PMCreatePrintSettings(&settings)
            if let settings { _ = PMSessionDefaultPrintSettings(OpaquePointer(pmPrintSession()), settings) }
            objects.settings = settings
        }
        return UnsafeMutableRawPointer(objects.settings!)
    }

    /// Nothing is read back.
    @objc func updateFromPMPageFormat() {}

    /// Nothing is read back.
    @objc func updateFromPMPrintSettings() {}
}

@objc(NSDeprecated) @implementation
extension NSPrintPanel {
    /// Runs the panel, then sends the delegate the panel, the result and the
    /// context, as -printPanelDidEnd:returnCode:contextInfo: has them, on the main queue's next turn.
    @objc(beginSheetWithPrintInfo:modalForWindow:delegate:didEndSelector:contextInfo:)
    func beginSheet(with printInfo: NSPrintInfo, modalFor docWindow: NSWindow, delegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let code = runModal(with: printInfo)
        guard let target = delegate as AnyObject?, let selector = didEndSelector else { return }
        DispatchQueue.main.async { [self] in
            guard target.responds(to: selector) else { return }
            typealias DidEnd = @convention(c) (AnyObject, Selector, NSPrintPanel, Int, UnsafeMutableRawPointer?) -> Void
            unsafeBitCast(target.method(for: selector), to: DidEnd.self)(target, selector, self, code, contextInfo)
        }
    }

    /// Keeps the view.
    @objc(setAccessoryView:) func setAccessoryView(_ accessoryView: NSView?) {
        objc_setAssociatedObject(self, &accessoryViewKey, accessoryView, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    /// The view kept.
    @objc func accessoryView() -> NSView? { objc_getAssociatedObject(self, &accessoryViewKey) as? NSView }

    /// Nothing to read.
    @objc func updateFromPrintInfo() {}

    /// Nothing to write.
    @objc func finalWritePrintInfo() {}
}
#endif
