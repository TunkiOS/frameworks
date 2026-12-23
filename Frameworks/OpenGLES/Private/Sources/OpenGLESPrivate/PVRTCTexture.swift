/// A picture in PVRTC, the format of iOS's older GPUs, which most others can't sample. It is as the Khronos Data Format
/// Specification describes it: blocks of 64 bits in Morton order, of which each has two colors and a weight for each pixel.
/// The colors are blended between the centers of the blocks around a pixel, and then with each other by the weight.
public struct PVRTCTexture {
    /// How a pixel's color is made of the two.
    private struct Weight {
        /// How much of the second color there is, in eighths.
        var eighths = 0
        /// Whether the pixel can't be seen.
        var isClear = false
    }

    private struct Block {
        var weights: UInt32
        var colors: UInt32
        /// The two colors, with 5 bits for red, green and blue, and 4 for alpha.
        var first: SIMD4<Int32>
        var second: SIMD4<Int32>

        init(weights: UInt32, colors: UInt32) {
            self.weights = weights
            self.colors = colors
            func field(_ shift: UInt32, _ bits: UInt32) -> Int32 { Int32((colors >> shift) & ((1 << bits) - 1)) }
            // A field with fewer bits is filled up with its own upper ones.
            func widened(_ value: Int32, from bits: Int32) -> Int32 { (value << (5 - bits)) | (value >> (2 * bits - 5)) }
            if colors & 0x8000 != 0 {
                first = SIMD4(field(10, 5), field(5, 5), widened(field(1, 4), from: 4), 15)
            } else {
                first = SIMD4(widened(field(8, 4), from: 4), widened(field(4, 4), from: 4), widened(field(1, 3), from: 3), field(12, 3) << 1)
            }
            if colors & 0x8000_0000 != 0 {
                second = SIMD4(field(26, 5), field(21, 5), field(16, 5), 15)
            } else {
                second = SIMD4(widened(field(24, 4), from: 4), widened(field(20, 4), from: 4), widened(field(16, 4), from: 4), field(28, 3) << 1)
            }
        }

        /// Whether the weights are of the other kind: with clear pixels, or with half of them left out.
        var isSpecial: Bool { colors & 1 != 0 }
    }

    private let blocks: [Block]
    private let columns: Int, rows: Int
    private let blockWidth: Int
    private static let blockHeight = 4

    /// Reads a level of a texture, or returns nil if its sides aren't powers of two or bytes are missing.
    public init?(_ bytes: UnsafeRawBufferPointer, width: Int, height: Int, bitsPerPixel: Int) {
        guard width > 0, height > 0, width & (width - 1) == 0, height & (height - 1) == 0, bitsPerPixel == 2 || bitsPerPixel == 4 else { return nil }
        blockWidth = bitsPerPixel == 2 ? 8 : 4
        // Smaller levels have two blocks each way all the same.
        let columns = max(width / blockWidth, 2), rows = max(height / Self.blockHeight, 2)
        guard bytes.count >= columns * rows * 8 else { return nil }
        (self.columns, self.rows) = (columns, rows)
        blocks = (0..<columns * rows).map { place in
            let offset = Self.index(column: place % columns, row: place / columns, columns: columns, rows: rows) * 8
            return Block(weights: UInt32(littleEndian: bytes.loadUnaligned(fromByteOffset: offset, as: UInt32.self)),
                         colors: UInt32(littleEndian: bytes.loadUnaligned(fromByteOffset: offset + 4, as: UInt32.self)))
        }
    }

    /// Where a block is stored: the bits of its row and column take turns, the row's first, and the rest of the longer side follow.
    static func index(column: Int, row: Int, columns: Int, rows: Int) -> Int {
        var index = 0, bit = 0
        while 1 << bit < min(columns, rows) {
            index |= (row >> bit & 1) << (2 * bit) | (column >> bit & 1) << (2 * bit + 1)
            bit += 1
        }
        return index | ((columns > rows ? column : row) >> bit) << (2 * bit)
    }

    private func block(_ column: Int, _ row: Int) -> Block { blocks[(row & (rows - 1)) * columns + (column & (columns - 1))] }

    /// The weight that is stored for a pixel of a block with two bits for each.
    private static let plain: [Int] = [0, 3, 5, 8]

    private func weight(x: Int, y: Int) -> Weight {
        let block = block(x >> (blockWidth == 8 ? 3 : 2), y >> 2)
        let inside = (x: x & (blockWidth - 1), y: y & 3)
        if blockWidth == 4 {
            let value = Int(block.weights >> UInt32(2 * (inside.y * 4 + inside.x)) & 3)
            guard block.isSpecial else { return Weight(eighths: Self.plain[value]) }
            return Weight(eighths: [0, 4, 4, 8][value], isClear: value == 2)
        }
        if !block.isSpecial { return Weight(eighths: block.weights >> UInt32(inside.y * 8 + inside.x) & 1 != 0 ? 8 : 0) }
        // Every other pixel has a weight, as on a chessboard, and the rest are between those around them.
        if (inside.x + inside.y) & 1 == 0 { return Weight(eighths: Self.plain[Self.stored(block.weights, inside.x, inside.y)]) }
        func around(_ dx: Int, _ dy: Int) -> Int { weight(x: x + dx, y: y + dy).eighths }
        if block.weights & 1 == 0 { return Weight(eighths: (around(-1, 0) + around(1, 0) + around(0, -1) + around(0, 1) + 2) / 4) }
        if block.weights & 1 << 20 == 0 { return Weight(eighths: (around(-1, 0) + around(1, 0) + 1) / 2) }
        return Weight(eighths: (around(0, -1) + around(0, 1) + 1) / 2)
    }

    /// The two bits of a pixel on the chessboard. The lower one of the first pixel, and of the one in the middle if that says so,
    /// tell how the rest are made, and count as the upper one.
    private static func stored(_ weights: UInt32, _ x: Int, _ y: Int) -> Int {
        let place = UInt32(y * 8 + x) & ~1
        let value = Int(weights >> place & 3)
        guard place == 0 || (place == 20 && weights & 1 != 0) else { return value }
        return value & 2 | value >> 1
    }

    /// The pixels from the first row on, with 8 bits for each of red, green, blue and alpha. Alpha isn't multiplied in.
    public func pixels(width: Int, height: Int) -> [UInt8] {
        var pixels: [UInt8] = []
        pixels.reserveCapacity(width * height * 4)
        let columnShift = blockWidth == 8 ? 3 : 2
        // Colors have this many bits more after they are blended.
        let extra = Int32(columnShift + 2)
        for y in 0..<height {
            for x in 0..<width {
                let left = x - blockWidth / 2, top = y - Self.blockHeight / 2
                let column = left >> columnShift, row = top >> 2
                let across = Int32(left & (blockWidth - 1)), down = Int32(top & 3)
                let corners = (block(column, row), block(column + 1, row), block(column, row + 1), block(column + 1, row + 1))
                func blended(_ color: KeyPath<Block, SIMD4<Int32>>) -> SIMD4<Int32> {
                    let upper = corners.0[keyPath: color] &* (Int32(blockWidth) - across) &+ corners.1[keyPath: color] &* across
                    let lower = corners.2[keyPath: color] &* (Int32(blockWidth) - across) &+ corners.3[keyPath: color] &* across
                    let sum = upper &* (4 - down) &+ lower &* down
                    // To 8 bits, filled up with the upper ones: 5 bits by 3, and 4 by 4.
                    func eight(_ value: Int32, _ bits: Int32) -> Int32 {
                        let have = bits + extra
                        return (have >= 8 ? value >> (have - 8) : value << (8 - have)) + value >> (have - 8 + bits)
                    }
                    return SIMD4(eight(sum.x, 5), eight(sum.y, 5), eight(sum.z, 5), eight(sum.w, 4))
                }
                let weight = weight(x: x, y: y)
                let color = (blended(\.first) &* Int32(8 - weight.eighths) &+ blended(\.second) &* Int32(weight.eighths)) &>> 3
                pixels.append(UInt8(clamping: color.x))
                pixels.append(UInt8(clamping: color.y))
                pixels.append(UInt8(clamping: color.z))
                pixels.append(weight.isClear ? 0 : UInt8(clamping: color.w))
            }
        }
        return pixels
    }
}
