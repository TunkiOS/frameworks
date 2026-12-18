import ObjectiveC

// OSLogMessage collects, instead of a string, an os_log format string and
// the steps that write each argument into the log's argument buffer.
// Programs compile most of it into themselves; what is declared here with
// @usableFromInline is what that compiled code calls, so its names and
// types are the module's binary interface, and the buffer it builds must
// be the one that code expects.
//
// The buffer is two header bytes and a run of items. The first header byte
// sums the items up (0x01: one is private or sensitive; 0x02: one is a
// string, object or pointer, or is masked), the second counts them. An item
// is a descriptor byte (its kind in the high four bits, its privacy in the
// low four), the number of payload bytes, and the payload.

@usableFromInline
internal typealias StringStorageType = Any

@usableFromInline
internal typealias ObjectType = NSObject

@usableFromInline
internal typealias ByteBufferPointer = UnsafeMutablePointer<UInt8>

@usableFromInline
internal typealias ObjectStorage<T> = UnsafeMutablePointer<T>?

@usableFromInline
internal typealias ArgumentClosures = [(inout ByteBufferPointer, inout ObjectStorage<ObjectType?>, inout ObjectStorage<Any>) -> ()]

/// The most items one message holds; os_log reads no more.
public var maxOSLogArgumentCount: UInt8 {
    48
}

// MARK: The interpolation

/// Builds an `OSLogMessage` from a string interpolation: the literal
/// text, and each interpolated value with its formatting and privacy.
@frozen public struct OSLogInterpolation: StringInterpolationProtocol {
    @usableFromInline
    internal var formatString: String

    @usableFromInline
    internal var arguments: OSLogArguments

    /// An item's kind, the high four bits of its descriptor.
    @usableFromInline
    internal enum ArgumentType {
        case scalar, count, string, pointer, object, mask

        @usableFromInline
        internal var rawValue: UInt8 {
            [ArgumentType.scalar: 0, .count: 1, .string: 2, .pointer: 3, .object: 4, .mask: 7][self]!
        }
    }

    @usableFromInline
    internal var preamble: UInt8

    @usableFromInline
    internal var privateBitMask: UInt8 { 1 << 0 }

    @usableFromInline
    internal var nonScalarBitMask: UInt8 { 1 << 1 }

    @usableFromInline
    internal var argumentCount: UInt8

    @usableFromInline
    internal var totalBytesForSerializingArguments: Int

    @usableFromInline
    internal var stringArgumentCount: Int

    @usableFromInline
    internal var objectArgumentCount: Int

    /// An empty interpolation. The capacities are hints only.
    public init(literalCapacity: Int, interpolationCount: Int) {
        (formatString, arguments) = ("", OSLogArguments())
        (preamble, argumentCount) = (0, 0)
        (totalBytesForSerializingArguments, stringArgumentCount, objectArgumentCount) = (0, 0, 0)
    }

    /// Text printed as it is: os_log would read a lone % as a specifier.
    public mutating func appendLiteral(_ literal: String) {
        formatString.append(literal.percentEscapedString)
    }

    @usableFromInline
    internal func getArgumentHeader(privacy: OSLogPrivacy, type: ArgumentType) -> UInt8 {
        type.rawValue << 4 | privacy.argumentFlag
    }

    /// The summary byte once an item of this privacy and kind is added.
    @usableFromInline
    internal func getUpdatedPreamble(privacy: OSLogPrivacy, isScalar: Bool) -> UInt8 {
        let redacted = privacy.isAtleastPrivate ? privateBitMask : 0
        let indirect = isScalar && !privacy.hasMask ? 0 : nonScalarBitMask
        return preamble | redacted | indirect
    }

    /// The type of the literal segments.
    public typealias StringLiteralType = String
}

extension OSLogInterpolation.ArgumentType: Equatable, Hashable {}

extension String {
    @usableFromInline
    internal var percentEscapedString: String {
        split(separator: "%", omittingEmptySubsequences: false).joined(separator: "%%")
    }
}

// MARK: The message

    /// The message's text and arguments.
/// A log message written as a string interpolation. Its values are
/// formatted when the message is read, not when it is logged, and
/// private ones are redacted.
@frozen public struct OSLogMessage: ExpressibleByStringInterpolation, ExpressibleByStringLiteral {
    public let interpolation: OSLogInterpolation

    /// A message from an interpolated string.
    public init(stringInterpolation: OSLogInterpolation) {
        interpolation = stringInterpolation
    }

    /// A message from a string literal with no interpolations.
    public init(stringLiteral value: String) {
        var text = OSLogInterpolation(literalCapacity: value.utf8.count, interpolationCount: 0)
        text.appendLiteral(value)
        self.init(stringInterpolation: text)
    }

    /// The buffer's length: its header and every item.
    public var bufferSize: Int {
        2 + interpolation.totalBytesForSerializingArguments
    }

    /// The type of a literal of one character.
    public typealias ExtendedGraphemeClusterLiteralType = String

    /// The type that builds an interpolated message.
    public typealias StringInterpolation = OSLogInterpolation

    /// The type of a literal of one Unicode scalar.
    public typealias UnicodeScalarLiteralType = String
}

// MARK: Writing items

/// The steps that write the buffer's items, in order.
@usableFromInline
@frozen internal struct OSLogArguments {
    @usableFromInline
    internal var argumentClosures: ArgumentClosures

    @usableFromInline
    internal init() {
        argumentClosures = ArgumentClosures()
    }

    /// A descriptor or length byte.
    @usableFromInline
    internal mutating func append(_ header: UInt8) {
        appendRaw { header }
    }

    @usableFromInline
    internal mutating func append(_ value: @escaping () -> Double) {
        appendRaw(value)
    }

    @usableFromInline
    internal mutating func append<T: FixedWidthInteger>(_ value: @escaping () -> T) {
        appendRaw(value)
    }

    @usableFromInline
    internal mutating func append(_ value: @escaping () -> UnsafeRawPointer) {
        appendRaw(value)
    }

    /// An object, written as its address and kept alive with the buffer.
    @usableFromInline
    internal mutating func append(_ value: @escaping () -> ObjectType?) {
        argumentClosures.append { cursor, objects, _ in
            let object = value()
            cursor.put(object.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) })
            objects.retain(object)
        }
    }

    /// A string, written as the address of a NUL-terminated copy kept alive
    /// with the buffer.
    @usableFromInline
    internal mutating func append(_ value: @escaping () -> String) {
        argumentClosures.append { cursor, _, strings in
            serialize(value(), at: &cursor, using: &strings)
        }
    }

    /// A value whose bytes are its payload.
    private mutating func appendRaw<T>(_ value: @escaping () -> T) {
        argumentClosures.append { cursor, _, _ in cursor.put(value()) }
    }
}

extension UnsafeMutablePointer where Pointee == UInt8 {
    /// Stores a value's bytes here, unaligned, and moves past them.
    fileprivate mutating func put<T>(_ value: T) {
        let destination = UnsafeMutableRawPointer(self)
        let size = withUnsafeBytes(of: value) { source in
            destination.copyMemory(from: source.baseAddress!, byteCount: source.count)
            return source.count
        }
        self += size
    }
}

extension Optional {
    /// Puts a value in the next slot of a storage of slots, if there is one.
    fileprivate mutating func retain<T>(_ value: T) where Wrapped == UnsafeMutablePointer<T> {
        guard let slot = self else { return }
        slot.initialize(to: value)
        self = slot.successor()
    }
}

@usableFromInline
internal func getNullTerminatedUTF8Pointer(_ stringValue: String, using stringStorage: inout ObjectStorage<Any>) -> UnsafeRawPointer {
    let copy = CStringCopy(stringValue)
    stringStorage.retain(copy as Any)
    return UnsafeRawPointer(copy.start)
}

@usableFromInline
internal func serialize(_ stringValue: String, at bufferPosition: inout UnsafeMutablePointer<UInt8>, using stringStorage: inout ObjectStorage<Any>) {
    bufferPosition.put(getNullTerminatedUTF8Pointer(stringValue, using: &stringStorage))
}

/// A string's UTF-8 and a NUL, in memory owned by the instance.
private final class CStringCopy {
    let start: UnsafeMutableRawPointer

    init(_ string: String) {
        var utf8 = string.utf8CString
        start = .allocate(byteCount: utf8.count, alignment: 1)
        utf8.withUnsafeMutableBytes { start.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
    }

    deinit { start.deallocate() }
}

// MARK: Item headers

extension OSLogInterpolation {
    @usableFromInline
    internal mutating func addDoubleHeaders(_ privacy: OSLogPrivacy) {
        declare(.scalar, privacy, payload: MemoryLayout<Double>.size)
    }

    @usableFromInline
    internal mutating func addIntHeaders(_ privacy: OSLogPrivacy, _ byteCount: Int) {
        declare(.scalar, privacy, payload: byteCount)
    }

    @usableFromInline
    internal mutating func addNSObjectHeaders(_ privacy: OSLogPrivacy) {
        declare(.object, privacy, payload: MemoryLayout<UnsafeRawPointer>.size)
    }

    @usableFromInline
    internal mutating func addPointerHeaders(_ privacy: OSLogPrivacy) {
        declare(.pointer, privacy, payload: MemoryLayout<UnsafeRawPointer>.size)
    }

    @usableFromInline
    internal mutating func addStringHeaders(_ privacy: OSLogPrivacy) {
        declare(.string, privacy, payload: MemoryLayout<UnsafeRawPointer>.size)
    }

    /// Writes an item's descriptor and length, makes room for its payload,
    /// and folds it into the summary byte. The payload is the caller's.
    private mutating func declare(_ kind: ArgumentType, _ privacy: OSLogPrivacy, payload: Int) {
        for byte in [getArgumentHeader(privacy: privacy, type: kind), UInt8(payload)] {
            arguments.append(byte)
        }
        totalBytesForSerializingArguments += payload + 2
        preamble = getUpdatedPreamble(privacy: privacy, isScalar: kind == .scalar)
    }

    /// A "%.*" precision: a count item.
    @usableFromInline
    internal mutating func appendPrecisionArgument(_ count: @escaping () -> Int) {
        appendPrecisionAlignCount(count, ArgumentType.count.rawValue << 4)
    }

    /// A "%*" width: a scalar item.
    @usableFromInline
    internal mutating func appendAlignmentArgument(_ count: @escaping () -> Int) {
        appendPrecisionAlignCount(count, ArgumentType.scalar.rawValue << 4)
    }

    /// A C int item under the given descriptor.
    @usableFromInline
    internal mutating func appendPrecisionAlignCount(_ count: @escaping () -> Int, _ argumentHeader: UInt8) {
        let size = MemoryLayout<CInt>.size
        [argumentHeader, UInt8(size)].forEach { arguments.append($0) }
        arguments.append { CInt(count()) }
        totalBytesForSerializingArguments += 2 + size
        argumentCount += 1
    }

    /// The item ahead of a masked value that names the mask.
    @usableFromInline
    internal mutating func appendMaskArgument(_ privacy: OSLogPrivacy) {
        let name = privacy.maskValue
        [ArgumentType.mask.rawValue << 4, UInt8(MemoryLayout.size(ofValue: name))].forEach { arguments.append($0) }
        arguments.append { name }
        totalBytesForSerializingArguments += 2 + MemoryLayout.size(ofValue: name)
        argumentCount += 1
    }
}

// MARK: Specifiers

/// One printf-style conversion as os_log reads it:
/// %{attributes}flags*.*<length><conversion>.
private struct Conversion {
    var attributes: [String] = []
    var flags = ""
    var width = false
    var precision = false
    var length = ""
    var conversion: Character

    init(_ conversion: Character, _ privacy: OSLogPrivacy, tag: String? = nil, align: OSLogStringAlignment = .none) {
        self.conversion = conversion
        attributes = [tag, privacy.privacySpecifier].compactMap { $0 }
        if align.anchor == .start { flags.append("-") }
        width = align.minimumColumnWidth != nil
    }

    var text: String {
        var out = "%"
        if !attributes.isEmpty { out += "{\(attributes.joined(separator: ","))}" }
        out += flags
        if width { out += "*" }
        if precision { out += ".*" }
        return out + length + String(conversion)
    }
}

extension OSLogInterpolation {
    @usableFromInline
    internal func getNSObjectFormatSpecifier(_ privacy: OSLogPrivacy) -> String {
        Conversion("@", privacy).text
    }

    @usableFromInline
    internal func getPointerFormatSpecifier(_ format: OSLogPointerFormat, _ privacy: OSLogPrivacy) -> String {
        let decoders: [OSLogPointerFormat: String] = [
            .ipv6Address: "network:in6_addr", .timeval: "timeval", .timespec: "timespec",
            .uuid: "uuid_t", .sockaddr: "network:sockaddr",
        ]
        var spec = Conversion("P", privacy, tag: decoders[format])
        spec.precision = true
        return spec.text
    }

    @usableFromInline
    internal func getStringFormatSpecifier(_ align: OSLogStringAlignment, _ privacy: OSLogPrivacy) -> String {
        Conversion("s", privacy, align: align).text
    }

    @usableFromInline
    internal func getExtendedFormatSpecifier(_ format: OSLogInt32ExtendedFormat, _ privacy: OSLogPrivacy) -> String {
        Conversion("d", privacy, tag: format.tag).text
    }

    @usableFromInline
    internal func getInt32BoolFormat(_ format: OSLogBoolFormat) -> OSLogInt32ExtendedFormat {
        switch format {
        case .answer: return .answer
        case .truth: return .truth
        }
    }
}

extension OSLogIntegerFormatting {
    @usableFromInline
    internal func formatSpecifier<I: FixedWidthInteger>(for type: I.Type, align: OSLogStringAlignment, privacy: OSLogPrivacy) -> String {
        precondition(radix == 10 || !I.isSigned, "Signed integers must be formatted using .decimal")
        let conversion: Character
        switch (radix, I.isSigned) {
        case (10, true): conversion = "d"
        case (10, false): conversion = "u"
        case (8, _): conversion = "o"
        case (16, _): conversion = uppercase ? "X" : "x"
        default: fatalError("radix must be 10, 8 or 16")
        }
        var spec = Conversion(conversion, privacy, align: align)
        // printf signs a signed value itself; an unsigned one is never
        // negative, so its sign is plain text ahead of the specifier.
        let plainSign = explicitPositiveSign && !I.isSigned
        if explicitPositiveSign && I.isSigned { spec.flags.insert("+", at: spec.flags.startIndex) }
        spec.precision = minDigits != nil
        guard let length = Self.formatSpecifierLengthModifier(type) else {
            fatalError("Integer type has unknown byte length")
        }
        spec.length = length
        return (plainSign ? "+" : "") + _prefix + spec.text
    }

    /// printf's length modifier for an integer of this width; nil for a
    /// width C has no integer of.
    @usableFromInline
    internal static func formatSpecifierLengthModifier<I: FixedWidthInteger>(_ type: I.Type) -> String? {
        let isWord = type == Int.self || type == UInt.self
        return [8: "hh", 16: "h", 32: "", 64: isWord ? "l" : "ll"][I.bitWidth]
    }

    /// The literal radix marker written ahead of the number, when asked for.
    @usableFromInline
    internal var _prefix: String {
        includePrefix ? [2: "0b", 8: "0o", 16: "0x"][radix] ?? "" : ""
    }
}

extension OSLogFloatFormatting {
    @usableFromInline
    internal func formatSpecifier<I: FloatingPoint>(for type: I.Type, align: OSLogStringAlignment, privacy: OSLogPrivacy) -> String {
        let letter: Character = [Notation.fixed: "f", .exponential: "e", .hybrid: "g", .hex: "a"][notation]!
        var spec = Conversion(uppercase ? Character(letter.uppercased()) : letter, privacy, align: align)
        if explicitPositiveSign { spec.flags.insert("+", at: spec.flags.startIndex) }
        spec.precision = precision != nil
        guard let length = Self._formatStringLengthModifier(type) else {
            fatalError("Float type has unknown length")
        }
        spec.length = length
        return spec.text
    }

    /// printf's length modifier for a floating-point type: none for float
    /// and double, which variadic calls pass alike, L for long double.
    @usableFromInline
    internal static func _formatStringLengthModifier<I: FloatingPoint>(_ type: I.Type) -> String? {
        if type == Double.self || type == Float.self { return "" }
#if arch(x86_64) || arch(i386)
        if type == Float80.self { return "L" }
#endif
        return nil
    }
}

// MARK: Interpolations

extension OSLogInterpolation {
    /// Adds one interpolated value: its specifier (made from the
    /// interpolation as it stands), then the width, mask
    /// and precision items it needs, then the value's own item, whose
    /// header `header` adds and whose payload `payload` writes. Past the
    /// item limit nothing is added.
    private mutating func add(_ specifier: (OSLogInterpolation) -> String, width: (() -> Int)? = nil,
                              privacy: OSLogPrivacy, precision: (() -> Int)? = nil,
                              header: (inout OSLogInterpolation) -> Void, payload: (inout OSLogArguments) -> Void) {
        guard argumentCount < maxOSLogArgumentCount else { return }
        let text = specifier(self)
        formatString.append(text)
        width.map { appendAlignmentArgument($0) }
        if privacy.hasMask { appendMaskArgument(privacy) }
        precision.map { appendPrecisionArgument($0) }
        header(&self)
        payload(&arguments)
        argumentCount += 1
    }

    @usableFromInline
    internal mutating func appendInteger<T: FixedWidthInteger>(_ number: @escaping () -> T, format: OSLogIntegerFormatting,
                                                               align: OSLogStringAlignment, privacy: OSLogPrivacy) {
        add({ _ in format.formatSpecifier(for: T.self, align: align, privacy: privacy) }, width: align.minimumColumnWidth,
            privacy: privacy, precision: format.minDigits,
            header: { $0.addIntHeaders(privacy, MemoryLayout<T>.size) }, payload: { $0.append(number) })
    }

    /// Adds an `Int`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds an `Int8`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int8, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds an `Int16`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int16, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds an `Int32`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int32, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds an `Int64`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int64, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds a `UInt`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> UInt, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds a `UInt8`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> UInt8, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds a `UInt16`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> UInt16, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds a `UInt32`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> UInt32, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// Adds a `UInt64`, written as `format` says, padded as `align` says,
    /// and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> UInt64, format: OSLogIntegerFormatting = .decimal,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        appendInteger(number, format: format, align: align, privacy: privacy)
    }

    /// A float, passed as a double, as C's variadic calls pass it.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Float, format: OSLogFloatFormatting = .fixed,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        let widened = { Double(number()) }
        appendInterpolation(widened(), format: format, align: align, privacy: privacy)
    }

    /// Adds a `Double`, written as `format` says, padded as `align`
    /// says, and shown according to `privacy`.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Double, format: OSLogFloatFormatting = .fixed,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        add({ _ in format.formatSpecifier(for: Double.self, align: align, privacy: privacy) }, width: align.minimumColumnWidth,
            privacy: privacy, precision: format.precision,
            header: { $0.addDoubleHeaders(privacy) }, payload: { $0.append(number) })
    }

    /// Adds an `Int32` that `format` says how to interpret, such as an
    /// address, a date or an error code.
    public mutating func appendInterpolation(_ number: @autoclosure @escaping () -> Int32, format: OSLogInt32ExtendedFormat,
                                             privacy: OSLogPrivacy = .auto) {
        add({ $0.getExtendedFormatSpecifier(format, privacy) }, privacy: privacy,
            header: { $0.addIntHeaders(privacy, MemoryLayout<Int32>.size) }, payload: { $0.append(number) })
    }

    /// A Bool, as the C int 1 or 0 under its decoder.
    public mutating func appendInterpolation(_ boolean: @autoclosure @escaping () -> Bool, format: OSLogBoolFormat = .truth,
                                             privacy: OSLogPrivacy = .auto) {
        let asInt: () -> Int32 = { boolean() ? 1 : 0 }
        appendInterpolation(asInt(), format: getInt32BoolFormat(format), privacy: privacy)
    }

    /// Adds a string, padded as `align` says, and shown according to
    /// `privacy`.
    public mutating func appendInterpolation(_ argumentString: @autoclosure @escaping () -> String,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        let before = argumentCount
        add({ $0.getStringFormatSpecifier(align, privacy) }, width: align.minimumColumnWidth, privacy: privacy,
            header: { $0.addStringHeaders(privacy) }, payload: { $0.append(argumentString) })
        if argumentCount != before { stringArgumentCount += 1 }
    }

    /// Anything with a description, logged as that string.
    @_disfavoredOverload
    public mutating func appendInterpolation<T: CustomStringConvertible>(_ value: @autoclosure @escaping () -> T,
                                                                         align: OSLogStringAlignment = .none,
                                                                         privacy: OSLogPrivacy = .auto) {
        let text = { value().description }
        appendInterpolation(text(), align: align, privacy: privacy)
    }

    /// A metatype, logged as its unqualified name.
    public mutating func appendInterpolation(_ value: @autoclosure @escaping () -> any Any.Type,
                                             align: OSLogStringAlignment = .none, privacy: OSLogPrivacy = .auto) {
        let name = { _typeName(value(), qualified: false) }
        appendInterpolation(name(), align: align, privacy: privacy)
    }

    /// Adds an object, shown as its description according to `privacy`.
    public mutating func appendInterpolation(_ argumentObject: @autoclosure @escaping () -> NSObject, privacy: OSLogPrivacy = .auto) {
        let before = argumentCount
        add({ $0.getNSObjectFormatSpecifier(privacy) }, privacy: privacy,
            header: { $0.addNSObjectHeaders(privacy) }, payload: { $0.append { Optional(argumentObject()) } })
        if argumentCount != before { objectArgumentCount += 1 }
    }

    /// Adds the bytes of a buffer, shown as `format` says and according
    /// to `privacy`.
    public mutating func appendInterpolation(_ pointer: @autoclosure @escaping () -> UnsafeRawBufferPointer,
                                             format: OSLogPointerFormat = .none, privacy: OSLogPrivacy = .auto) {
        let start = { pointer().baseAddress! }
        let count = { pointer().count }
        appendInterpolation(start(), bytes: count(), format: format, privacy: privacy)
    }

    /// The bytes at an address, shown with a decoder: a pointer item after
    /// the count of bytes.
    public mutating func appendInterpolation(_ pointer: @autoclosure @escaping () -> UnsafeRawPointer,
                                             bytes: @autoclosure @escaping () -> Int,
                                             format: OSLogPointerFormat = .none, privacy: OSLogPrivacy = .auto) {
        add({ $0.getPointerFormatSpecifier(format, privacy) }, privacy: privacy, precision: bytes,
            header: { $0.addPointerHeaders(privacy) }, payload: { $0.append(pointer) })
    }
}

// MARK: Writing a message

extension OSLogMessage {
    /// Builds the buffer, passes it with the format string (or the one
    /// given) to `body`, then lets go of the strings and objects the items
    /// kept alive.
    internal func withBuffer<R>(formatString: String? = nil,
                                _ body: (UnsafePointer<CChar>, UnsafeMutablePointer<UInt8>, UInt32) throws -> R) rethrows -> R {
        let message = interpolation
        let length = bufferSize
        let bytes = UnsafeMutablePointer<UInt8>.allocate(capacity: length)
        let kept = KeptValues(objects: message.objectArgumentCount, strings: message.stringArgumentCount)
        defer {
            kept.release()
            bytes.deallocate()
        }
        var cursor = bytes
        cursor.put(message.preamble)
        cursor.put(message.argumentCount)
        var objects = kept.objects, strings = kept.strings
        message.arguments.argumentClosures.forEach { $0(&cursor, &objects, &strings) }
        kept.objectsEnd = objects
        kept.stringsEnd = strings
        return try (formatString ?? message.formatString).withCString { try body($0, bytes, UInt32(length)) }
    }
}

/// The slots that keep a message's strings and objects alive while its
/// buffer is in use.
private final class KeptValues {
    let objects: ObjectStorage<ObjectType?>
    let strings: ObjectStorage<Any>
    var objectsEnd: ObjectStorage<ObjectType?>
    var stringsEnd: ObjectStorage<Any>

    init(objects objectCount: Int, strings stringCount: Int) {
        objects = objectCount > 0 ? .allocate(capacity: objectCount) : nil
        strings = stringCount > 0 ? .allocate(capacity: stringCount) : nil
        objectsEnd = objects
        stringsEnd = strings
    }

    func release() {
        Self.empty(objects, upTo: objectsEnd)
        Self.empty(strings, upTo: stringsEnd)
    }

    private static func empty<T>(_ start: ObjectStorage<T>, upTo end: ObjectStorage<T>) {
        guard let start else { return }
        start.deinitialize(count: end.map { $0 - start } ?? 0)
        start.deallocate()
    }
}

/// Hands a message's format string and buffer to `assertion`, for tests.
public func _checkFormatStringAndBuffer(_ message: OSLogMessage, with assertion: (String, UnsafeBufferPointer<UInt8>) -> Void) {
    message.withBuffer { _, start, length in
        assertion(message.interpolation.formatString, UnsafeBufferPointer(start: start, count: Int(length)))
    }
}
