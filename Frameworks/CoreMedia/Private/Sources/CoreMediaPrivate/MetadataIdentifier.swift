import Foundation

/// The name of an item of metadata: the space its key is in, and the key.
///
/// It is written as `space/key`, with bytes that can't stand in an address as `%` and two digits.
public struct MetadataIdentifier: Equatable, Sendable {
    public enum Key: Equatable, Sendable {
        case text(String)
        case number(Int32)
        case bytes([UInt8])
    }

    public var space: String
    public var bytes: [UInt8]

    /// How a space writes its keys.
    private enum Form { case utf8, macRoman, fourBytes, id3, other }

    private static func form(of space: String) -> Form {
        switch space {
        case "mdta": .utf8
        case "udta", "uiso", "itsk": .fourBytes
        case "org.id3": .id3
        case "icy ", "icy": .macRoman
        default: .other
        }
    }

    private static let badKey = MediaError(-16302), badLength = MediaError(-16303), badSpace = MediaError(-16306), badIdentifier = MediaError(-16307)

    public init(key: Key, space: String) throws(MediaError) {
        let form = Self.form(of: space)
        guard !space.isEmpty, form == .macRoman || !space.contains(" ") else { throw Self.badSpace }
        self.space = space
        switch key {
        case .text(let text):
            guard let data = text.data(using: form == .utf8 || form == .other ? .utf8 : .macOSRoman) else { throw Self.badKey }
            bytes = Array(data)
        case .number(let number): bytes = withUnsafeBytes(of: number.bigEndian, Array.init)
        case .bytes(let given): bytes = given
        }
        guard !bytes.isEmpty, form != .fourBytes || bytes.count == 4 else { throw Self.badLength }
    }

    /// What a file has, which is taken as it is.
    public init(uncheckedSpace space: String, bytes: [UInt8]) { (self.space, self.bytes) = (space, bytes) }

    /// The space of an identifier, which may have a key that is wrong.
    public static func space(of text: String) throws(MediaError) -> String {
        guard let slash = text.firstIndex(of: "/"), slash != text.startIndex, text.index(after: slash) != text.endIndex,
              let bytes = decode(text[..<slash]) else { throw badIdentifier }
        let space = String(decoding: bytes, as: UTF8.self)
        return space == "id3" ? "org.id3" : space
    }

    public init(_ text: String) throws(MediaError) {
        space = try Self.space(of: text)
        guard let bytes = Self.decode(text[text.index(after: text.firstIndex(of: "/")!)...]) else { throw Self.badKey }
        guard Self.form(of: space) != .fourBytes || bytes.count == 4 else { throw Self.badLength }
        self.bytes = bytes
    }

    /// The key as a program is given it, which depends on the space.
    public var key: Key {
        switch Self.form(of: space) {
        // QUIRK: a text ends before its first byte of 0. Observed on macOS 27.0; textWithZero pins it.
        case .utf8: .text(String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self))
        case .macRoman, .id3: .text(String(data: Data(bytes), encoding: .macOSRoman) ?? "")
        case .fourBytes: .number(bytes.reduce(0) { $0 << 8 | Int32(truncatingIfNeeded: $1) })
        case .other: .bytes(bytes)
        }
    }

    public var text: String {
        let name = switch space {
        case "org.id3": "id3"
        case "icy ": "icy"
        default: space
        }
        return Self.encode(name.utf8) + "/" + Self.encode(bytes)
    }

    /// The characters that stand for themselves.
    private static let plain = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~!*'()&=+$,;:@?".utf8)

    private static func encode(_ bytes: some Sequence<UInt8>) -> String {
        bytes.map { plain.contains($0) ? String(UnicodeScalar($0)) : String(format: "%%%02X", Int($0)) }.joined()
    }

    private static func decode(_ text: Substring) -> [UInt8]? {
        var result: [UInt8] = [], rest = text.utf8[...]
        while let first = rest.popFirst() {
            guard first == UInt8(ascii: "%") else { result.append(first); continue }
            guard rest.count >= 2, rest.prefix(2).allSatisfy({ Character(UnicodeScalar($0)).isHexDigit }),
                  let byte = UInt8(String(decoding: rest.prefix(2), as: UTF8.self), radix: 16) else { return nil }
            result.append(byte)
            rest = rest.dropFirst(2)
        }
        return result
    }
}
