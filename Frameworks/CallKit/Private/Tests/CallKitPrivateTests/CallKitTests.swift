import CallKitPrivate
import Foundation
import Testing

private let one = UUID(), two = UUID(), three = UUID()

@Test func aCall() {
    var book = CallBook()
    #expect(book.begin([], maximumGroups: 2) == .empty && book.begin([(one, .end)], maximumGroups: 2) == .unknownCall)
    #expect(book.begin([(one, .start)], maximumGroups: 2) == nil && book.begin([(one, .start)], maximumGroups: 2) == .callExists)
    #expect(book.calls.map(\.isOutgoing) == [true] && book.finish(one, .start, isFulfilled: true) == nil)
    #expect(book.connect(one)?.hasConnected == true && book.connect(one) == nil)
    #expect(book.finish(one, .hold(true), isFulfilled: true)?.isOnHold == true && book.finish(one, .hold(false), isFulfilled: false) == nil)
    #expect(book.calls[0].isOnHold && book.finish(one, .other, isFulfilled: true) == nil)
    let ended = book.finish(one, .end, isFulfilled: true)
    #expect(ended?.hasEnded == true && ended?.hasConnected == true && book.calls.isEmpty && book.end(one) == nil)
}

@Test func failedStarts() {
    var book = CallBook()
    #expect(book.begin([(one, .start), (two, .end)], maximumGroups: 2) == .unknownCall && book.calls.isEmpty)
    #expect(book.begin([(one, .start)], maximumGroups: 1) == nil)
    #expect(book.finish(one, .start, isFulfilled: false)?.hasEnded == true && book.calls.isEmpty)
}

@Test func groups() {
    var book = CallBook()
    #expect(book.begin([(one, .start)], maximumGroups: 1) == nil && book.begin([(two, .start)], maximumGroups: 1) == .tooManyGroups)
    #expect(book.begin([(two, .start), (one, .end)], maximumGroups: 1) == nil)
    #expect(book.begin([(three, .start)], maximumGroups: 2) == .tooManyGroups)
    #expect(book.begin([(two, .group(one))], maximumGroups: 2) == nil && book.finish(two, .group(one), isFulfilled: true) == nil)
    #expect(book.begin([(three, .start)], maximumGroups: 2) == nil)
    #expect(book.begin([(one, .group(one))], maximumGroups: 2) == .invalidAction && book.begin([(one, .group(UUID()))], maximumGroups: 2) == .unknownCall)
    // The group outlasts the call that it began with.
    _ = book.finish(three, .group(two), isFulfilled: true)
    _ = book.end(one)
    #expect(book.begin([(one, .start)], maximumGroups: 2) == nil)
    _ = book.finish(two, .group(nil), isFulfilled: true)
    #expect(book.begin([(UUID(), .start)], maximumGroups: 3) == .tooManyGroups)
}

@Test func directory() {
    var entries = DirectoryEntries()
    #expect(entries.add(5) == nil && entries.add(5) == .duplicate && entries.add(4) == .outOfOrder && entries.add(6) == nil)
}
