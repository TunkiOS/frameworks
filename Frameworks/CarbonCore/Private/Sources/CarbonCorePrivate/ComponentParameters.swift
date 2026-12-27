// The parameters of a call to a component in 32-bit programs.

/// How the parameters lie in the block that a component gets, after the four bytes that say what is asked: as a Pascal call leaves them on
/// the stack, which is what the ProcInfo values of Components.h describe. The last one comes first, one of a single byte takes two, and the
/// instance follows them all, not counted in their size.
public enum ComponentParameters {

    /// Where the parameters start in the block.
    public static let start = 4

    /// The sizes of a function's parameters, from its ProcInfo: after four bits for the kind of call and two for the result, two bits
    /// for each, up to one that is 0.
    public static func sizes(procInfo: UInt32) -> [Int] {
        var sizes: [Int] = []
        var rest = procInfo >> 6
        while rest & 3 != 0 {
            sizes.append([0, 1, 2, 4][Int(rest & 3)])
            rest >>= 2
        }
        return sizes
    }

    /// Sizes for as many bytes, for a function that nothing is known of: all of four bytes, but for a short at the end.
    public static func sizes(byteCount: Int) -> [Int] { [Int](repeating: 4, count: byteCount / 4) + (byteCount % 4 >= 2 ? [2] : []) }

    private static func room(_ size: Int) -> Int { size == 1 ? 2 : size }

    /// The bytes of some parameters in a block. A single byte isn't signed, the others are.
    public static func bytes(_ values: [(value: Int, size: Int)]) -> [UInt8] {
        values.reversed().flatMap { value, size -> [UInt8] in
            switch size {
            case 1: [UInt8(truncatingIfNeeded: value), 0]
            case 2: withUnsafeBytes(of: Int16(truncatingIfNeeded: value)) { Array($0) }
            default: withUnsafeBytes(of: Int32(truncatingIfNeeded: value)) { Array($0) }
            }
        }
    }

    /// The parameters in a block, in their order. Sizes that don't fill the bytes aren't the block's, and it is read as if nothing were known.
    public static func values(_ bytes: UnsafeRawBufferPointer, sizes: [Int]) -> [Int] {
        let fits = sizes.reduce(0) { $0 + room($1) } == bytes.count
        var place = bytes.count
        return (fits ? sizes : self.sizes(byteCount: bytes.count)).map { size in
            place -= room(size)
            switch size {
            case 1: return Int(bytes[place])
            case 2: return Int(bytes.loadUnaligned(fromByteOffset: place, as: Int16.self))
            default: return Int(bytes.loadUnaligned(fromByteOffset: place, as: Int32.self))
            }
        }
    }
}
