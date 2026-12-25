import CoreGraphics
import Foundation
import PrintCorePrivate

// What the opaque references of PMDefinitions.h point to. Each is an Objective-C object, so that PMRetain,
// PMRelease and arrays of them count references the usual way.

extension TicketValue {
    /// A property list value, or nothing for an object of another kind.
    init?(_ object: Any) {
        switch object {
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                self = .flag(number.boolValue)
            } else if CFNumberIsFloatType(number) {
                self = .real(number.doubleValue)
            } else {
                self = .integer(number.int64Value)
            }
        case let text as String: self = .text(text)
        case let data as Data: self = .data(Array(data))
        case let date as Date: self = .date(date.timeIntervalSinceReferenceDate)
        case let list as [Any]:
            let values = list.compactMap { TicketValue($0) }
            guard values.count == list.count else { return nil }
            self = .list(values)
        case let record as [String: Any]:
            let values = record.compactMapValues { TicketValue($0) }
            guard values.count == record.count else { return nil }
            self = .record(values)
        default: return nil
        }
    }

    /// The value as an object of Foundation's.
    var object: NSObject {
        switch self {
        case .integer(let value): NSNumber(value: value)
        case .real(let value): NSNumber(value: value)
        case .flag(let value): NSNumber(value: value)
        case .text(let value): value as NSString
        case .data(let value): Data(value) as NSData
        case .date(let value): Date(timeIntervalSinceReferenceDate: value) as NSDate
        case .list(let values): values.map(\.object) as NSArray
        case .record(let values): values.mapValues(\.object) as NSDictionary
        }
    }
}

/// An object that hands out others it owns, which live until it gives another in their place or goes away.
class Holder: NSObject {
    private var held: [String: NSObject] = [:]

    /// Keeps an object, and gives it as one the caller doesn't own. An equal object kept before is given again.
    func hold(_ object: NSObject?, _ name: String) -> Unmanaged<AnyObject>? {
        if held[name] != object { held[name] = object }
        return held[name].map { Unmanaged.passUnretained($0) }
    }
}

final class PrintSettings: Holder {
    var model: SettingsModel
    init(_ model: SettingsModel = SettingsModel()) { self.model = model }
}

final class PageFormat: Holder {
    var model: PageFormatModel
    private var paper: Paper?
    init(_ model: PageFormatModel = PageFormatModel()) { self.model = model }

    /// The format's paper, the same object as long as the paper is the same.
    func currentPaper() -> Paper {
        let current = model.paper ?? .unknown
        if let paper, paper.model == current { return paper }
        let made = Paper(current)
        paper = made
        return made
    }
}

final class Paper: Holder {
    let model: PaperModel
    init(_ model: PaperModel) { self.model = model }
}

/// The generic printer, the only one there is.
final class Printer: Holder {
    let papers = PaperModel.generic.map(Paper.init) as NSArray
}

final class PrintSession: Holder {
    var state = SessionState()
    var printer: Printer?
    var data: [String: NSObject] = [:]
    /// The PDF document being made, the file it goes to, and its page format.
    var context: CGContext?
    var file: URL?
    var format: PageFormatModel?
}

// MARK: Saved data

/// A ticket as the bytes of a property list, compressed or not.
func savedData(_ ticket: Ticket, _ format: Int32) throws(PrintStatus) -> NSData {
    guard (0...2).contains(format) else { throw .invalidParameter }
    let record = TicketValue.record(ticket.saved(as: format == 0 ? .full : .minimal)).object
    guard let plain = try? PropertyListSerialization.data(fromPropertyList: record, format: .xml, options: 0) else {
        throw .generalError
    }
    guard format == 2 else { return plain as NSData }
    guard let deflated = try? (plain as NSData).compressed(using: .zlib) else { throw .generalError }
    return Data(ZlibFraming.wrap(deflated: Array(deflated as Data), plain: Array(plain))) as NSData
}

/// The record that saved bytes hold.
func savedRecord(_ data: Data) throws(PrintStatus) -> [String: TicketValue] {
    var plain = data
    if let stream = ZlibFraming.unwrap(Array(data)) {
        guard let inflated = try? (Data(stream.deflated) as NSData).decompressed(using: .zlib) as Data,
            ZlibFraming.checksum(Array(inflated)) == stream.checksum
        else { throw .generalError }
        plain = inflated
    }
    guard let list = try? PropertyListSerialization.propertyList(from: plain, options: [], format: nil),
        case .record(let record)? = TicketValue(list)
    else { throw .generalError }
    return record
}

// MARK: Calling conventions

/// Where a caller wants a result, which it may leave out.
public typealias Out<Value> = UnsafeMutablePointer<Value>?
/// Where a caller wants an object.
public typealias ObjectOut = UnsafeMutablePointer<Unmanaged<AnyObject>?>?

/// Runs a call's body and gives the number of how it ended.
func status(_ body: () throws(PrintStatus) -> Void) -> Int32 {
    do throws(PrintStatus) {
        try body()
        return PrintStatus.success.code
    } catch {
        return error.code
    }
}

/// The place for a result, which a caller may not leave out.
func place<Value>(_ out: Out<Value>) throws(PrintStatus) -> UnsafeMutablePointer<Value> {
    guard let out else { throw .invalidParameter }
    return out
}

/// Stores a result. When there is none, stores what stands for that and gives the reason.
func store<Value>(_ out: Out<Value>, otherwise missing: Value, _ body: () throws(PrintStatus) -> Value) throws(PrintStatus) {
    let out = try place(out)
    out.pointee = missing
    out.pointee = try body()
}

func settings(_ object: AnyObject?) throws(PrintStatus) -> PrintSettings {
    guard let settings = object as? PrintSettings else { throw .invalidSettings }
    return settings
}

func pageFormat(_ object: AnyObject?) throws(PrintStatus) -> PageFormat {
    guard let format = object as? PageFormat else { throw .invalidPageFormat }
    return format
}

func session(_ object: AnyObject?) throws(PrintStatus) -> PrintSession {
    guard let session = object as? PrintSession else { throw .invalidSession }
    return session
}

func printer(_ object: AnyObject?) throws(PrintStatus) -> Printer {
    guard let printer = object as? Printer else { throw .invalidPrinter }
    return printer
}

func paper(_ object: AnyObject?) throws(PrintStatus) -> Paper {
    guard let paper = object as? Paper else { throw .invalidParameter }
    return paper
}

/// A new reference that the caller owns.
func owned(_ object: AnyObject) -> Unmanaged<AnyObject> { Unmanaged.passRetained(object) }
