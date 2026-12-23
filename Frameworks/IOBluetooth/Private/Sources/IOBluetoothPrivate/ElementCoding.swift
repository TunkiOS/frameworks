// The bytes of elements and records, as the Service Discovery Protocol sends them (Bluetooth Core, Vol 3, Part B, 3):
// a byte of the kind and the size's descriptor, the size if the descriptor asks for it, and the value. Numbers have
// their first byte first.

private func number(_ bytes: ArraySlice<UInt8>) -> UInt64 { bytes.reduce(0) { $0 << 8 | UInt64($1) } }
private func bytes(_ number: UInt64, _ count: Int) -> [UInt8] {
    (0..<count).reversed().map { $0 < 8 ? UInt8(truncatingIfNeeded: number >> (8 * UInt64($0))) : 0 }
}

extension DataElement {
    /// More lists inside each other than a record has. What a device sends is not to be trusted.
    private static let deepest = 16

    /// Reads the element at the beginning of the bytes, and removes it from them.
    public init?(reading bytes: inout ArraySlice<UInt8>) { self.init(reading: &bytes, depth: 0) }

    private init?(reading input: inout ArraySlice<UInt8>, depth: Int) {
        guard depth < DataElement.deepest, let first = input.popFirst(), let kind = Kind(rawValue: first >> 3) else { return nil }
        let descriptor = first & 7
        var size = 1 << Int(min(descriptor, 4))
        if kind == .none {
            size = 0
        } else if descriptor > 4 {
            let length = 1 << Int(descriptor - 5)
            guard input.count >= length else { return nil }
            size = Int(number(input.prefix(length)))
            input.removeFirst(length)
        }
        guard DataElement.isAllowed(descriptor, for: kind), input.count >= size else { return nil }
        var content = input.prefix(size)
        input.removeFirst(size)
        let value: Value
        switch kind {
        case .none: value = .nothing
        case .unsigned: value = size == 16 ? .wide(Array(content)) : .unsigned(number(content))
        case .signed where size == 16: value = .wide(Array(content))
        case .signed: value = .signed(Int64(bitPattern: number(content) << UInt64(64 - size * 8)) >> Int64(64 - size * 8))
        case .uuid:
            guard let uuid = ServiceUUID(bytes: Array(content)) else { return nil }
            value = .uuid(uuid)
        case .text, .url: value = .text(String(decoding: content, as: UTF8.self))
        case .flag: value = .flag(content.first != 0)
        case .sequence, .alternatives:
            var elements: [DataElement] = []
            while !content.isEmpty {
                guard let element = DataElement(reading: &content, depth: depth + 1) else { return nil }
                elements.append(element)
            }
            value = .list(elements)
        }
        self.init(kind: kind, sizeDescriptor: descriptor, value: value)
    }

    private static func isAllowed(_ descriptor: UInt8, for kind: Kind) -> Bool {
        switch kind {
        case .none, .flag: descriptor == 0
        case .unsigned, .signed: descriptor < 5
        case .uuid: [1, 2, 4].contains(descriptor)
        case .text, .url, .sequence, .alternatives: descriptor > 4
        }
    }

    /// The bytes a value takes, without what is written before it.
    public var size: Int {
        switch value {
        case .nothing: 0
        case .flag: 1
        case .unsigned, .signed, .wide: 1 << Int(min(sizeDescriptor, 4))
        case .uuid(let uuid): uuid.bytes.count
        case .text(let text): text.utf8.count
        case .list(let elements): elements.reduce(0) { $0 + ($1.encoded()?.count ?? 0) }
        }
    }

    /// The element's bytes, or nil if its value isn't of its kind.
    public func encoded() -> [UInt8]? {
        let content: [UInt8]
        switch (kind, value) {
        case (.none, .nothing): content = []
        case (.unsigned, .unsigned(let number)): content = bytes(number, size)
        case (.signed, .signed(let number)):
            content = sizeDescriptor < 4 ? bytes(UInt64(bitPattern: number), size)
                : [UInt8](repeating: number < 0 ? 0xFF : 0, count: 8) + bytes(UInt64(bitPattern: number), 8)
        case (.unsigned, .wide(let given)), (.signed, .wide(let given)):
            guard given.count == 16, sizeDescriptor == 4 else { return nil }
            content = given
        case (.uuid, .uuid(let uuid)): content = uuid.bytes
        case (.text, .text(let text)), (.url, .text(let text)): content = Array(text.utf8)
        case (.flag, .flag(let flag)): content = [flag ? 1 : 0]
        case (.sequence, .list(let elements)), (.alternatives, .list(let elements)):
            var all: [UInt8] = []
            for element in elements {
                guard let encoded = element.encoded() else { return nil }
                all += encoded
            }
            content = all
        default: return nil
        }
        guard let descriptor = DataElement.sizeDescriptor(kind: kind, size: content.count) else { return nil }
        let length = descriptor > 4 ? bytes(UInt64(content.count), 1 << Int(descriptor - 5)) : []
        return [kind.rawValue << 3 | descriptor] + length + content
    }
}

extension ServiceRecord {
    /// Reads a list of attributes' numbers and values.
    public init?(encoded: [UInt8]) {
        var rest = encoded[...]
        guard let element = DataElement(reading: &rest), rest.isEmpty, element.kind == .sequence, case .list(let parts) = element.value,
              parts.count % 2 == 0 else { return nil }
        var attributes: [UInt16: DataElement] = [:]
        for index in stride(from: 0, to: parts.count, by: 2) {
            guard case .unsigned(let number) = parts[index].value, let key = UInt16(exactly: number) else { return nil }
            attributes[key] = parts[index + 1]
        }
        self.init(attributes: attributes)
    }

    /// The record's bytes, with its attributes in order, or nil if one's value isn't of its kind.
    public func encoded() -> [UInt8]? {
        let parts = attributes.sorted { $0.key < $1.key }.flatMap { [DataElement(kind: .unsigned, sizeDescriptor: 1, value: .unsigned(UInt64($0.key))), $0.value] }
        return DataElement(kind: .sequence, sizeDescriptor: 5, value: .list(parts)).encoded()
    }

    /// The number of the attribute that a service dictionary's key begins with, in hexadecimal: "0001 - ServiceClassIDList".
    /// What follows it is after a space.
    public static func attributeNumber(ofKey key: String) -> UInt16? {
        let digits = key.prefix { $0 != " " }
        return digits.allSatisfy(\.isHexDigit) ? UInt16(digits, radix: 16) : nil
    }
}
