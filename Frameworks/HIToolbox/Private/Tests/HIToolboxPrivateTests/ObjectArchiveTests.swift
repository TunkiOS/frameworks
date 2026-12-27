import HIToolboxPrivate
import Testing

@Suite struct ObjectArchiveTests {
    private typealias Archive = ObjectArchive<Int>

    private func status(_ work: () throws(ToolboxStatus) -> Void) -> Int32 {
        do throws(ToolboxStatus) { try work() } catch { return error.status }
        return 0
    }

    private func value(_ archive: Archive, _ key: String) -> Int? {
        guard case .value(let value)? = try? archive.entry(for: key) else { return nil }
        return value
    }

    private func index(_ archive: Archive, _ key: String) -> Int? {
        guard case .object(let index)? = try? archive.entry(for: key) else { return nil }
        return index
    }

    @Test func valuesComeBackByKey() throws {
        let archive = Archive()
        try archive.encode(1, for: "a")
        try archive.encode(2, for: "b")
        try archive.encode(3, for: "a")
        let read = try #require(Archive(reading: archive.finish()))
        #expect(value(read, "a") == 3)
        #expect(value(read, "b") == 2)
        #expect(status { () throws(ToolboxStatus) in _ = try read.entry(for: "c") } == -6781)
    }

    @Test func eachKindOfArchiveRefusesTheOther() throws {
        let archive = Archive()
        #expect(status { () throws(ToolboxStatus) in _ = try archive.entry(for: "a") } == -6780)
        let read = try #require(Archive(reading: archive.finish()))
        #expect(status { () throws(ToolboxStatus) in try archive.encode(1, for: "a") } == -6782)
        #expect(status { () throws(ToolboxStatus) in try read.encode(1, for: "a") } == -6780)
        #expect(status { () throws(ToolboxStatus) in _ = try read.finish() } == -6780)
        #expect(try archive.finish().count == 1)
    }

    @Test func anObjectIsStoredOnceWithItsOwnKeys() throws {
        let archive = Archive()
        try archive.encode(1, for: "name")
        var writes = 0
        for key in ["first", "again"] {
            try archive.encodeObject(77, as: .init(classIdentifier: "com.a"), for: key) {
                writes += 1
                return status { () throws(ToolboxStatus) in try archive.encode(2, for: "name") }
            }
        }
        #expect(writes == 1)
        let read = try #require(Archive(reading: archive.finish()))
        #expect(index(read, "first") == 1)
        #expect(index(read, "again") == 1)
        var name: Int?
        let object = try read.object(at: 1) { record in
            #expect(record.classIdentifier == "com.a")
            name = value(read, "name")
            return .success(500)
        }
        #expect(object == 500)
        #expect(name == 2)
        #expect(value(read, "name") == 1)
        #expect(try read.object(at: 1) { _ in .failure(ToolboxStatus(-1)) } == 500)
    }

    @Test func aFailedObjectLeavesNothing() throws {
        let archive = Archive()
        #expect(status { () throws(ToolboxStatus) in
            try archive.encodeObject(1, as: .init(classIdentifier: "outer"), for: "o") {
                _ = status { () throws(ToolboxStatus) in
                    try archive.encodeObject(2, as: .init(classIdentifier: "inner"), for: "i") { 0 }
                }
                return -5
            }
        } == -5)
        #expect(archive.records.count == 1)
        try archive.encodeObject(2, as: .init(classIdentifier: "inner"), for: "i") { 0 }
        #expect(archive.records.map(\.classIdentifier) == ["", "inner"])
    }

    @Test func anArchiveCannotEndInsideAnObject() throws {
        let archive = Archive()
        try archive.encodeObject(1, as: .init(classIdentifier: "a"), for: "o") {
            #expect(status { () throws(ToolboxStatus) in _ = try archive.finish() } == -50)
            return 0
        }
        #expect(try archive.finish().count == 2)
    }

    @Test func anObjectBeingMadeCannotBeAskedFor() throws {
        let read = try #require(Archive(reading: [.init(entries: ["o": .object(1)]), .init(classIdentifier: "a", entries: ["me": .object(1)])]))
        var inner: Int32 = 0
        _ = try read.object(at: 1) { _ in
            inner = status { () throws(ToolboxStatus) in _ = try read.object(at: 1) { _ in .success(3) } }
            return .success(2)
        }
        #expect(inner == -6781)
    }

    @Test func recordsThatDontHoldTogetherAreRefused() {
        #expect(Archive(reading: []) == nil)
        #expect(Archive(reading: [.init(entries: ["o": .object(1)])]) == nil)
        #expect(Archive(reading: [.init(entries: ["o": .object(0)])]) == nil)
    }
}
