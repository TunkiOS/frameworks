/// A four-character code as a number.
public func code(_ text: String) -> UInt32 { text.unicodeScalars.reduce(0) { $0 << 8 | ($1.value & 0xff) } }

/// The characters of a code, or the number itself if it has others.
public func text(of code: UInt32) -> String {
    let bytes = (0..<4).map { UInt8(truncatingIfNeeded: code >> (24 - 8 * $0)) }
    return bytes.allSatisfy { (32..<127).contains($0) } ? String(decoding: bytes, as: UTF8.self) : String(Int32(bitPattern: code))
}

/// What a function of the framework returns when it fails.
public struct AudioError: Error, Equatable, Sendable {
    public let status: Int32
    public init(_ status: Int32) { self.status = status }
    public init(_ code: String) { status = Int32(bitPattern: AudioToolboxPrivate.code(code)) }

    public static let parameter = AudioError(-50), memory = AudioError(-108), unimplemented = AudioError(-4)
    /// A format that nothing here reads, writes or converts.
    public static let format = AudioError("fmt?")
    public static let badSize = AudioError("!siz")
}
