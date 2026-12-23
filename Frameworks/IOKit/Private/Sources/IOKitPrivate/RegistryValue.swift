/// A property of a registry entry, or a part of a matching dictionary.
@frozen public indirect enum RegistryValue: Equatable, Sendable {
    case string(String)
    case data([UInt8])
    case integer(Int64)
    case boolean(Bool)
    case array([RegistryValue])
    case dictionary([String: RegistryValue])

    public var string: String? { if case .string(let value) = self { value } else { nil } }
    public var integer: Int64? { if case .integer(let value) = self { value } else { nil } }
    public var dictionary: [String: RegistryValue]? { if case .dictionary(let value) = self { value } else { nil } }

    /// The value itself, or the members of an array.
    var alternatives: [RegistryValue] { if case .array(let members) = self { members } else { [self] } }

    /// The value as the plain bytes that a C program reads. A collection has none.
    ///
    /// QUIRK: a boolean is the text "Yes" or "No" with its terminator. Observed with IORegistryEntryGetProperty on the entry of a
    /// network interface, macOS 27.0; `plainBytes` in RegistryTests pins it.
    public var plainBytes: [UInt8]? {
        switch self {
        case .string(let text): Array(text.utf8) + [0]
        case .data(let bytes): bytes
        case .boolean(let flag): Array((flag ? "Yes" : "No").utf8) + [0]
        case .integer(let number):
            if let small = UInt32(exactly: number) { withUnsafeBytes(of: small.littleEndian) { Array($0) } }
            else { withUnsafeBytes(of: number.littleEndian) { Array($0) } }
        case .array, .dictionary: nil
        }
    }
}
