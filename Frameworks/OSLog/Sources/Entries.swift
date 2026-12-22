import Foundation
import OSLogPrivate
import os

/// What an entry holds, apart from it: a class laid out for its interface can't hold another module's values.
final class EntryContents {
    var record: LogRecord
    var process = ProcessInfo.processInfo.processName
    var processIdentifier = getpid()
    /// The library that logged the message. It isn't recorded, so it is the process.
    var sender = ProcessInfo.processInfo.processName
    var storeCategory = 0
    var activity: UInt64 = 0
    var parentActivity: UInt64 = 0
    var signpost: UInt64 = 0
    var signpostName = ""
    var signpostType = 0
    lazy var components = record.components.map(OSLogMessageComponent.make)

    init(_ record: LogRecord = LogRecord()) { self.record = record }

    /// What a store's predicate reads, by the names in `LogRecord.predicateKeys`.
    var predicateValues: NSDictionary {
        let values: [String: Any?] = [
            "category": record.category, "composedMessage": record.text, "date": Date(timeIntervalSince1970: record.time),
            "eventMessage": record.text, "formatString": record.format, "logType": record.level.predicateName,
            "messageType": record.level.predicateName, "process": process, "processIdentifier": processIdentifier,
            "sender": sender, "subsystem": record.subsystem, "threadIdentifier": record.thread,
        ]
        return values.compactMapValues { $0 } as NSDictionary
    }
}

extension NSCoder {
    func string(_ key: String) -> String? { decodeObject(of: NSString.self, forKey: key) as String? }
    func number(_ key: String) -> UInt64 { decodeObject(of: NSNumber.self, forKey: key)?.uint64Value ?? 0 }
}

@objc @implementation
extension OSLogEntry {
    @nonobjc final var contents = EntryContents()

    public override init() { super.init() }

    /// The message as it was logged, with its arguments in place.
    var composedMessage: String { contents.record.text }
    var date: Date { Date(timeIntervalSince1970: contents.record.time) }
    var storeCategory: OSLogEntry.StoreCategory { OSLogEntry.StoreCategory(rawValue: contents.storeCategory) ?? .undefined }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(composedMessage, forKey: "composedMessage")
        coder.encode(date as NSDate, forKey: "date")
        coder.encode(contents.storeCategory, forKey: "storeCategory")
        if self is any OSLogEntryFromProcess {
            coder.encode(NSNumber(value: contents.activity), forKey: "activityIdentifier")
            coder.encode(contents.process, forKey: "process")
            coder.encode(contents.processIdentifier, forKey: "processIdentifier")
            coder.encode(contents.sender, forKey: "sender")
            coder.encode(NSNumber(value: contents.record.thread), forKey: "threadIdentifier")
        }
        if self is any OSLogEntryWithPayload {
            coder.encode(contents.record.subsystem, forKey: "subsystem")
            coder.encode(contents.record.category, forKey: "category")
            coder.encode(contents.record.format, forKey: "formatString")
            coder.encode(contents.components as NSArray, forKey: "components")
        }
        switch self {
        case let entry as OSLogEntryLog: coder.encode(entry.level.rawValue, forKey: "level")
        case is OSLogEntryActivity: coder.encode(NSNumber(value: contents.parentActivity), forKey: "parentActivityIdentifier")
        case is OSLogEntrySignpost:
            coder.encode(NSNumber(value: contents.signpost), forKey: "signpostIdentifier")
            coder.encode(contents.signpostName, forKey: "signpostName")
            coder.encode(contents.signpostType, forKey: "signpostType")
        default: break
        }
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        let date = coder.decodeObject(of: NSDate.self, forKey: "date")
        let contents = EntryContents(LogRecord(
            time: date?.timeIntervalSince1970 ?? 0, level: LogLevel(rawValue: coder.decodeInteger(forKey: "level")) ?? .undefined,
            subsystem: coder.string("subsystem"), category: coder.string("category"), format: coder.string("formatString") ?? "",
            text: coder.string("composedMessage") ?? "", thread: coder.number("threadIdentifier")))
        contents.process = coder.string("process") ?? ""
        contents.processIdentifier = coder.decodeInt32(forKey: "processIdentifier")
        contents.sender = coder.string("sender") ?? ""
        contents.storeCategory = coder.decodeInteger(forKey: "storeCategory")
        contents.activity = coder.number("activityIdentifier")
        contents.parentActivity = coder.number("parentActivityIdentifier")
        contents.signpost = coder.number("signpostIdentifier")
        contents.signpostName = coder.string("signpostName") ?? ""
        contents.signpostType = coder.decodeInteger(forKey: "signpostType")
        let components = coder.decodeObject(of: [NSArray.self, OSLogMessageComponent.self], forKey: "components") as? NSArray
        contents.components = components?.compactMap { $0 as? OSLogMessageComponent } ?? []
        self.contents = contents
    }
}

@objc @implementation
extension OSLogEntryLog {
    /// Swift gives each subclass its own `initWithCoder:`, which archiving takes only from a class that says this.
    open class override var supportsSecureCoding: Bool { true }

    var level: OSLogEntryLog.Level { OSLogEntryLog.Level(rawValue: contents.record.level.rawValue) ?? .undefined }

    var activityIdentifier: os_activity_id_t { contents.activity }
    var process: String { contents.process }
    var processIdentifier: pid_t { contents.processIdentifier }
    var sender: String { contents.sender }
    var threadIdentifier: UInt64 { contents.record.thread }

    var category: String { contents.record.category ?? "" }
    var subsystem: String { contents.record.subsystem ?? "" }
    var formatString: String { contents.record.format }
    var components: [OSLogMessageComponent] { contents.components }
}

@objc @implementation
extension OSLogEntryActivity {
    open class override var supportsSecureCoding: Bool { true }

    var parentActivityIdentifier: os_activity_id_t { contents.parentActivity }

    var activityIdentifier: os_activity_id_t { contents.activity }
    var process: String { contents.process }
    var processIdentifier: pid_t { contents.processIdentifier }
    var sender: String { contents.sender }
    var threadIdentifier: UInt64 { contents.record.thread }
}

@objc @implementation
extension OSLogEntrySignpost {
    open class override var supportsSecureCoding: Bool { true }

    var signpostIdentifier: os_signpost_id_t { contents.signpost }
    var signpostName: String { contents.signpostName }
    var signpostType: OSLogEntrySignpost.SignpostType { OSLogEntrySignpost.SignpostType(rawValue: contents.signpostType) ?? .undefined }

    var activityIdentifier: os_activity_id_t { contents.activity }
    var process: String { contents.process }
    var processIdentifier: pid_t { contents.processIdentifier }
    var sender: String { contents.sender }
    var threadIdentifier: UInt64 { contents.record.thread }

    var category: String { contents.record.category ?? "" }
    var subsystem: String { contents.record.subsystem ?? "" }
    var formatString: String { contents.record.format }
    var components: [OSLogMessageComponent] { contents.components }
}

@objc @implementation
extension OSLogEntryBoundary {
    open class override var supportsSecureCoding: Bool { true }
}
