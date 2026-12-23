#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// An element of the Distinguished Encoding Rules (ITU-T X.690), with its place in the bytes it was read from.
public struct DERElement: Equatable, Sendable {
    /// The identifier octet: the class, whether it is constructed, and the number.
    public var tag: UInt8
    /// The whole element.
    public var raw: Data
    /// What is in it.
    public var content: Data

    public static let boolean: UInt8 = 0x01, integer: UInt8 = 0x02, bitString: UInt8 = 0x03, octetString: UInt8 = 0x04
    public static let null: UInt8 = 0x05, objectIdentifier: UInt8 = 0x06, sequence: UInt8 = 0x30, set: UInt8 = 0x31

    /// The first element of some bytes, or nil if they don't begin with one. Lengths have to be definite and as short as can be.
    public init?(prefixOf data: Data) {
        let bytes = data, start = bytes.startIndex
        guard bytes.count >= 2, bytes[start] & 0x1f != 0x1f else { return nil }
        var header = 2, length = Int(bytes[start + 1])
        if length >= 0x80 {
            let count = length & 0x7f
            guard (1...4).contains(count), bytes.count >= 2 + count else { return nil }
            length = bytes[(start + 2)..<(start + 2 + count)].reduce(0) { $0 << 8 | Int($1) }
            guard length >= 0x80, bytes[start + 2] != 0 else { return nil }
            header += count
        }
        guard bytes.count - header >= length else { return nil }
        tag = bytes[start]
        raw = bytes[start..<(start + header + length)]
        content = bytes[(start + header)..<(start + header + length)]
    }

    /// The one element that some bytes are, with nothing after it.
    public init?(_ data: Data) {
        self.init(prefixOf: data)
        guard raw.count == data.count else { return nil }
    }

    /// The elements inside, or nil if what is inside isn't made of elements.
    public var elements: [DERElement]? { DERElement.list(content) }

    /// The elements that some bytes consist of.
    public static func list(_ data: Data) -> [DERElement]? {
        var rest = data, result: [DERElement] = []
        while !rest.isEmpty {
            guard let element = DERElement(prefixOf: rest) else { return nil }
            result.append(element)
            rest = rest.dropFirst(element.raw.count)
        }
        return result
    }

    /// Those inside, if this has the tag.
    func elements(_ tag: UInt8) -> [DERElement]? { self.tag == tag ? elements : nil }

    /// An object identifier with dots.
    public var identifier: String? {
        guard tag == Self.objectIdentifier, let last = content.last, last & 0x80 == 0 else { return nil }
        var arcs: [UInt64] = [], value: UInt64 = 0, isFirst = true
        for byte in content {
            guard value <= UInt64.max >> 7, !(value == 0 && isFirst && byte == 0x80) else { return nil }
            value = value << 7 | UInt64(byte & 0x7f)
            isFirst = false
            if byte & 0x80 == 0 {
                arcs.append(value)
                (value, isFirst) = (0, true)
            }
        }
        let root = min(arcs[0] / 40, 2)
        return ([root, arcs[0] - root * 40] + arcs.dropFirst()).map(String.init).joined(separator: ".")
    }

    /// A small whole number.
    public var number: Int? {
        guard tag == Self.integer, let first = content.first, content.count <= 8 else { return nil }
        return content.reduce(first & 0x80 != 0 ? -1 : 0) { $0 << 8 | Int($1) }
    }

    public var truth: Bool? { tag == Self.boolean && content.count == 1 ? content.first != 0 : nil }

    /// The bytes of a bit string that has whole bytes only.
    public var bits: Data? { tag == Self.bitString && content.first == 0 ? content.dropFirst() : nil }

    /// The text of any of the string types.
    public var text: String? {
        switch tag {
        case 0x0c, 0x12, 0x13, 0x16, 0x1a: return String(decoding: content, as: UTF8.self)
        case 0x14: return String(String.UnicodeScalarView(content.map { Unicode.Scalar($0) }))
        case 0x1e:
            let bytes = [UInt8](content)
            guard bytes.count % 2 == 0 else { return nil }
            return String(decoding: stride(from: 0, to: bytes.count, by: 2).map { UInt16(bytes[$0]) << 8 | UInt16(bytes[$0 + 1]) }, as: UTF16.self)
        case 0x1c:
            let bytes = [UInt8](content)
            guard bytes.count % 4 == 0 else { return nil }
            return String(decoding: stride(from: 0, to: bytes.count, by: 4).map { i in (0..<4).reduce(UInt32(0)) { $0 << 8 | UInt32(bytes[i + $1]) } }, as: UTF32.self)
        default: return nil
        }
    }

    /// The time of a UTCTime or a GeneralizedTime in Zulu time with seconds, as seconds since the start of 2001.
    public var time: Double? {
        var digits = [UInt8](content)
        guard digits.popLast() == UInt8(ascii: "Z"), digits.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
        func number(_ range: Range<Int>) -> Int { digits[range].reduce(0) { $0 * 10 + Int($1 - 0x30) } }
        var year: Int
        switch (tag, digits.count) {
        case (0x17, 12):
            year = number(0..<2)
            // Until 2049 (RFC 5280, 4.1.2.5.1).
            year += year < 50 ? 2000 : 1900
            digits.insert(contentsOf: [0, 0], at: 0)
        case (0x18, 14): year = number(0..<4)
        default: return nil
        }
        let month = number(4..<6), day = number(6..<8), hour = number(8..<10), minute = number(10..<12), second = number(12..<14)
        guard (1...12).contains(month), (1...31).contains(day), hour < 24, minute < 60, second <= 60 else { return nil }
        // Days since the start of 2001, with years that begin in March.
        if month <= 2 { year -= 1 }
        let days = 365 * year + year / 4 - year / 100 + year / 400 + (153 * ((month + 9) % 12) + 2) / 5 + day - 1 - 730_791
        return Double(((days * 24 + hour) * 60 + minute) * 60 + second)
    }
}

/// Writes elements.
public enum DER {
    public static let null: [UInt8] = [0x05, 0x00]

    public static func element(_ tag: UInt8, _ content: [UInt8]) -> [UInt8] {
        var length: [UInt8] = [UInt8(truncatingIfNeeded: content.count)]
        if content.count >= 0x80 {
            length = []
            var rest = content.count
            while rest > 0 {
                length.insert(UInt8(rest & 0xff), at: 0)
                rest >>= 8
            }
            length.insert(0x80 | UInt8(length.count), at: 0)
        }
        return [tag] + length + content
    }

    public static func sequence(_ elements: [[UInt8]]) -> [UInt8] { element(DERElement.sequence, elements.flatMap { $0 }) }

    /// A whole number that isn't negative, from its bytes with the highest first.
    public static func integer(_ magnitude: some Collection<UInt8>) -> [UInt8] {
        let digits = [UInt8](magnitude.drop { $0 == 0 })
        return element(DERElement.integer, (digits.first ?? 0x80) & 0x80 != 0 ? [0] + digits : digits)
    }

    public static func bitString(_ bytes: some Collection<UInt8>) -> [UInt8] { element(DERElement.bitString, [0] + bytes) }

    public static func objectIdentifier(_ text: String) -> [UInt8] {
        var arcs = text.split(separator: ".").compactMap { UInt64($0) }
        guard arcs.count >= 2 else { return [] }
        arcs.replaceSubrange(0..<2, with: [arcs[0] * 40 + arcs[1]])
        return element(DERElement.objectIdentifier, arcs.flatMap { arc -> [UInt8] in
            var bytes = [UInt8(arc & 0x7f)], rest = arc >> 7
            while rest > 0 {
                bytes.insert(UInt8(rest & 0x7f) | 0x80, at: 0)
                rest >>= 7
            }
            return bytes
        })
    }
}

/// The signature of a curve's key as two numbers (RFC 3279, 2.2.3).
public enum ECDSASignature {
    public static func isWellFormed(_ data: Data) -> Bool {
        guard let parts = DERElement(data)?.elements(DERElement.sequence) else { return false }
        return parts.count == 2 && parts.allSatisfy { $0.tag == 2 && !$0.content.isEmpty }
    }
}
