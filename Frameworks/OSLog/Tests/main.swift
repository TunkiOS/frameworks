import Foundation
import OSLog

// The library that logs messages keeps them; here the test does (see Sources/Recorder.swift).

struct Logged {
    var time: Double, type: UInt8, subsystem: String?, category: String?, format: String, text: String
    var arguments: [(category: Int, integer: Int64, double: Double, bytes: [UInt8]?)] = []
}

nonisolated(unsafe) var logged = [
    Logged(time: 100, type: 0, subsystem: "com.example.test", category: "cat", format: "plain", text: "plain"),
    Logged(time: 200, type: 16, subsystem: "com.example.test", category: "cat", format: "%{public}s is %d of %llu, %.1f, %{public}.*P, %{private}d",
           text: "it is -1 of 18446744073709551615, 2.5, '01 02', <private>",
           arguments: [(4, 0, 0, Array("it".utf8)), (3, -1, 0, nil), (5, -1, 0, nil), (2, 0, 2.5, nil), (1, 0, 0, [1, 2]), (0, 0, 0, nil)]),
    Logged(time: 300, type: 17, subsystem: nil, category: nil, format: "last", text: "last"),
]

@_cdecl("os_log_recorded_range")
public func range(_ first: UnsafeMutablePointer<Int>, _ end: UnsafeMutablePointer<Int>) {
    first.pointee = 0
    end.pointee = logged.count + 1 // The last one is reported and then found dropped.
}

@_cdecl("os_log_recorded_message")
public func message(_ number: Int, _ context: UnsafeMutableRawPointer?,
                    _ visit: @convention(c) (UnsafeMutableRawPointer?, Double, UInt8, UnsafePointer<CChar>?, UnsafePointer<CChar>?,
                                             UnsafePointer<CChar>, UnsafePointer<CChar>, UInt64) -> Void,
                    _ visitArgument: @convention(c) (UnsafeMutableRawPointer?, Int, Int64, Double, UnsafeRawPointer?, Int) -> Void) -> Bool {
    guard number < logged.count else { return false }
    let message = logged[number]
    func optional(_ string: String?, _ body: (UnsafePointer<CChar>?) -> Void) { if let string { string.withCString(body) } else { body(nil) } }
    optional(message.subsystem) { subsystem in
        optional(message.category) { category in
            visit(context, message.time, message.type, subsystem, category, message.format, message.text, 7)
        }
    }
    for argument in message.arguments {
        if let bytes = argument.bytes {
            bytes.withUnsafeBytes { visitArgument(context, argument.category, 0, 0, $0.baseAddress, $0.count) }
        } else {
            visitArgument(context, argument.category, argument.integer, argument.double, nil, 0)
        }
    }
    return true
}

func messages(_ options: OSLogEnumerator.Options = [], at position: OSLogPosition? = nil, matching format: String? = nil) throws -> [String] {
    let predicate = format.map { NSPredicate(format: $0) }
    return try store.__entriesEnumerator(options: options, position: position, predicate: predicate).map { ($0 as! OSLogEntry).composedMessage }
}

func expect(_ condition: Bool, line: Int = #line) { precondition(condition, "line \(line)") }

let store = try OSLogStore(scope: .currentProcessIdentifier)
let all = ["plain", logged[1].text, "last"]

// Order and positions.
try expect(messages() == all)
try expect(messages(.reverse) == all.reversed())
let middle = store.position(date: Date(timeIntervalSince1970: 200))
try expect(messages(at: middle) == Array(all[1...]))
try expect(messages(.reverse, at: middle) == [all[1], all[0]])
try expect(messages(at: store.position(timeIntervalSinceEnd: -100)) == Array(all[1...]))
try expect(messages(at: store.position(timeIntervalSinceLatestBoot: 0)).isEmpty)

// Predicates, with the names the system's store takes.
try expect(messages(matching: "subsystem == 'com.example.test' AND category == 'cat'") == Array(all[..<2]))
try expect(messages(matching: "messageType == 'error'") == [all[1]] && messages(matching: "logType == 'fault'") == ["last"])
try expect(messages(matching: "eventMessage BEGINSWITH 'pl' OR composedMessage == 'last'") == ["plain", "last"])
try expect(messages(matching: "process == 'nope'").isEmpty && messages(matching: "processIdentifier > 0") == all)
do { _ = try messages(matching: "level == 4"); preconditionFailure() } catch {}

// Entries.
let entry = try store.__entriesEnumerator(options: [], position: middle, predicate: nil).nextObject() as! OSLogEntryLog
precondition(entry.level == .error && entry.date == Date(timeIntervalSince1970: 200) && entry.storeCategory == .undefined)
precondition(entry.subsystem == "com.example.test" && entry.category == "cat" && entry.formatString == logged[1].format)
precondition(entry.process == ProcessInfo.processInfo.processName && entry.processIdentifier == getpid() && entry.threadIdentifier == 7)

func check(_ components: [OSLogMessageComponent]) {
    precondition(components.map(\.formatSubstring) == ["", " is ", " of ", ", ", ", ", ", ", ""])
    precondition(components.map(\.placeholder) == ["%{public}s", "%d", "%llu", "%.1f", "%{public}.*P", "%{private}d", ""])
    precondition(components.map(\.argumentCategory) == [.string, .int64, .uInt64, .double, .data, .undefined, .undefined])
    precondition(components[0].argumentStringValue == "it" && components[0].argumentNumberValue == nil)
    precondition(components[1].argumentInt64Value == -1 && components[1].argumentNumberValue == -1 && components[1].argumentUInt64Value == 0)
    precondition(components[2].argumentUInt64Value == .max && components[2].argumentNumberValue == NSNumber(value: UInt64.max))
    precondition(components[3].argumentDoubleValue == 2.5 && components[4].argumentDataValue == Data([1, 2]))
}
check(entry.components)

// Archives. The system's classes of the same names can be in this process too, so the classes are named.
let archive = try NSKeyedArchiver.archivedData(withRootObject: entry, requiringSecureCoding: true)
let reader = try NSKeyedUnarchiver(forReadingFrom: archive)
reader.setClass(OSLogEntryLog.self, forClassName: "OSLogEntryLog")
reader.setClass(OSLogMessageComponent.self, forClassName: "OSLogMessageComponent")
let copy = reader.decodeObject(of: OSLogEntryLog.self, forKey: NSKeyedArchiveRootObjectKey)!
precondition(copy.composedMessage == entry.composedMessage && copy.date == entry.date && copy.level == .error)
precondition(copy.process == entry.process && copy.processIdentifier == getpid() && copy.threadIdentifier == 7 && copy.subsystem == entry.subsystem)
check(copy.components)

// Stores there are not.
func code(_ make: () throws -> OSLogStore) -> Int { do { _ = try make(); return 0 } catch { return (error as NSError).code } }
precondition(code { try OSLogStore.local() } == CocoaError.featureUnsupported.rawValue)
precondition(code { try OSLogStore(scope: .system) } == CocoaError.featureUnsupported.rawValue)
precondition(code { try OSLogStore(url: URL(fileURLWithPath: "/nope.logarchive")) } == 1)
print("OSLog: passed")
