#if !os(macOS)
import CallKitPrivate
import Foundation

// The functions of Bridge.h, in Foundation's types. All of them are called on the service queue.

nonisolated(unsafe) private var book = CallBook()

private func request(_ value: Int, _ other: UUID?) -> CallRequest {
    switch value {
    case 1: .start
    case 2: .answer
    case 3: .end
    case 4: .hold(true)
    case 5: .hold(false)
    case 6: .group(other)
    default: .other
    }
}

@_silgen_name("CXCallChanged")
private func callChanged(_ call: NSUUID, _ state: Int)

private func bits(_ call: CallState) -> Int {
    (call.isOutgoing ? 1 : 0) | (call.isOnHold ? 2 : 0) | (call.hasConnected ? 4 : 0) | (call.hasEnded ? 8 : 0)
}
private func tell(_ call: CallState?) {
    if let call { callChanged(call.identifier as NSUUID, bits(call)) }
}

@_cdecl("CXBeginRequests")
func beginRequests(_ calls: NSArray, _ requests: NSArray, _ others: NSArray, _ maximumGroups: UInt) -> Int {
    let known = Set(book.calls.map(\.identifier))
    let all = calls.indices.map { (call: (calls[$0] as! NSUUID) as UUID, request: request((requests[$0] as! NSNumber).intValue, (others[$0] as? NSUUID) as UUID?)) }
    if let failure = book.begin(all, maximumGroups: Int(clamping: maximumGroups)) { return failure.rawValue }
    for call in book.calls where !known.contains(call.identifier) { tell(call) }
    return -1
}

extension NSArray {
    fileprivate var indices: Range<Int> { 0..<count }
}

@_cdecl("CXFinishRequest")
func finishRequest(_ call: NSUUID, _ value: Int, _ other: NSUUID?, _ isFulfilled: Bool) {
    tell(book.finish(call as UUID, request(value, other as UUID?), isFulfilled: isFulfilled))
}

@_cdecl("CXCallConnected")
func callConnected(_ call: NSUUID) { tell(book.connect(call as UUID)) }

@_cdecl("CXCallEnded")
func callEnded(_ call: NSUUID) { tell(book.end(call as UUID)) }

@_cdecl("CXEndCalls")
func endCalls() {
    for call in book.calls { tell(book.end(call.identifier)) }
}

@_cdecl("CXHasCalls")
func hasCalls() -> Bool { !book.calls.isEmpty }

@_cdecl("CXEachCall")
func eachCall(_ block: @convention(block) (NSUUID, Int) -> Void) {
    for call in book.calls { block(call.identifier as NSUUID, bits(call)) }
}

/// Holds the numbers of an extension.
private final class Entries: NSObject {
    var entries = DirectoryEntries()
}

@_cdecl("CXNewEntries")
func newEntries() -> Unmanaged<AnyObject> { .passRetained(Entries()) }

@_cdecl("CXAddEntry")
func addEntry(_ entries: AnyObject, _ number: Int64) -> Int { (entries as! Entries).entries.add(number)?.rawValue ?? 0 }
#endif
