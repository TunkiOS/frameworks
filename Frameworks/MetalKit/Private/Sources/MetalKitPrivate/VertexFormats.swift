/// Pairs Metal's vertex formats with Model I/O's, by their raw values.
///
/// A Model I/O format says what its elements are in its high half and how many there are in its low half. Metal numbers its
/// formats one after another.
public enum VertexFormats {
    /// The value both libraries give a format that is none.
    public static let invalid: UInt = 0

    /// Set in a Model I/O format whose elements are 10 or 2 bits wide.
    private static let packed: UInt = 0x1000

    /// Model I/O's element kinds, each with Metal's format of one element and its first format of several.
    private static let kinds: [(element: UInt, one: UInt, two: UInt)] = [
        (0x1, 45, 1), (0x2, 46, 4), (0x3, 47, 7), (0x4, 48, 10),        // 8 bits: unsigned, signed, and both normalized
        (0x5, 49, 13), (0x6, 50, 16), (0x7, 51, 19), (0x8, 52, 22),     // 16 bits, in the same order
        (0x9, 36, 37), (0xA, 32, 33),                                   // 32 bits: unsigned, signed
        (0xB, 53, 25), (0xC, 28, 29),                                   // half and float
    ]

    private static let pairs: [(modelIO: UInt, metal: UInt)] = kinds.flatMap { kind in
        (1...4).map { count in (kind.element << 16 | count, count == 1 ? kind.one : kind.two + count - 2) }
    } + [(0xA << 16 | packed | 4, 40), (0x9 << 16 | packed | 4, 41)]

    private static let toMetal = Dictionary(uniqueKeysWithValues: pairs.map { ($0.modelIO, $0.metal) })
    private static let toModelIO = Dictionary(uniqueKeysWithValues: pairs.map { ($0.metal, $0.modelIO) })

    /// Metal's format for one of Model I/O's, or `invalid`.
    public static func metal(modelIO format: UInt) -> UInt { toMetal[format] ?? invalid }

    /// Model I/O's format for one of Metal's, or `invalid`: it has none for blue-first colors and packed floats.
    public static func modelIO(metal format: UInt) -> UInt { toModelIO[format] ?? invalid }
}
