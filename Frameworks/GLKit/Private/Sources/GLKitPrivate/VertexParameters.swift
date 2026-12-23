/// What OpenGL is told of a vertex attribute, by the raw value of a Model I/O vertex format.
public struct VertexParameters: Equatable {
    public var type: UInt32
    public var size: Int32
    public var isNormalized: Bool

    /// Nothing, for a format that OpenGL doesn't have.
    public init(modelIO format: UInt) {
        // The number of components is in the lowest bits. Those above say what a component is.
        let count = format & 0xF, kind = format >> 16, isPacked = format & 0xFFF0 == 0x1000, isPlain = format & 0xFFF0 == 0
        let types: [UInt: (type: UInt32, isNormalized: Bool)] = [
            1: (0x1401, false), 2: (0x1400, false), 3: (0x1401, true), 4: (0x1400, true),    // bytes
            5: (0x1403, false), 6: (0x1402, false), 7: (0x1403, true), 8: (0x1402, true),    // shorts
            9: (0x1405, false), 10: (0x1404, false),                                         // ints
            11: (0x140B, false), 12: (0x1406, false)]                                        // half and float
        self.init(type: 0, size: 0, isNormalized: false)
        if isPacked {
            // 10 bits for each of three components and 2 for the last.
            guard count == 4, kind == 9 || kind == 10 else { return }
            self.init(type: kind == 9 ? 0x8368 : 0x8D9F, size: 4, isNormalized: true)
        } else if isPlain, (1...4).contains(count), let found = types[kind] {
            self.init(type: found.type, size: Int32(count), isNormalized: found.isNormalized)
        }
    }

    init(type: UInt32, size: Int32, isNormalized: Bool) {
        (self.type, self.size, self.isNormalized) = (type, size, isNormalized)
    }
}
