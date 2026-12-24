import Testing
@testable import vmutilsPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

@Test func onlyTheOwnersProcessesInOrder() {
    let all = [
        ProcessEntry(pid: 40, owner: 501, name: "editor"), ProcessEntry(pid: 7, owner: 0, name: "init"),
        ProcessEntry(pid: 12, owner: 501, name: "shell"), ProcessEntry(pid: 300, owner: 502, name: "other"),
    ]
    #expect(ProcessTable.shown(all, owner: 501).map(\.pid) == [12, 40])
    #expect(ProcessTable.shown(all, owner: 0).map(\.name) == ["init"])
    #expect(ProcessTable.shown(all, owner: 9).isEmpty && ProcessTable.shown([], owner: 501).isEmpty)
}

@Test func namesEndAtALineBreak() {
    let all = [ProcessEntry(pid: 3, owner: 1, name: "tool\n"), ProcessEntry(pid: 4, owner: 1, name: "two\nlines"), ProcessEntry(pid: 5, owner: 1, name: "a b")]
    #expect(ProcessTable.shown(all, owner: 1).map(\.name) == ["tool", "two", "a b"])
}

@Test func withoutANameOrANumberItIsLeftOut() {
    let all = [
        ProcessEntry(pid: 3, owner: 1, name: ""), ProcessEntry(pid: 4, owner: 1, name: "\n"), ProcessEntry(pid: 0, owner: 1, name: "kernel"),
        ProcessEntry(pid: -2, owner: 1, name: "odd"), ProcessEntry(pid: 6, owner: 1, name: "kept"),
    ]
    #expect(ProcessTable.shown(all, owner: 1) == [ProcessEntry(pid: 6, owner: 1, name: "kept")])
}

@Test func aNumberComesOnce() {
    let all = [ProcessEntry(pid: 6, owner: 1, name: "first"), ProcessEntry(pid: 6, owner: 1, name: "again"), ProcessEntry(pid: 2, owner: 1, name: "low")]
    #expect(ProcessTable.shown(all, owner: 1).map(\.name) == ["low", "first"])
}

#if canImport(Darwin) || os(Linux)
@Test func thisProcessIsAmongItsOwn() {
    let own = ProcessTable.own(), me = own.first { $0.pid == getpid() }
    #expect(me != nil && me?.owner == getuid() && me?.name.isEmpty == false)
    #expect(own.map(\.pid) == own.map(\.pid).sorted() && Set(own.map(\.pid)).count == own.count)
    #expect(own.allSatisfy { $0.owner == getuid() })
}
#endif
