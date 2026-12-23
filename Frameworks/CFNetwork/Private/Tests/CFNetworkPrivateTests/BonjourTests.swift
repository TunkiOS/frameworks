import CFNetworkPrivate
import Foundation
import Testing

/// The expectations were recorded with the system's NSNetService on macOS 27.0.
@Suite struct ServiceTextTests {
    @Test func writesEntries() {
        #expect(ServiceText.record(["a": Data("1".utf8), "b": Data()]) == Data("\u{3}a=1\u{1}b".utf8))
        #expect(ServiceText.record(["a": nil]) == Data("\u{1}a".utf8))
        #expect(ServiceText.record([:]) == nil)
        #expect(ServiceText.record(["a": Data(count: 252)])?.count == 255)
        #expect(ServiceText.record(["a": Data(count: 253)]) == nil)
        for key in ["", "x=y", "é", "a\n"] { #expect(ServiceText.record(["a": Data(), key: Data("1".utf8)]) == nil) }
    }
    @Test func readsEntries() {
        #expect(ServiceText.entries(Data("\u{3}a=1\u{1}b\u{2}c=".utf8)) == ["a": Data("1".utf8), "b": nil, "c": Data()])
        #expect(ServiceText.entries(Data("\u{3}A=1\u{3}a=2".utf8)) == ["A": Data("1".utf8)])
        #expect(ServiceText.entries(Data("\u{2}=1\u{3}x=y".utf8)) == ["x": Data("y".utf8)])
        #expect(ServiceText.entries(Data()) == nil)
        #expect(ServiceText.entries(Data([0])) == [:])
        #expect(ServiceText.entries(Data("\u{3}a=1\u{7}b=".utf8)) == [:])
    }
}

@Suite struct ServiceErrorTests {
    @Test func namesTheDaemonsErrors() {
        #expect(ServiceError.code(daemon: -65540) == -72004)
        #expect(ServiceError.code(daemon: -65548) == -72001)
        #expect(ServiceError.code(daemon: -65554) == -72002)
        #expect(ServiceError.code(daemon: -65555) == -72008)
        #expect(ServiceError.code(daemon: -65537) == -72000)
    }
}

@Suite struct ServiceTallyTests {
    let one = ServiceTally.Item(name: "one", type: "_x._tcp", domain: "local."), two = ServiceTally.Item(name: "two", type: "_x._tcp", domain: "local.")

    @Test func tellsWhenTheBatchEnds() {
        var tally = ServiceTally()
        #expect(tally.note(one, isFound: true, interface: 4, hasMore: true) == [])
        #expect(tally.note(one, isFound: true, interface: 5, hasMore: true) == [])
        #expect(tally.note(two, isFound: true, interface: 4, hasMore: false)
            == [.init(item: one, isFound: true, hasMore: true), .init(item: two, isFound: true, hasMore: false)])
    }
    @Test func countsInterfaces() {
        var tally = ServiceTally()
        _ = tally.note(one, isFound: true, interface: 4, hasMore: false)
        #expect(tally.note(one, isFound: true, interface: 5, hasMore: false) == [])
        #expect(tally.note(one, isFound: false, interface: 4, hasMore: false) == [])
        #expect(tally.note(one, isFound: false, interface: 5, hasMore: false) == [.init(item: one, isFound: false, hasMore: false)])
        #expect(tally.note(two, isFound: false, interface: 4, hasMore: false) == [])
    }
    @Test func forgetsWhatComesAndGoesInABatch() {
        var tally = ServiceTally()
        _ = tally.note(one, isFound: true, interface: 4, hasMore: true)
        #expect(tally.note(one, isFound: false, interface: 4, hasMore: false) == [])
    }
}
