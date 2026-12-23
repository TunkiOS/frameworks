/// The code that players share to join a party: two parts of the same length, with a dash between them.
public struct PartyCode: Equatable, Sendable {
    /// The characters of a code that the framework makes: digits and capitals that aren't mistaken for each other.
    public static let alphabet: [Character] = Array("23456789CFGHJMPQRVWX")
    /// How long each part may be.
    public static let partLengths = 2...6

    public let text: String

    /// Nil if the text isn't a party code. Each part has characters of the alphabet, or the whole code has digits only.
    public init?(_ text: String) {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 2, parts[0].count == parts[1].count, Self.partLengths.contains(parts[0].count) else { return nil }
        let characters = parts.joined()
        guard characters.allSatisfy({ ("0"..."9").contains($0) }) || characters.allSatisfy(Self.alphabet.contains) else { return nil }
        self.text = text
    }

    /// A new code with two parts of four characters.
    public static func random(using generator: inout some RandomNumberGenerator) -> PartyCode {
        func part() -> String { String((0..<4).map { _ in alphabet.randomElement(using: &generator)! }) }
        return PartyCode(part() + "-" + part())!
    }
}
