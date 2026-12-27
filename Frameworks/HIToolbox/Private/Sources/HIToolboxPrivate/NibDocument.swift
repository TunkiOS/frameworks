// A Carbon nib's objects, as Interface Builder keeps them in the nib's
// objects.xib: an XML tree of elements with a class, a name, an ID and either
// text or elements of their own. The root's NSIBObjectData has a name table,
// a list of names each followed by the object it stands for.

import GraphiteCore

/// Interface Builder Services' result codes.
public enum NibStatus {
    /// kIBCarbonRuntimeCantFindNibFile.
    public static let noFile: Int32 = -10960
    /// kIBCarbonRuntimeObjectNotOfRequestedType.
    public static let wrongType: Int32 = -10961
    /// kIBCarbonRuntimeCantFindObject.
    public static let noObject: Int32 = -10962
}

/// An element of a nib: an object, or one of an object's properties, which
/// its name tells.
public final class NibElement {
    public let tag: String
    public let attributes: [String: String]
    public internal(set) var children: [NibElement] = []
    /// The characters directly in the element.
    public internal(set) var text = ""

    init(tag: String, attributes: [String: String]) {
        self.tag = tag
        self.attributes = attributes
    }

    public var name: String? { attributes["name"] }
    public var className: String? { attributes["class"] }

    /// The property with a name.
    public subscript(name: String) -> NibElement? { children.first { $0.name == name } }

    public func string(_ name: String) -> String? { self[name]?.text }

    public func integer(_ name: String) -> Int? { string(name).flatMap { Int($0.filter { !$0.isWhitespace }) } }

    /// A switch, given as the element's text or its value attribute.
    public func boolean(_ name: String) -> Bool? {
        guard let found = self[name] else { return nil }
        return ["TRUE", "YES", "1"].contains(found.text.isEmpty ? found.attributes["value"] ?? "" : found.text)
    }

    /// A four-character code, padded with spaces; 0 for none.
    public func code(_ name: String) -> UInt32 {
        guard let text = string(name), !text.isEmpty else { return 0 }
        let bytes = Array((MacRoman.encode(text) ?? []).prefix(4))
        return (bytes + Array(repeating: 0x20, count: 4 - bytes.count)).reduce(0) { $0 << 8 | UInt32($1) }
    }

    /// A rectangle: its top, left, bottom and right.
    public func rectangle(_ name: String) -> Rect? {
        let numbers = (string(name) ?? "").split(whereSeparator: \.isWhitespace).compactMap { Int16($0) }
        guard numbers.count == 4 else { return nil }
        return Rect(top: numbers[0], left: numbers[1], bottom: numbers[2], right: numbers[3])
    }
}

/// The objects of a nib.
public final class NibDocument {
    private let data: NibElement
    private var identified: [String: NibElement] = [:]

    /// nil for bytes that aren't a Carbon nib's.
    public init?(_ bytes: [UInt8]) {
        var reader = NibReader(bytes)
        guard let root = reader.read(),
              let data = ([root] + root.children).first(where: { $0.className == "NSIBObjectData" }) else { return nil }
        self.data = data
        var waiting = [data]
        while let element = waiting.popLast() {
            if let id = element.attributes["id"], element.className != nil { identified[id] = element }
            waiting += element.children
        }
    }

    /// An element, or the object it refers to by ID.
    public func resolve(_ element: NibElement) -> NibElement? {
        guard let id = element.attributes["idRef"] else { return element }
        return identified[id]
    }

    /// The object with a name and a class.
    public func object(named name: String, ofClass className: String) throws(ToolboxStatus) -> NibElement {
        let table = data["nameTable"]?.children ?? []
        guard let place = table.indices.first(where: { table[$0].tag == "string" && table[$0].text == name }),
              table.indices.contains(place + 1), let found = resolve(table[place + 1]) else { throw ToolboxStatus(NibStatus.noObject) }
        guard found.className == className else { throw ToolboxStatus(NibStatus.wrongType) }
        return found
    }
}

/// Reads the XML a nib is in: elements, attributes, text and entities. What
/// starts with a question or an exclamation mark is passed over.
private struct NibReader {
    private let bytes: [UInt8]
    private var place = 0

    init(_ bytes: [UInt8]) { self.bytes = bytes }

    /// The document's element; nil if it isn't closed properly.
    mutating func read() -> NibElement? {
        var open: [NibElement] = []
        while let start = find(UInt8(ascii: "<"), from: place) {
            if let inside = open.last { inside.text += text(place ..< start) }
            place = start
            if starts(with: "<!--") {
                guard skip(past: "-->") else { return nil }
            } else if starts(with: "<?") || starts(with: "<!") {
                guard skip(past: ">") else { return nil }
            } else if starts(with: "</") {
                guard skip(past: ">"), let ended = open.popLast(),
                      String(decoding: bytes[start + 2 ..< place - 1], as: UTF8.self).filter({ !$0.isWhitespace }) == ended.tag else { return nil }
                if !ended.children.isEmpty { ended.text = "" }
                if open.isEmpty { return ended }
            } else {
                guard let (element, isEmpty) = startTag() else { return nil }
                open.last?.children.append(element)
                if !isEmpty { open.append(element) } else if open.isEmpty { return element }
            }
        }
        return nil
    }

    private mutating func startTag() -> (NibElement, isEmpty: Bool)? {
        place += 1
        let tag = word()
        guard !tag.isEmpty else { return nil }
        var attributes: [String: String] = [:]
        while true {
            skipSpace()
            guard place < bytes.count else { return nil }
            if starts(with: "/>") { place += 2; return (NibElement(tag: tag, attributes: attributes), true) }
            if starts(with: ">") { place += 1; return (NibElement(tag: tag, attributes: attributes), false) }
            let name = word()
            skipSpace()
            guard !name.isEmpty, starts(with: "=") else { return nil }
            place += 1
            skipSpace()
            guard place < bytes.count, bytes[place] == UInt8(ascii: "\"") || bytes[place] == UInt8(ascii: "'"),
                  let end = find(bytes[place], from: place + 1) else { return nil }
            attributes[name] = text(place + 1 ..< end)
            place = end + 1
        }
    }

    private mutating func word() -> String {
        let start = place
        while place < bytes.count, !isSpace(bytes[place]), !"=/>".utf8.contains(bytes[place]) { place += 1 }
        return String(decoding: bytes[start ..< place], as: UTF8.self)
    }

    private func isSpace(_ byte: UInt8) -> Bool { byte == 0x20 || (0x09 ... 0x0D).contains(byte) }

    private mutating func skipSpace() { while place < bytes.count, isSpace(bytes[place]) { place += 1 } }

    private func find(_ byte: UInt8, from start: Int) -> Int? { bytes[start...].firstIndex(of: byte) }

    private func starts(with text: String) -> Bool { bytes[place...].starts(with: text.utf8) }

    private mutating func skip(past text: String) -> Bool {
        while place < bytes.count {
            if starts(with: text) { place += text.utf8.count; return true }
            place += 1
        }
        return false
    }

    /// Bytes as text, with entities as the characters they stand for. One
    /// that isn't known stays as it is.
    private func text(_ range: Range<Int>) -> String {
        var result = ""
        for (index, part) in String(decoding: bytes[range], as: UTF8.self).split(separator: "&", omittingEmptySubsequences: false).enumerated() {
            guard index > 0 else { result += part; continue }
            guard let end = part.firstIndex(of: ";"), let character = Self.entity(part[..<end]) else { result += "&" + part; continue }
            result.append(character)
            result += part[part.index(after: end)...]
        }
        return result
    }

    private static func entity(_ name: Substring) -> Character? {
        switch name {
        case "amp": return "&"
        case "lt": return "<"
        case "gt": return ">"
        case "quot": return "\""
        case "apos": return "'"
        default:
            guard name.first == "#" else { return nil }
            let digits = name.dropFirst()
            let code = digits.first == "x" ? UInt32(digits.dropFirst(), radix: 16) : UInt32(digits)
            return code.flatMap(Unicode.Scalar.init).map(Character.init)
        }
    }
}
