/// A value in a service's description, as the Service Discovery Protocol has them.
public struct DataElement: Sendable {
    /// The kinds of values, by the protocol's numbers.
    public enum Kind: UInt8, Sendable {
        case none, unsigned, signed, uuid, text, flag, sequence, alternatives, url
    }

    @frozen public enum Value: Hashable, Sendable {
        case nothing
        case unsigned(UInt64)
        case signed(Int64)
        case uuid(ServiceUUID)
        case text(String)
        case flag(Bool)
        case list([DataElement])
        /// A number that is too large for the others, as its 16 bytes.
        case wide([UInt8])
    }

    public var kind: Kind
    /// How the size is written: 0 to 4 are for 1, 2, 4, 8 and 16 bytes, and 5 to 7 for a size of its own.
    public var sizeDescriptor: UInt8
    public var value: Value

    public init(kind: Kind, sizeDescriptor: UInt8, value: Value) {
        (self.kind, self.sizeDescriptor, self.value) = (kind, sizeDescriptor, value)
    }

    /// The descriptor for a value of a number of bytes, or nil if this kind can't have that many.
    public static func sizeDescriptor(kind: Kind, size: Int) -> UInt8? {
        switch kind {
        case .none: return 0
        case .flag: return size == 1 ? 0 : nil
        case .unsigned, .signed, .uuid: return [1: 0, 2: 1, 4: 2, 8: 3, 16: 4][size]
        case .text, .sequence, .alternatives, .url: return size < 0x100 ? 5 : size < 0x1_0000 ? 6 : 7
        }
    }

    /// The bytes a value takes with what is written before it.
    public static func encodedLength(size: Int, sizeDescriptor: UInt8) -> Int {
        let header = switch sizeDescriptor {
        case 5: 2
        case 6: 3
        case 7: 5
        default: 1
        }
        return header + size
    }

    /// Whether the other is this element, or is anywhere in its list.
    public func contains(_ other: DataElement) -> Bool {
        if self == other { return true }
        guard case .list(let elements) = value else { return false }
        return elements.contains { $0.contains(other) }
    }

    func contains(_ uuid: ServiceUUID) -> Bool { contains(DataElement(kind: .uuid, sizeDescriptor: 0, value: .uuid(uuid))) }
}

extension DataElement: Hashable {
    /// The size a value is written with is no part of it.
    public static func == (one: DataElement, other: DataElement) -> Bool { one.value == other.value }
    public func hash(into hasher: inout Hasher) { hasher.combine(value) }
}

extension DataElement: CustomStringConvertible {
    public var description: String {
        let bits = 8 << Int(min(sizeDescriptor, 4))
        return switch value {
        case .nothing: "nil"
        case .unsigned(let number): "uint\(bits)(\(number))"
        case .signed(let number): "int\(bits)(\(number))"
        case .uuid(let uuid): "uuid\(uuid.bytes.count * 8)(\(uuid.bytes.map(hexadecimal).joined(separator: " ")))"
        case .text(let text): "\(kind == .url ? "url" : "string")(\(text))"
        case .flag(let flag): "bool8(\(flag ? "TRUE" : "FALSE"))"
        case .wide(let bytes): "\(kind == .signed ? "int" : "uint")128(\(bytes.map(hexadecimal).joined(separator: " ")))"
        case .list(let elements): "{ \(elements.map(\.description).joined(separator: ", ")) }"
        }
    }
}
