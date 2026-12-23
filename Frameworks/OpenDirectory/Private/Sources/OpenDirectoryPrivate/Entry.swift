/// A user or a group.
public struct Entry: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case user(primaryGroup: UInt32, home: String, shell: String)
        case group(members: [String])
    }

    public var name: String
    public var realName: String
    public var id: UInt32
    public var kind: Kind

    public init(name: String, realName: String = "", id: UInt32, kind: Kind) {
        (self.name, self.realName, self.id, self.kind) = (name, realName, id, kind)
    }

    public var type: String {
        if case .user = kind { RecordTypes.users } else { RecordTypes.groups }
    }

    /// QUIRK: users and groups that were made with no identifier of their own have one with their number at its end,
    /// as seen for root, daemon and nobody on macOS 27. Pinned by `identifiers`.
    public var generatedUID: String {
        let digits = String(id, radix: 16, uppercase: true)
        let number = String(repeating: "0", count: 8 - digits.count) + digits
        return if case .user = kind { "FFFFEEEE-DDDD-CCCC-BBBB-AAAA" + number } else { "ABCDEFAB-CDEF-ABCD-EFAB-CDEF" + number }
    }

    /// Identifiers are written with a sign: nobody is -2.
    static func text(_ id: UInt32) -> String { String(Int32(bitPattern: id)) }

    /// Every attribute the record has, with its values.
    public func attributes(in directory: some Directory) -> [String: [String]] {
        var values = [
            Attributes.nodeLocation: ["/Local/Default"], Attributes.recordType: [type], Attributes.recordName: [name],
            Attributes.realName: [realName.isEmpty ? name : realName], Attributes.generatedUID: [generatedUID], Attributes.password: ["*"],
        ]
        switch kind {
        case .user(let primaryGroup, let home, let shell):
            values[Attributes.uniqueID] = [Entry.text(id)]
            values[Attributes.primaryGroupID] = [Entry.text(primaryGroup)]
            values[Attributes.homeDirectory] = [home]
            values[Attributes.shell] = [shell]
        case .group(let members):
            values[Attributes.primaryGroupID] = [Entry.text(id)]
            guard !members.isEmpty else { break }
            values[Attributes.memberNames] = members
            let identifiers = members.compactMap { directory.user(named: $0)?.generatedUID }
            if !identifiers.isEmpty { values[Attributes.memberUIDs] = identifiers }
        }
        return values
    }

    /// The attributes a record is found with when these are asked for: all of them for nil, and otherwise also the
    /// ones every record is found with.
    public func found(asking names: [String]?, in directory: some Directory) -> [String: [String]] {
        guard let names else { return attributes(in: directory) }
        return attributes(asking: names, in: directory, always: Attributes.always)
    }

    /// The attributes asked for that the record has.
    public func attributes(asking names: [String], in directory: some Directory, always: Set<String> = []) -> [String: [String]] {
        let all = attributes(in: directory)
        // Every attribute here is a standard one.
        if names.contains(Attributes.every) || names.contains(Attributes.everyStandard) { return all }
        return all.filter { names.contains($0.key) || always.contains($0.key) }
    }

    /// Whether this is a group the user is in, by its list or as the user's own group.
    public func hasMember(_ other: Entry) -> Bool {
        guard case .group(let members) = kind, case .user(let primaryGroup, _, _) = other.kind else { return false }
        return primaryGroup == id || members.contains(other.name)
    }
}
