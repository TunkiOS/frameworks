import Foundation

/// The entries of a PostScript printer description (PPD) file, looked up the
/// way a printer's older table queries look them up.
///
/// A line `*Key: value` is a plain entry of the key; a line
/// `*Key Option/Text: value` is an entry of the key for one option. Values
/// are taken without their surrounding quotes. Comment lines (`*%`) and
/// lines that are not entries are skipped.
public struct PrinterDescription: Equatable, Sendable {
    /// One entry.
    public struct Entry: Equatable, Sendable {
        /// The main keyword, without the star.
        public var key: String
        /// The option keyword, or nil for a plain entry.
        public var option: String?
        /// The value, without quotes.
        public var value: String
    }

    /// The entries in the order they appear.
    public private(set) var entries: [Entry] = []

    /// Reads the entries of the text of a description file.
    public init(text: String) {
        var lines = text.split(omittingEmptySubsequences: false, whereSeparator: { $0 == "\n" || $0 == "\r" }).makeIterator()
        while let line = lines.next() {
            guard line.hasPrefix("*"), !line.hasPrefix("*%"), let colon = line.firstIndex(of: ":") else { continue }
            let head = line[line.index(after: line.startIndex)..<colon]
            var value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            // A quoted value may run over several lines.
            if value.hasPrefix("\""), value.count == 1 || !value.dropFirst().contains("\"") {
                while let next = lines.next() {
                    value += "\n" + next
                    if next.contains("\"") { break }
                }
            }
            if value.hasPrefix("\""), let end = value.dropFirst().firstIndex(of: "\"") {
                value = String(value[value.index(after: value.startIndex)..<end])
            }
            let parts = head.split(separator: " ", maxSplits: 1)
            guard let key = parts.first, !key.isEmpty else { continue }
            let option = parts.count > 1 ? String(parts[1].split(separator: "/", maxSplits: 1).first ?? "") : nil
            entries.append(Entry(key: String(key), option: option, value: value))
        }
    }

    /// Whether the file has an entry of the key.
    public func contains(_ key: String) -> Bool { entries.contains { $0.key == key } }

    /// The value of the key's plain entry, nil when it has none.
    public func string(for key: String) -> String? { entries.first { $0.key == key && $0.option == nil }?.value }

    /// The option keywords of the key's entries, or the value of its plain
    /// entry when it has no options; nil when the key is not there.
    public func strings(for key: String) -> [String]? {
        let matching = entries.filter { $0.key == key }
        guard !matching.isEmpty else { return nil }
        let options = matching.compactMap(\.option)
        if !options.isEmpty {
            var seen = Set<String>()
            return options.filter { seen.insert($0).inserted }
        }
        return matching.map(\.value)
    }

    /// The leading number of the key's value, 0 when there is none.
    public func number(for key: String) -> Double {
        guard let value = string(for: key) else { return 0 }
        return Self.leadingNumber(value) ?? 0
    }

    /// Whether the key's value is True or a number other than zero.
    public func flag(for key: String) -> Bool {
        guard let value = string(for: key) else { return false }
        return value == "True" || (Self.leadingNumber(value) ?? 0) != 0
    }

    /// The numbers of the key's value, separated by spaces; empty when one is not a number.
    public func numbers(for key: String) -> [Double] {
        guard let value = string(for: key) else { return [] }
        let numbers = value.split(whereSeparator: { $0 == " " || $0 == "\t" }).map { Double($0) }
        return numbers.contains(nil) ? [] : numbers.compactMap { $0 }
    }

    /// The number a value starts with, as C's conversion reads it.
    static func leadingNumber(_ text: String) -> Double? {
        var digits = ""
        var seenPoint = false
        for character in text.trimmingCharacters(in: .whitespaces) {
            if character.isASCII, character.isNumber { digits.append(character) }
            else if character == ".", !seenPoint { seenPoint = true; digits.append(character) }
            else if (character == "-" || character == "+"), digits.isEmpty { digits.append(character) }
            else { break }
        }
        return Double(digits)
    }
}
