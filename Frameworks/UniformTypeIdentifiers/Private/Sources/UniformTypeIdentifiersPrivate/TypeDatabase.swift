import Synchronization

/// The declared types, and how tags and identifiers lead to them.
public final class TypeDatabase: Sendable {
    private struct Contents {
        /// In declaration order: the first of the types with a tag is the preferred one.
        var records: [TypeRecord] = []
        var indexes: [String: Int] = [:]

        mutating func add(_ record: TypeRecord) {
            guard indexes[record.identifier.lowercased()] == nil else { return }
            indexes[record.identifier.lowercased()] = records.count
            records.append(record)
        }

        func declared(_ identifier: String) -> TypeRecord? { indexes[identifier.lowercased()].map { records[$0] } }
    }

    private let contents: Mutex<Contents>

    /// A database of the system's types.
    public init() {
        var contents = Contents()
        systemTypes.forEach { contents.add($0) }
        self.contents = Mutex(contents)
    }

    /// Adds a program's own types. One that is already declared stays as it is.
    public func declare(_ records: [TypeRecord]) {
        contents.withLock { contents in records.forEach { contents.add($0) } }
    }

    // MARK: Identifiers

    /// The declared or dynamic type with an identifier, in any case.
    public func type(_ identifier: String, allowUndeclared: Bool = false) -> TypeRecord? {
        guard Self.isValid(identifier) else { return nil }
        if let record = contents.withLock({ $0.declared(identifier) }) { return record }
        if let record = DynamicIdentifier.record(identifier) { return record }
        return allowUndeclared && identifier.contains(".") ? TypeRecord(identifier: identifier, isDeclared: false) : nil
    }

    /// The type a program says it declares.
    ///
    /// QUIRK: when nothing declares it, the type says it is declared but conforms to nothing, not even to the
    /// type the program names (macOS 27). `undeclaredConstantTypesConformToNothing` pins it.
    public func constantType(_ identifier: String) -> TypeRecord { type(identifier) ?? TypeRecord(identifier: identifier) }

    /// Letters, digits, dots and hyphens, not starting with a hyphen.
    static func isValid(_ identifier: String) -> Bool {
        guard let first = identifier.utf8.first, first != UInt8(ascii: "-") else { return false }
        return identifier.utf8.allSatisfy { byte in
            switch byte {
            case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"),
                 UInt8(ascii: "."), UInt8(ascii: "-"): return true
            default: return false
            }
        }
    }

    // MARK: Conformance

    /// Every type a type conforms to, directly or not, without itself.
    public func supertypes(of record: TypeRecord) -> [TypeRecord] {
        contents.withLock { contents in
            var seen: Set = [record.identifier.lowercased()], found: [TypeRecord] = [], pending = record.conformsTo
            while let next = pending.popLast() {
                guard seen.insert(next.lowercased()).inserted, let parent = contents.declared(next) else { continue }
                found.append(parent)
                pending += parent.conformsTo
            }
            return found
        }
    }

    /// Whether a type is another one, or conforms to it.
    public func conforms(_ record: TypeRecord, to identifier: String) -> Bool {
        let wanted = identifier.lowercased()
        return record.identifier.lowercased() == wanted || supertypes(of: record).contains { $0.identifier.lowercased() == wanted }
    }

    /// Whether a type conforms to another one and is not that type.
    public func isSubtype(_ record: TypeRecord, of identifier: String) -> Bool {
        record.identifier.lowercased() != identifier.lowercased() && conforms(record, to: identifier)
    }

    // MARK: Tags

    /// The types with a tag that conform to a type, the preferred one first. When none is declared, one is made up.
    public func types(tag: String, tagClass: String, conformingTo supertype: String?) -> [TypeRecord] {
        guard let tag = TagClass.normalized(tag, in: tagClass) else { return [] }
        let ignoresCase = tagClass == TagClass.filenameExtension || tagClass == TagClass.mimeType
        let tagged = contents.withLock { contents in
            contents.records.filter { record in
                record.tags[tagClass]?.contains { ignoresCase ? $0.lowercased() == tag : $0 == tag } ?? false
            }
        }
        let matches = supertype.map { supertype in tagged.filter { conforms($0, to: supertype) } } ?? tagged
        guard matches.isEmpty else { return matches }
        return [TypeRecord(identifier: DynamicIdentifier.identifier(tag: tag, tagClass: tagClass, conformingTo: supertype),
                           conformsTo: supertype.map { [$0] } ?? [], tags: [tagClass: [tag]], isDynamic: true, isDeclared: false)]
    }

    /// The preferred type for a tag.
    public func type(tag: String, tagClass: String, conformingTo supertype: String?) -> TypeRecord? {
        types(tag: tag, tagClass: tagClass, conformingTo: supertype).first
    }

    /// The extension to add to a file's name so that it says the file has a type: nil when the type has no
    /// extension, or when the name's extension already is one of the type or of a type that conforms to it.
    public func extensionToAppend(to name: String, for record: TypeRecord) -> String? {
        guard let wanted = record.preferredFilenameExtension else { return nil }
        let last = name.split(separator: "/", omittingEmptySubsequences: true).last ?? ""
        if let dot = last.lastIndex(of: "."), dot != last.startIndex, last.index(after: dot) != last.endIndex {
            let current = last[last.index(after: dot)...].lowercased()
            if record.tags[TagClass.filenameExtension]?.contains(where: { $0.lowercased() == current }) == true { return nil }
            if types(tag: current, tagClass: TagClass.filenameExtension, conformingTo: record.identifier).contains(where: \.isDeclared) {
                return nil
            }
        }
        return wanted
    }
}
