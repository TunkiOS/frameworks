/// The rules for the names that records, zones and fields go by.
public enum CloudName {
    /// What a name is checked for.
    @frozen public enum Rule: Int, Sendable {
        /// Any text of up to 255 characters, as records and zones have.
        case identifier
        /// A letter or an underscore, then letters, digits and underscores.
        case symbol
        /// A symbol that isn't one of a record's own properties.
        case field
    }

    static let longest = 255
    static let reserved: Set<String> = ["recordID", "recordType", "creationDate", "creatorUserRecordID", "modificationDate",
                                        "lastModifiedUserRecordID", "recordChangeTag", "etag"]
    /// What CloudKit's own types and fields start with.
    static let own = "cloudkit."

    /// Why a name isn't allowed, for the exception that is raised, or nil if it is.
    public static func problem(with name: String?, called label: String, rule: Rule) -> String? {
        guard let name else { return "\(label) can not be nil" }
        guard !name.isEmpty else { return "\(label) can not be empty" }
        guard name.utf16.count <= longest else { return "\(label) (\(name)) is too long" }
        guard rule != .identifier else { return nil }
        guard isSymbol(name.hasPrefix(own) ? name.dropFirst(own.count) : name[...]) else { return "\(label) (\(name)) contains invalid characters" }
        return rule == .field && reserved.contains(name) ? "\"\(name)\" is a reserved key name" : nil
    }

    static func isSymbol(_ name: Substring) -> Bool {
        func isLetter(_ byte: UInt8) -> Bool { byte == 0x5F || (0x41...0x5A).contains(byte) || (0x61...0x7A).contains(byte) }
        guard let first = name.utf8.first, isLetter(first) else { return false }
        return name.utf8.allSatisfy { isLetter($0) || (0x30...0x39).contains($0) }
    }

    /// The words and marks of some text in small letters, each once, as they are found.
    public static func tokens(in text: String) -> [String] {
        let characters = Array(text.lowercased())
        func isWord(_ character: Character) -> Bool { character.isLetter || character.isNumber || character == "_" }
        var tokens: [String] = [], word = ""
        func end() {
            if !word.isEmpty { tokens.append(word) }
            word = ""
        }
        for (index, character) in characters.enumerated() {
            // An apostrophe or a dot between letters is part of a word.
            let isInside = "'’.".contains(character) && !word.isEmpty && index + 1 < characters.count && isWord(characters[index + 1])
            if isWord(character) || isInside {
                word.append(character)
            } else {
                end()
                if !character.isWhitespace { tokens.append(String(character)) }
            }
        }
        end()
        var seen: Set<String> = []
        return tokens.filter { seen.insert($0).inserted }
    }
}
