// The Swift API of Foundation's Objective-C classes: FileManager,
// NotificationCenter, ProcessInfo, Progress, NSData, NSItemProvider and
// URLSessionWebSocketTask.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

// The names are the Objective-C classes'.
let classes: [AnyClass] = [FileManager.self, NotificationCenter.self, ProcessInfo.self, Progress.self]
expect(classes.map { NSStringFromClass($0) }, ["NSFileManager", "NSNotificationCenter", "NSProcessInfo", "NSProgress"], "classes")
expect(ProcessInfo.processInfo.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: 10, minorVersion: 0, patchVersion: 0)), true, "version")

// MARK: Files

let manager = FileManager.default
let folder = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("ObjectiveCClasses-\(getpid())", isDirectory: true)
try manager.createDirectory(at: folder, withIntermediateDirectories: true)
func item(_ name: String, _ text: String) throws -> URL {
    let url = folder.appendingPathComponent(name)
    try Data(text.utf8).write(to: url)
    return url
}
func names() throws -> [String] { try manager.contentsOfDirectory(atPath: folder.path).sorted() }

let old = try item("old", "old")
expect(try manager.replaceItemAt(old, withItemAt: item("new", "new"))?.lastPathComponent, "old", "replaced item")
expect(try names(), ["old"], "after a replacement")
expect(try Data(contentsOf: old), Data("new".utf8), "contents after a replacement")
expect(try manager.replaceItemAt(old, withItemAt: item("new", "2"), backupItemName: "kept", options: .withoutDeletingBackupItem)?.lastPathComponent, "old", "with a backup")
expect(try names(), ["kept", "old"], "after one with a backup")
expect((try? manager.replaceItemAt(old, withItemAt: folder.appendingPathComponent("none"))) == nil, true, "with nothing")
try manager.createDirectory(at: folder.appendingPathComponent("sub"), withIntermediateDirectories: false)
_ = try item("sub/.hidden", "")
let all = manager.enumerator(at: folder, includingPropertiesForKeys: nil)!.compactMap { ($0 as? URL)?.lastPathComponent }
expect(all.sorted(), [".hidden", "kept", "old", "sub"], "enumerated")
let shown = manager.enumerator(at: folder, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles) { _, _ in true }!
expect(shown.compactMap { ($0 as? URL)?.lastPathComponent }.sorted(), ["kept", "old", "sub"], "enumerated without the hidden")
var refused: [String] = []
let missing = manager.enumerator(at: folder.appendingPathComponent("none"), includingPropertiesForKeys: nil) { url, error in
    refused.append("\(url.lastPathComponent) \((error as NSError).code)")
    return true
}
expect(missing?.allObjects.count, 0, "enumerated, not there")
expect(refused, ["none 260"], "errors while enumerating")
expect(try manager.attributesOfItem(atPath: old.path)[.type] as? FileAttributeType, .typeRegular, "an item's type")

// MARK: Progress

let work = Progress(totalUnitCount: 10)
expect(work.throughput, nil, "throughput")
work.fileTotalCount = 5
work.fileCompletedCount = 2
work.throughput = 9
work.estimatedTimeRemaining = 1.5
expect([work.fileTotalCount, work.fileCompletedCount, work.throughput], [5, 2, 9], "counts")
expect(work.estimatedTimeRemaining, 1.5, "time remaining")
work.throughput = nil
expect(work.throughput, nil, "throughput taken away")
expect(work.performAsCurrent(withPendingUnitCount: 4) { Progress.current() === work }, true, "current progress")
expect(work.completedUnitCount, 4, "completed")
struct Stop: Error {}
do { try work.performAsCurrent(withPendingUnitCount: 3) { throw Stop() } } catch { expect(error is Stop, true, "thrown error") }
expect(work.completedUnitCount, 7, "completed when it throws")
expect(Progress.current() == nil, true, "no current progress")

// Files are read and written under the current progress.
let transfer = Progress(totalUnitCount: 1)
transfer.becomeCurrent(withPendingUnitCount: 1)
try Data(count: 9).write(to: old, options: .atomic)
transfer.resignCurrent()
expect(transfer.fractionCompleted, 1, "progress of a write")
try manager.removeItem(at: folder)

// MARK: Data

let data = Data([1, 2, 3, 2, 3]) as NSData
expect([data[0], data[4]], [1, 3], "bytes")
expect([data.startIndex, data.endIndex, data.regions.count], [0, 5, 1], "indices")
expect(data.firstRange(of: [UInt8(2), 3], in: 0..<5), 1..<3, "first occurrence")
expect(data.lastRange(of: [UInt8(2), 3], in: 0..<5), 3..<5, "last occurrence")
expect(data.lastRange(of: [UInt8(2), 3], in: 0..<4), 1..<3, "last occurrence in a part")
expect(data.firstRange(of: [UInt8](), in: 0..<5), nil, "occurrence of nothing")
expect(data.reduce(0) { $0 + Int($1) }, 11, "sum of the bytes")

// MARK: Notifications

let center = NotificationCenter(), name = Notification.Name("name")
func post(_ numbers: Range<Int>) { for number in numbers { center.post(name: name, object: nil, userInfo: ["number": number]) } }
func number(_ notification: Notification?) -> Int? { notification?.userInfo?["number"] as? Int }
let sequence = center.notifications(named: name)
post(0..<9)
var iterator = sequence.makeAsyncIterator()
var numbers: [Int?] = []
for _ in 0..<3 { numbers.append(number(await iterator.next())) }
post(9..<12)
for _ in 0..<7 { numbers.append(number(await iterator.next())) }
expect(numbers, [2, 3, 4, 5, 6, 7, 8, 9, 10, 11], "the seven notifications posted last")
let waiting = Task { var iterator = sequence.makeAsyncIterator(); return number(await iterator.next()) }
try await Task.sleep(nanoseconds: 50_000_000)
waiting.cancel()
expect(await waiting.value, nil, "a cancelled task's notification")
post(0..<1)
expect(number(await iterator.next()), nil, "a notification after that")

final class Sender: Sendable {}
struct Changed: NotificationCenter.MainActorMessage {
    typealias Subject = Sender
    static var name: Notification.Name { Notification.Name("changed") }
    var value: Int
    static func makeMessage(_ notification: Notification) -> Changed? { (notification.userInfo?["value"] as? Int).map { Changed(value: $0) } }
    static func makeNotification(_ message: Changed) -> Notification { Notification(name: name, userInfo: ["value": message.value]) }
}
struct Done: NotificationCenter.AsyncMessage {
    typealias Subject = Sender
    var value: Int
}
let subject = Sender()
nonisolated(unsafe) var seen: [String] = []
let plain = center.addObserver(forName: Changed.name, object: nil, queue: nil) { seen.append("notification \($0.userInfo?["value"] ?? "none") \($0.object is Sender)") }
let token = center.addObserver(of: subject, for: Changed.self) { seen.append("message \($0.value)") }
center.post(Changed(value: 1), subject: subject)
center.post(Changed(value: 2))
center.post(name: Changed.name, object: subject, userInfo: ["value": 3])
center.removeObserver(token)
center.post(Changed(value: 4), subject: subject)
center.removeObserver(plain)
expect(seen, ["notification 1 true", "message 1", "notification 2 false", "notification 3 true", "message 3", "notification 4 true"], "messages")
let messages = center.messages(of: subject, for: Done.self)
var done = messages.makeAsyncIterator()
center.post(Done(value: 5), subject: subject)
expect(try await done.next()?.value, 5, "an asynchronous message")

// MARK: Item providers

let provider = NSItemProvider(object: "hello" as NSString)
expect([provider.canLoadObject(ofClass: String.self), provider.canLoadObject(ofClass: URL.self)], [true, false], "what can be loaded")
func load(_ provider: NSItemProvider) async -> String? {
    await withCheckedContinuation { loaded in _ = provider.loadObject(ofClass: String.self) { value, _ in loaded.resume(returning: value) } }
}
expect(await load(provider), "hello", "loaded string")
let failed: Int? = await withCheckedContinuation { loaded in
    _ = provider.loadObject(ofClass: URL.self) { _, error in loaded.resume(returning: (error as NSError?)?.code) }
}
expect(failed, -1200, "error of a value that can't be loaded")
let made = NSItemProvider()
made.registerObject(ofClass: String.self, visibility: .all) { completion in completion("made", nil); return nil }
expect(await load(made), "made", "loaded, made when asked for")

// MARK: Resource values

// Their keys are the Objective-C ones too.
let folderValues = try URL(fileURLWithPath: NSTemporaryDirectory()).resourceValues(forKeys: [URLResourceKey.isDirectoryKey])
expect(folderValues.isDirectory, true, "a folder")
expect(folderValues.allValues[.isDirectoryKey] as? Bool, true, "a folder, by key")

// MARK: Web sockets

// Nothing listens on the port, so both fail.
let socket = URLSession.shared.webSocketTask(with: URL(string: "ws://127.0.0.1:1/")!)
socket.resume()
do { try await socket.send(.string("a")); expect(true, false, "a message sent to no one") } catch { expect((error as NSError).domain, NSURLErrorDomain, "sending error") }
do { _ = try await socket.receive(); expect(true, false, "a message from no one") } catch { expect((error as NSError).domain, NSURLErrorDomain, "receiving error") }

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
