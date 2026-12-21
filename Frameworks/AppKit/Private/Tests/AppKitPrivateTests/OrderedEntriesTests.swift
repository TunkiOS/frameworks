import Testing
@testable import AppKitPrivate

@Test func entriesKeepTheirOrder() {
    var entries = OrderedEntries<Int>()
    entries.set(1, for: "red")
    entries.set(2, for: "green")
    entries.insert(3, for: "blue", at: 0)
    #expect(entries.keys == ["blue", "red", "green"])
    entries.set(4, for: "red")
    #expect(entries.keys == ["blue", "red", "green"] && entries["red"] == 4)
    entries.remove("blue")
    #expect(entries.keys == ["red", "green"] && entries["blue"] == nil)
}

@Test func insertingAKeyMovesIt() {
    var entries = OrderedEntries<Int>()
    for key in ["a", "b", "c", "d"] { entries.set(0, for: key) }
    entries.insert(1, for: "a", at: 2)
    #expect(entries.keys == ["b", "a", "c", "d"] && entries["a"] == 1)
    entries.insert(2, for: "d", at: 1)
    #expect(entries.keys == ["b", "d", "a", "c"])
    entries.insert(3, for: "e", at: 99)
    #expect(entries.keys.last == "e")
}
