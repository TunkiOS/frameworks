/// A number read out of a descriptor.
enum Number: Equatable {
    case signed(Int64)
    case unsigned(UInt64)
    case real(Double)
}

private struct IntegerType {
    let size: Int
    let isSigned: Bool
}

private let integerTypes: [UInt32: IntegerType] = [
    Code.int16: IntegerType(size: 2, isSigned: true), Code.int32: IntegerType(size: 4, isSigned: true),
    Code.int64: IntegerType(size: 8, isSigned: true), Code.uint16: IntegerType(size: 2, isSigned: false),
    Code.uint32: IntegerType(size: 4, isSigned: false), Code.uint64: IntegerType(size: 8, isSigned: false),
]

private let textTypes: Set<UInt32> = [Code.text, Code.utf8Text, Code.unicodeText, Code.utf16External]
private let codeTypes: Set<UInt32> = [Code.type, Code.enumerated]

private func littleEndianValue(_ bytes: [UInt8]) -> UInt64 {
    bytes.reversed().reduce(0) { $0 << 8 | UInt64($1) }
}

private func littleEndianBytes(_ value: UInt64, count: Int) -> [UInt8] {
    (0..<count).map { UInt8(truncatingIfNeeded: value >> (8 * UInt64($0))) }
}

extension Descriptor {
    /// The number in a descriptor of a number type whose data has that type's size.
    var number: Number? {
        guard case .data(let bytes) = content else { return nil }
        if let integer = integerTypes[type] {
            guard bytes.count == integer.size else { return nil }
            let raw = littleEndianValue(bytes)
            guard integer.isSigned else { return .unsigned(raw) }
            let shift = UInt64(64 - 8 * integer.size)
            return .signed(Int64(bitPattern: raw << shift) >> Int64(shift))
        }
        if type == Code.float, bytes.count == 4 { return .real(Double(Float(bitPattern: UInt32(littleEndianValue(bytes))))) }
        if type == Code.double, bytes.count == 8 { return .real(Double(bitPattern: littleEndianValue(bytes))) }
        return nil
    }

    /// The whole number in a descriptor of a whole-number type that fits 64 signed bits.
    public var int64Value: Int64? {
        switch number {
        case .signed(let value): value
        case .unsigned(let value): Int64(exactly: value)
        case .real, nil: nil
        }
    }

    /// Truth in a descriptor that is a boolean, or the type for true or for false.
    var truth: Bool? {
        if type == Code.true { return true }
        if type == Code.false { return false }
        guard type == Code.boolean, case .data(let bytes) = content, bytes.count == 1 else { return nil }
        return bytes[0] != 0
    }

    /// The text in a descriptor of a text type.
    public var string: String? {
        guard case .data(let bytes) = content else { return nil }
        switch type {
        case Code.text, Code.utf8Text:
            return String(decoding: bytes, as: UTF8.self)
        case Code.unicodeText:
            guard bytes.count % 2 == 0 else { return nil }
            return String(decoding: stride(from: 0, to: bytes.count, by: 2).map { UInt16(bytes[$0]) | UInt16(bytes[$0 + 1]) << 8 }, as: UTF16.self)
        case Code.utf16External:
            guard bytes.count % 2 == 0 else { return nil }
            var units = stride(from: 0, to: bytes.count, by: 2).map { UInt16(bytes[$0]) << 8 | UInt16(bytes[$0 + 1]) }
            if units.first == 0xFFFE {
                units = units.dropFirst().map(\.byteSwapped)
            } else if units.first == 0xFEFF {
                units.removeFirst()
            }
            return String(decoding: units, as: UTF16.self)
        default:
            return nil
        }
    }

    private static func text(_ string: String, as type: UInt32) -> Descriptor {
        switch type {
        case Code.unicodeText:
            return Descriptor(type: type, bytes: string.utf16.flatMap { [UInt8(truncatingIfNeeded: $0), UInt8(truncatingIfNeeded: $0 >> 8)] })
        case Code.utf16External:
            return Descriptor(type: type, bytes: [0xFE, 0xFF] + string.utf16.flatMap { [UInt8(truncatingIfNeeded: $0 >> 8), UInt8(truncatingIfNeeded: $0)] })
        default:
            return Descriptor(type: type, bytes: Array(string.utf8))
        }
    }

    /// The same value as another type, by the conversions that need no handler.
    ///
    /// The wildcard and a descriptor's own type give the descriptor itself. Anything but a list becomes a list
    /// of itself, and a list of one item is that item for the purpose of converting it. A record takes any type
    /// and stays a record; an event gives its parameters as a record. Among data: whole numbers to each other
    /// where the value fits, to and from floating point, to text and to a boolean for 0 and 1; text in bytes to
    /// numbers, booleans and four-character codes; text between its encodings; booleans to whole numbers, text
    /// and the codes for true and false; and a code to its four characters.
    // QUIRK: the particulars are the system's on macOS 27.0, each seen through AECoercePtr or AECoerceDesc: a
    // fraction goes to the nearest whole number and a half to the even one; text that is a number too large for
    // the type gives the type's lowest value; only text in bytes, not UTF-8 or UTF-16 text, is read as a number;
    // a whole number other than 0 and 1 is no boolean; a type code is no enumerator and the reverse; a boolean is
    // no floating-point number. Pinned by CoercionTests.
    public func coerced(to target: UInt32) throws(Failure) -> Descriptor {
        if target == Code.wildcard || target == type { return self }
        switch content {
        case .list(let items):
            if target == Code.record { throw .coercion }
            guard items.count == 1 else { throw .coercion }
            return try items[0].coerced(to: target)
        case .record(let fields):
            if target == Code.list { return Descriptor(type: Code.list, content: .list([self])) }
            if target == Code.appleEvent { return Descriptor(type: target, content: .event(attributes: [], parameters: fields)) }
            return Descriptor(type: target, content: .record(fields))
        case .event(_, let parameters):
            if target == Code.list { return Descriptor(type: Code.list, content: .list([self])) }
            if target == Code.record { return Descriptor(type: Code.record, content: .record(parameters)) }
            throw .coercion
        case .data(let bytes):
            if target == Code.list { return Descriptor(type: Code.list, content: .list([self])) }
            return try Descriptor.coerce(self, bytes: bytes, to: target)
        }
    }

    private static func coerce(_ source: Descriptor, bytes: [UInt8], to target: UInt32) throws(Failure) -> Descriptor {
        if let truth = source.truth {
            switch target {
            case Code.boolean: return Descriptor(type: target, bytes: [truth ? 1 : 0])
            case Code.true: if truth { return Descriptor(type: target, bytes: []) }
            case Code.false: if !truth { return Descriptor(type: target, bytes: []) }
            case Code.enumerated: return .code(truth ? Code.true : Code.false, as: target)
            case _ where textTypes.contains(target): return text(truth ? "true" : "false", as: target)
            case _ where integerTypes[target] != nil: return try number(.signed(truth ? 1 : 0), as: target)
            default: break
            }
            throw .coercion
        }
        if let value = source.number {
            if target == Code.boolean {
                switch value {
                case .signed(0), .unsigned(0): return Descriptor(type: target, bytes: [0])
                case .signed(1), .unsigned(1): return Descriptor(type: target, bytes: [1])
                default: throw .coercion
                }
            }
            if textTypes.contains(target) { return text(decimal(value, isSingle: source.type == Code.float), as: target) }
            return try number(value, as: target)
        }
        if source.type == Code.text {
            let string = String(decoding: bytes, as: UTF8.self)
            if target == Code.boolean {
                switch string.lowercased() {
                case "true", "yes": return Descriptor(type: target, bytes: [1])
                case "false", "no": return Descriptor(type: target, bytes: [0])
                default: throw .coercion
                }
            }
            if codeTypes.contains(target) {
                guard bytes.count == 4 else { throw .coercion }
                return Descriptor(type: target, bytes: bytes.reversed())
            }
            if integerTypes[target] != nil || target == Code.float || target == Code.double {
                return try number(fromText: string, as: target)
            }
        }
        if textTypes.contains(source.type), textTypes.contains(target) {
            guard let string = source.string else { throw .coercion }
            return text(string, as: target)
        }
        if codeTypes.contains(source.type), bytes.count == 4, textTypes.contains(target) {
            return text(String(decoding: bytes.reversed(), as: UTF8.self), as: target)
        }
        throw .coercion
    }

    private static func number(_ value: Number, as target: UInt32) throws(Failure) -> Descriptor {
        if target == Code.double {
            return Descriptor(type: target, bytes: littleEndianBytes(real(value).bitPattern, count: 8))
        }
        if target == Code.float {
            return Descriptor(type: target, bytes: littleEndianBytes(UInt64(Float(real(value)).bitPattern), count: 4))
        }
        guard let integer = integerTypes[target] else { throw .coercion }
        let bits = 8 * integer.size
        switch value {
        case .signed(let whole):
            return try integerDescriptor(whole, bits: bits, isSigned: integer.isSigned, as: target)
        case .unsigned(let whole):
            if integer.isSigned {
                guard let signed = Int64(exactly: whole) else { throw .coercion }
                return try integerDescriptor(signed, bits: bits, isSigned: true, as: target)
            }
            guard bits == 64 || whole < 1 << UInt64(bits) else { throw .coercion }
            return Descriptor(type: target, bytes: littleEndianBytes(whole, count: integer.size))
        case .real(let fraction):
            let rounded = fraction.rounded(.toNearestOrEven)
            guard rounded.isFinite, rounded >= -9.2e18, rounded <= 9.2e18 else { throw .coercion }
            return try integerDescriptor(Int64(rounded), bits: bits, isSigned: integer.isSigned, as: target)
        }
    }

    private static func integerDescriptor(_ whole: Int64, bits: Int, isSigned: Bool, as target: UInt32) throws(Failure) -> Descriptor {
        if isSigned {
            if bits < 64 {
                let bound = Int64(1) << Int64(bits - 1)
                guard whole >= -bound, whole < bound else { throw .coercion }
            }
        } else {
            guard whole >= 0, bits == 64 || whole < Int64(1) << Int64(bits) else { throw .coercion }
        }
        return Descriptor(type: target, bytes: littleEndianBytes(UInt64(bitPattern: whole), count: bits / 8))
    }

    private static func real(_ value: Number) -> Double {
        switch value {
        case .signed(let whole): Double(whole)
        case .unsigned(let whole): Double(whole)
        case .real(let fraction): fraction
        }
    }

    /// A number as text: a whole number in digits, a fraction with the fewest digits that give it back.
    private static func decimal(_ value: Number, isSingle: Bool) -> String {
        switch value {
        case .signed(let whole): return String(whole)
        case .unsigned(let whole): return String(whole)
        case .real(let fraction):
            if fraction == fraction.rounded(), abs(fraction) < 1e15 { return String(Int64(fraction)) }
            let shortest = isSingle ? "\(Float(fraction))" : "\(fraction)"
            guard let mark = shortest.firstIndex(of: "e"), shortest[mark...].hasPrefix("e-") else { return shortest }
            // A small fraction is written out in full, with the digits of its shortest form.
            let digits = shortest[..<mark].filter(\.isNumber)
            let zeros = (Int(shortest[mark...].dropFirst(2)) ?? 1) - 1
            return (fraction < 0 ? "-" : "") + "0." + String(repeating: "0", count: zeros) + digits
        }
    }

    private static func number(fromText string: String, as target: UInt32) throws(Failure) -> Descriptor {
        let trimmed = string.drop(while: { $0 == " " })
        let allowed = trimmed.allSatisfy { $0.isNumber && $0.isASCII || "+-.eE".contains($0) }
        guard allowed, let fraction = trimmed.isEmpty ? 0 : Double(String(trimmed)) else { throw .coercion }
        if target == Code.double || target == Code.float { return try number(.real(fraction), as: target) }
        guard let integer = integerTypes[target] else { throw .coercion }
        if let fits = try? number(.real(fraction), as: target) { return fits }
        // Out of the type's reach: the lowest value of a signed type, and no value of an unsigned one.
        guard integer.isSigned, fraction.isFinite else { throw .coercion }
        let lowest = integer.size == 8 ? Int64.min : -(Int64(1) << Int64(8 * integer.size - 1))
        return Descriptor(type: target, bytes: littleEndianBytes(UInt64(bitPattern: lowest), count: integer.size))
    }
}
