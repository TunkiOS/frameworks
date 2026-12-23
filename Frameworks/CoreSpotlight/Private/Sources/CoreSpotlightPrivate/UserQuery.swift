import Foundation

/// What a person typed to search for.
public struct UserQuery: Sendable {
    private let words: [String]
    /// The attributes whose texts are searched, with the most important first.
    static let attributes = ["title", "displayName", "alternateNames", "keywords", "contentDescription", "subject", "authorNames",
                             "recipientNames", "textContent"]

    public init(_ text: String) { words = Self.words(text) }

    private static func words(_ text: String) -> [String] { TextPattern.words(TextPattern.fold(text, [.ignoresCase, .ignoresDiacritics])) }

    /// How well an item is found, from the place of the attributes: less is better. It is nil unless each word starts one of the
    /// item's. Nothing typed finds nothing.
    public func rank(of attributes: [String: AttributeValue]) -> Int? {
        guard !words.isEmpty else { return nil }
        let found = Self.attributes.map { name -> [String] in
            (attributes[name]?.elements ?? []).flatMap { value -> [String] in
                if case .text(let text) = value { return Self.words(text) }
                return []
            }
        }
        var rank = 0
        for word in words {
            guard let place = found.firstIndex(where: { $0.contains { $0.hasPrefix(word) } }) else { return nil }
            rank += place
        }
        return rank
    }
}

/// The names of attributes that programs add.
public enum CustomKey {
    /// Only letters, digits, underscores and spaces of ASCII.
    ///
    /// QUIRK: spaces, a digit at the start and no name at all are allowed, against the documentation. Observed on macOS 27.0;
    /// the test is "keys" in Tests/main.swift.
    public static func isValid(_ name: String) -> Bool {
        name.unicodeScalars.allSatisfy { $0.isASCII && ($0.properties.isAlphabetic || ("0"..."9").contains($0) || $0 == "_" || $0 == " ") }
    }
}
