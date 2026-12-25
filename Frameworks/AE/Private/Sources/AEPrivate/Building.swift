/// Where the values come from that the text for building a descriptor leaves open with `@`.
public protocol BuildArguments {
    /// The next argument as a whole descriptor.
    mutating func nextDescriptor() -> Descriptor?
    /// The next argument as a number of 32 bits.
    mutating func nextInt32() -> Int32
    /// The next argument as a number of 64 bits.
    mutating func nextInt64() -> Int64
    /// The next argument as a floating-point number.
    mutating func nextDouble() -> Double
    /// The next argument as text that ends with a zero byte.
    mutating func nextText() -> [UInt8]?
    /// The next two arguments, a length and where the bytes are, as those bytes.
    mutating func nextBytes() -> [UInt8]?
}

/// Arguments for text that leaves nothing open.
public struct NoBuildArguments: BuildArguments {
    /// No arguments.
    public init() {}
    /// No descriptor.
    public mutating func nextDescriptor() -> Descriptor? { nil }
    /// Zero.
    public mutating func nextInt32() -> Int32 { 0 }
    /// Zero.
    public mutating func nextInt64() -> Int64 { 0 }
    /// Zero.
    public mutating func nextDouble() -> Double { 0 }
    /// No text.
    public mutating func nextText() -> [UInt8]? { nil }
    /// No bytes.
    public mutating func nextBytes() -> [UInt8]? { nil }
}

/// Why text for building a descriptor could not be read, with the numbers the header gives the reasons.
public enum BuildErrorCode: UInt32, Sendable {
    /// More text follows a descriptor that is complete.
    case extraText = 3
    /// Hexadecimal digits don't come in pairs.
    case oddHex = 7
    /// Bytes in hexadecimal stand without a type.
    case uncoercedHex = 9
    /// No descriptor is where one is needed.
    case badDescriptor = 11
    /// What is in parentheses after a type is no data.
    case badData = 12
    /// A closing parenthesis is missing.
    case noCloseParen = 13
    /// A closing bracket is missing.
    case noCloseBracket = 14
    /// A closing brace is missing.
    case noCloseBrace = 15
    /// A keyword is missing.
    case noKey = 16
    /// The colon after a keyword is missing.
    case noColon = 17
    /// A list has a type other than a list's before it.
    case coercedList = 18
    /// Two `@` stand without a type.
    case uncoercedDoubleAt = 19
}

/// What stopped the building of a descriptor.
public struct BuildError: Error, Sendable, Equatable {
    /// What the functions answer: a syntax error, or the failure of a conversion.
    public var failure: Failure
    /// Why the text could not be read, or nothing for a failure that is no syntax error.
    public var code: BuildErrorCode?
    /// How many characters had been read.
    public var position: Int
}

/// Builds descriptors from text.
///
/// The text is a whole number, text in double quotes, a four-character code with or without single quotes, a
/// list in brackets, a record in braces as `keyword:value` pairs, a type before a record's brace, a type before
/// data in parentheses, or `@` for an argument. Data in parentheses is a number, which is converted to the
/// type; text or a code, whose bytes become the data as they are; bytes in hexadecimal between `$`; or `@`, which
/// takes an argument of the kind the type calls for. Text in parentheses is converted for the other types of
/// text.
// QUIRK: observed on macOS 27.0 through AEBuildDesc: a number is 16 bits wide when it lies within ±32767 and 32
// otherwise, and a larger one keeps its low 32 bits; a code is cut to four characters and filled with spaces;
// `()` is no value, and a number alone in parentheses is 32 bits wide; `@` after a type takes a number for the
// number types, text for text in bytes, and a length with a pointer for every other type; a later pair with a
// keyword a record has replaces the earlier one. Pinned by BuildingTests.
public struct Builder<Arguments: BuildArguments> {
    private let text: [UInt8]
    private var at = 0
    private var arguments: Arguments

    private init(_ text: [UInt8], _ arguments: Arguments) {
        self.text = text
        self.arguments = arguments
    }

    /// The descriptor that text describes.
    public static func descriptor(from text: [UInt8], arguments: inout Arguments) throws(BuildError) -> Descriptor {
        var builder = Builder(text, arguments)
        defer { arguments = builder.arguments }
        let result = try builder.descriptor()
        builder.skipSpace()
        guard builder.atEnd else { throw builder.error(.extraText) }
        return result
    }

    /// The parameters that text describes, as `keyword:value` pairs with no braces around them, and the
    /// keywords among them that `~` marks as ones a receiver may leave unread.
    public static func parameters(from text: [UInt8], arguments: inout Arguments) throws(BuildError) -> (fields: [Field], optional: [UInt32]) {
        var builder = Builder(text, arguments)
        defer { arguments = builder.arguments }
        var optional: [UInt32] = []
        let fields = try builder.fields(until: nil, optional: &optional)
        return (fields, optional)
    }

    private var atEnd: Bool { at >= text.count }
    private var next: UInt8? { atEnd ? nil : text[at] }

    private func error(_ code: BuildErrorCode) -> BuildError {
        BuildError(failure: .buildSyntax, code: code, position: at)
    }

    /// The error for a character that should not be where it is, which counts as read.
    private mutating func errorTaking(_ code: BuildErrorCode) -> BuildError {
        if !atEnd { at += 1 }
        return error(code)
    }

    private mutating func skipSpace() {
        while let byte = next, byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D { at += 1 }
    }

    private mutating func take(_ character: Character) -> Bool {
        guard next == character.asciiValue else { return false }
        at += 1
        return true
    }

    private static func isWordByte(_ byte: UInt8) -> Bool {
        byte > 0x20 && byte < 0x7F && !"()[]{}:,@$\"'~".utf8.contains(byte)
    }

    private var startsNumber: Bool {
        guard let byte = next else { return false }
        if byte >= 0x30, byte <= 0x39 { return true }
        return byte == 0x2D && at + 1 < text.count && text[at + 1] >= 0x30 && text[at + 1] <= 0x39
    }

    /// A whole number, kept to its low 32 bits.
    private mutating func number() -> Int32 {
        let isNegative = take("-")
        var value: UInt32 = 0
        while let byte = next, byte >= 0x30, byte <= 0x39 {
            value = value &* 10 &+ UInt32(byte - 0x30)
            at += 1
        }
        return Int32(bitPattern: isNegative ? 0 &- value : value)
    }

    /// Text after its opening quote: up to the closing one, a backslash giving the character after it.
    private mutating func string() throws(BuildError) -> [UInt8] {
        var bytes: [UInt8] = []
        while true {
            guard let byte = next else {
                at = text.count + 1
                throw error(.badDescriptor)
            }
            at += 1
            if byte == 0x22 { return bytes }
            if byte == 0x5C, let escaped = next {
                bytes.append(escaped)
                at += 1
            } else {
                bytes.append(byte)
            }
        }
    }

    /// A four-character code, in single quotes or as a bare word, or nothing where none starts.
    private mutating func code() -> UInt32? {
        var bytes: [UInt8] = []
        if take("'") {
            while let byte = next, byte != 0x27 {
                bytes.append(byte)
                at += 1
            }
            _ = take("'")
        } else {
            while let byte = next, Builder.isWordByte(byte) {
                bytes.append(byte)
                at += 1
            }
            guard !bytes.isEmpty else { return nil }
        }
        return fourCharCode(String(decoding: bytes, as: UTF8.self))
    }

    private mutating func hexadecimal() throws(BuildError) -> [UInt8] {
        var digits: [UInt8] = []
        while true {
            skipSpace()
            guard let byte = next else {
                at = text.count + 1
                throw error(.badData)
            }
            at += 1
            if byte == 0x24 { break }
            guard let digit = UInt8(String(UnicodeScalar(byte)), radix: 16) else { throw error(.badData) }
            digits.append(digit)
        }
        guard digits.count % 2 == 0 else { throw error(.oddHex) }
        return stride(from: 0, to: digits.count, by: 2).map { digits[$0] << 4 | digits[$0 + 1] }
    }

    private mutating func descriptor() throws(BuildError) -> Descriptor {
        skipSpace()
        if startsNumber {
            let value = number()
            return value >= -32767 && value <= 32767 ? .int16(Int16(value)) : .int32(value)
        }
        if take("\"") { return Descriptor(type: Code.text, bytes: try string()) }
        if take("[") { return try list() }
        if take("{") {
            var optional: [UInt32] = []
            return Descriptor(type: Code.record, content: .record(try fields(until: "}", optional: &optional)))
        }
        if take("@") {
            guard next != 0x40 else { throw error(.uncoercedDoubleAt) }
            guard let argument = arguments.nextDescriptor() else { throw error(.badDescriptor) }
            return argument
        }
        if take("$") {
            _ = try hexadecimal()
            throw error(.uncoercedHex)
        }
        if take("(") { return try data(as: nil) }
        guard let type = code() else { throw errorTaking(.badDescriptor) }
        skipSpace()
        if take("(") { return try data(as: type) }
        if take("{") {
            var optional: [UInt32] = []
            return Descriptor(type: type, content: .record(try fields(until: "}", optional: &optional)))
        }
        if next == 0x5B {
            guard type == Code.list else { throw errorTaking(.coercedList) }
            at += 1
            return try list()
        }
        return .code(type, as: Code.enumerated)
    }

    private mutating func list() throws(BuildError) -> Descriptor {
        var items: [Descriptor] = []
        skipSpace()
        if take("]") { return Descriptor(type: Code.list, content: .list(items)) }
        while true {
            items.append(try descriptor())
            skipSpace()
            if take("]") { return Descriptor(type: Code.list, content: .list(items)) }
            guard take(",") else { throw error(.noCloseBracket) }
        }
    }

    /// Pairs of a keyword and a value up to a closing character, or up to the end of the text when there is none.
    private mutating func fields(until close: Character?, optional: inout [UInt32]) throws(BuildError) -> [Field] {
        var fields: [Field] = []
        func isDone(_ builder: inout Builder) -> Bool {
            builder.skipSpace()
            if let close { return builder.take(close) }
            return builder.atEnd
        }
        if isDone(&self) { return fields }
        while true {
            skipSpace()
            let isOptional = take("~")
            guard next != 0x3A, !startsNumber, let key = code() else { throw errorTaking(.noKey) }
            skipSpace()
            guard take(":") else { throw errorTaking(.noColon) }
            let value = try descriptor()
            if let index = fields.firstIndex(where: { $0.key == key }) {
                fields[index].value = value
            } else {
                fields.append(Field(key: key, value: value))
            }
            if isOptional { optional.append(key) }
            if isDone(&self) { return fields }
            guard take(",") else { throw error(close == nil ? .extraText : .noCloseBrace) }
        }
    }

    /// What is in parentheses, as data of a type; with no type, as a number of 32 bits or no value.
    private mutating func data(as type: UInt32?) throws(BuildError) -> Descriptor {
        skipSpace()
        var result: Descriptor
        if take(")") {
            return type.map { Descriptor(type: $0, bytes: []) } ?? .null
        } else if startsNumber {
            let value = Descriptor.int32(number())
            guard let type else {
                result = value
                skipSpace()
                guard take(")") else { throw errorTaking(.noCloseParen) }
                return result
            }
            do {
                result = try value.coerced(to: type)
            } catch {
                throw BuildError(failure: .coercion, code: nil, position: at)
            }
        } else if take("\"") {
            let written = Descriptor(type: Code.text, bytes: try string())
            let textTypes = [Code.utf8Text, Code.unicodeText, Code.utf16External]
            if let type, textTypes.contains(type), let converted = try? written.coerced(to: type) {
                result = converted
            } else {
                result = Descriptor(type: type ?? Code.text, bytes: Flattening.data(of: written))
            }
        } else if take("$") {
            guard let type else { throw error(.uncoercedHex) }
            result = Descriptor(type: type, bytes: try hexadecimal())
        } else if take("@") {
            guard let type else { throw error(.badData) }
            if next == 0x40 { throw errorTaking(.badData) }
            result = try argument(as: type)
        } else if type != nil, let word = code() {
            result = Descriptor(type: type ?? Code.enumerated, bytes: memoryBytes(ofCode: word))
        } else {
            throw errorTaking(.badData)
        }
        skipSpace()
        guard take(")") else { throw errorTaking(.noCloseParen) }
        return result
    }

    private mutating func argument(as type: UInt32) throws(BuildError) -> Descriptor {
        func bytes<Value>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value, Array.init) }
        switch type {
        case Code.int32, Code.uint32, Code.type, Code.enumerated:
            return Descriptor(type: type, bytes: bytes(arguments.nextInt32().littleEndian))
        case Code.int16, Code.uint16:
            return Descriptor(type: type, bytes: bytes(Int16(truncatingIfNeeded: arguments.nextInt32()).littleEndian))
        case Code.boolean:
            return Descriptor(type: type, bytes: [arguments.nextInt32() != 0 ? 1 : 0])
        case Code.int64, Code.uint64:
            return Descriptor(type: type, bytes: bytes(arguments.nextInt64().littleEndian))
        case Code.double:
            return Descriptor(type: type, bytes: bytes(arguments.nextDouble().bitPattern.littleEndian))
        case Code.float:
            return Descriptor(type: type, bytes: bytes(Float(arguments.nextDouble()).bitPattern.littleEndian))
        case Code.text:
            guard let text = arguments.nextText() else { throw error(.badData) }
            return Descriptor(type: type, bytes: text)
        default:
            guard let data = arguments.nextBytes() else { throw error(.badData) }
            return (try? Flattening.descriptor(type: type, bytes: data)) ?? Descriptor(type: type, bytes: data)
        }
    }
}
