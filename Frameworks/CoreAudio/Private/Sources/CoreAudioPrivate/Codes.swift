/// Four characters in a number, the way audio hardware names properties, classes and errors.
public struct FourCharacterCode: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init(stringLiteral text: StaticString) {
        precondition(text.utf8CodeUnitCount == 4, "A code has four characters.")
        rawValue = text.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
    }
}

/// What a call to the audio hardware can go wrong with.
public enum HardwareError: Error, Equatable, Sendable {
    case unknownProperty, badSize, illegalOperation, badObject, badDevice, badStream, notRunning, unsupportedOperation, unsupportedFormat

    public var code: FourCharacterCode {
        switch self {
        case .unknownProperty: return "who?"
        case .badSize: return "!siz"
        case .illegalOperation: return "nope"
        case .badObject: return "!obj"
        case .badDevice: return "!dev"
        case .badStream: return "!str"
        case .notRunning: return "stop"
        case .unsupportedOperation: return "unop"
        case .unsupportedFormat: return "!dat"
        }
    }
    /// The error as the C functions return it.
    public var status: Int32 { Int32(bitPattern: code.rawValue) }
}
