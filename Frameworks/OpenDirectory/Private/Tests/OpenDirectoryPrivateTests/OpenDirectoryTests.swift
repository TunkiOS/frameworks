import Foundation
import OpenDirectoryPrivate
import Testing

struct SmallDirectory: Directory {
    func users() -> [Entry] {
        [Entry(name: "nobody", realName: "Unprivileged User", id: 4_294_967_294, kind: .user(primaryGroup: 4_294_967_294, home: "/var/empty", shell: "/usr/bin/false")),
         Entry(name: "root", realName: "System Administrator", id: 0, kind: .user(primaryGroup: 0, home: "/var/root", shell: "/bin/sh")),
         Entry(name: "daemon", id: 1, kind: .user(primaryGroup: 1, home: "/var/root", shell: "/usr/bin/false"))]
    }
    func groups() -> [Entry] {
        [Entry(name: "wheel", id: 0, kind: .group(members: ["root", "gone"])), Entry(name: "daemon", id: 1, kind: .group(members: []))]
    }
}
let directory = SmallDirectory()

// The values macOS 27 has for the same records.
@Test func identifiers() {
    #expect(directory.user(named: "root")?.generatedUID == "FFFFEEEE-DDDD-CCCC-BBBB-AAAA00000000")
    #expect(directory.user(named: "nobody")?.generatedUID == "FFFFEEEE-DDDD-CCCC-BBBB-AAAAFFFFFFFE")
    #expect(directory.group(named: "wheel")?.generatedUID == "ABCDEFAB-CDEF-ABCD-EFAB-CDEF00000000")
}

@Test func attributes() throws {
    let nobody = try #require(directory.record(type: RecordTypes.users, name: "nobody"))
    let all = nobody.attributes(in: directory)
    #expect(all[Attributes.uniqueID] == ["-2"] && all[Attributes.shell] == ["/usr/bin/false"] && all[Attributes.password] == ["*"])
    #expect(all[Attributes.nodeLocation] == ["/Local/Default"] && all[Attributes.realName] == ["Unprivileged User"])
    #expect(nobody.found(asking: nil, in: directory) == all && nobody.found(asking: [Attributes.every], in: directory) == all)
    #expect(Set(nobody.found(asking: [Attributes.shell], in: directory).keys)
        == [Attributes.shell, Attributes.nodeLocation, Attributes.generatedUID, Attributes.recordName, Attributes.recordType])
    #expect(nobody.attributes(asking: [Attributes.shell, "bogus"], in: directory) == [Attributes.shell: ["/usr/bin/false"]])
    let wheel = try #require(directory.group(named: "wheel"))
    #expect(wheel.attributes(in: directory)[Attributes.memberNames] == ["root", "gone"])
    #expect(wheel.attributes(in: directory)[Attributes.memberUIDs] == ["FFFFEEEE-DDDD-CCCC-BBBB-AAAA00000000"])
    #expect(directory.record(type: RecordTypes.all[0], name: "root") == nil)
}

@Test func membership() throws {
    let wheel = try #require(directory.group(named: "wheel")), group = try #require(directory.group(named: "daemon"))
    let root = try #require(directory.user(named: "root")), daemon = try #require(directory.user(named: "daemon"))
    #expect(wheel.hasMember(root) && group.hasMember(daemon) && !wheel.hasMember(daemon) && !root.hasMember(wheel) && !wheel.hasMember(group))
}

@Test func schema() {
    #expect(RecordTypes.all.count == 25 && RecordTypes.all == RecordTypes.all.sorted())
    #expect(Attributes.known(for: RecordTypes.groups)?.count == 27)
    #expect(Attributes.known(for: "dsRecTypeStandard:Hosts")?.count == 3 && Attributes.known(for: "bogus") == nil)
    #expect(Attributes.known(for: nil)!.count > Attributes.known(for: RecordTypes.users)!.count)
}

func names(_ attribute: String?, _ match: Match?, _ values: [String]?, types: [String]? = [RecordTypes.users], limit: Int = 0) -> [String] {
    Query(types: types, attribute: attribute, match: match, values: values, limit: limit).run(in: directory).map(\.name)
}

@Test func matching() {
    #expect(names(Attributes.recordName, .equal, ["ROOT"]) == ["root"] && names(Attributes.recordName, .insensitiveEqual, ["ROOT"]) == ["root"])
    #expect(names(Attributes.recordName, .beginning, ["roo"]) == ["root"] && names(Attributes.recordName, .ending, ["Body"]) == ["nobody"])
    #expect(names(Attributes.recordName, .containing, ["OBOD"]) == ["nobody"])
    #expect(names(Attributes.uniqueID, .equal, ["0"]) == ["root"])
    #expect(names(Attributes.uniqueID, .less, ["1"]) == ["nobody", "root"] && names(Attributes.uniqueID, .greater, ["0"]) == ["daemon"])
    #expect(names(Attributes.recordName, .greater, ["0"]).isEmpty)
    #expect(names("bogus", .equal, ["root"]).isEmpty && names(Attributes.recordName, nil, ["root"]).isEmpty)
    // No attribute is the name, and no values are any.
    #expect(names(nil, .equal, ["root"]) == ["root"] && names(Attributes.recordName, .equal, nil).count == 3)
    #expect(names(nil, .any, nil, limit: 2) == ["nobody", "root"])
    #expect(names(Attributes.recordName, .equal, ["daemon", "wheel"], types: nil) == ["wheel", "daemon", "daemon"])
    #expect(Query(types: nil).isValid && !Query(types: ["bogus"]).isValid)
}

@Test func passwords() throws {
    let path = NSTemporaryDirectory() + "shadow-\(UUID().uuidString)"
    try "root:!locked:1:\nada:hash(x):2:\nbob:*\n".write(toFile: path, atomically: true, encoding: .utf8)
    defer { try? FileManager.default.removeItem(atPath: path) }
    let passwords = Passwords(path: path) { password, _ in "hash(\(password))" }
    #expect(passwords.check("x", user: "ada") == .right && passwords.check("y", user: "ada") == .wrong)
    #expect(passwords.check("x", user: "root") == .unsupported && passwords.check("x", user: "bob") == .unsupported)
    #expect(passwords.check("x", user: "eve") == .unsupported && Passwords(path: "/nowhere").check("x", user: "ada") == .unsupported)
}

@Test func nodesAndTrust() {
    #expect(Nodes.name(type: 0x2200) == "/Local/Default" && Nodes.name(type: 0x2201) == "/Search" && Nodes.name(type: 0x2205) == "/Search")
    #expect(Nodes.name(type: 0x2999) == nil && Nodes.isKnown("/Local") && !Nodes.isKnown("/Nope"))
    #expect(!Nodes.hasRecords("/Contacts"))
    #expect(TrustAccount.name(host: "host.example.com") == "host" && TrustAccount.name(host: "averyveryverylonghostname") == "averyveryverylo")
    #expect(TrustAccount.password(length: 12).count == 12 && TrustAccount.password(length: 0).isEmpty)
}

@Test func theSystemHasRoot() {
    let system = SystemDirectory()
    #expect(system.user(named: "root")?.id == 0 && system.user(named: "no such user") == nil)
    #expect(system.users().filter { $0.name == "root" }.count == 1 && system.groups().contains { $0.id == 0 })
}
