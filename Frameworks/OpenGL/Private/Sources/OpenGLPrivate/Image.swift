/// An error of GLU, by its number.
public enum UtilityError: Int32, Error, Sendable {
    case enumerant = 100900, value = 100901, memory = 100902, operation = 100904
}

/// How rows of pixels lie in memory, as `glPixelStorei` has it.
public struct PixelStore: Equatable, Sendable {
    public var alignment = 4, rowLength = 0, skippedRows = 0, skippedPixels = 0
    public var swapsBytes = false

    public init() {}
}

/// What a pixel is made of: a format and a type of OpenGL.
public struct PixelLayout: Sendable {
    enum Element { case unsigned, signed, float }

    /// How many numbers a pixel has.
    public let count: Int
    let element: Element
    /// The size of what is in memory at once, which is a number or, if they are packed, a pixel.
    let size: Int
    /// The bits of each number of a packed pixel, and where they begin.
    let fields: [(shift: Int, bits: Int)]?

    private static let packed: [UInt32: (size: Int, bits: [Int], isReversed: Bool)] = [
        0x8032: (1, [3, 3, 2], false), 0x8362: (1, [3, 3, 2], true),
        0x8363: (2, [5, 6, 5], false), 0x8364: (2, [5, 6, 5], true),
        0x8033: (2, [4, 4, 4, 4], false), 0x8365: (2, [4, 4, 4, 4], true),
        0x8034: (2, [5, 5, 5, 1], false), 0x8366: (2, [5, 5, 5, 1], true),
        0x8035: (4, [8, 8, 8, 8], false), 0x8367: (4, [8, 8, 8, 8], true),
        0x8036: (4, [10, 10, 10, 2], false), 0x8368: (4, [10, 10, 10, 2], true),
    ]

    public init(format: UInt32, type: UInt32) throws(UtilityError) {
        switch format {
        case 0x1900...0x1906, 0x1909: count = 1            // an index, stencil, depth, one color, alpha, luminance
        case 0x190A, 0x8227: count = 2                     // luminance and alpha, or red and green
        case 0x1907, 0x80E0: count = 3                     // RGB, BGR
        case 0x1908, 0x80E1, 0x8000: count = 4             // RGBA, BGRA, ABGR
        default: throw .enumerant
        }
        if let packed = Self.packed[type] {
            // Those of three numbers are for RGB only.
            guard packed.bits.count == count, count == 4 || format == 0x1907 else { throw .operation }
            var shift = packed.isReversed ? 0 : packed.size * 8
            fields = packed.bits.map { bits in
                if packed.isReversed { defer { shift += bits }; return (shift, bits) }
                shift -= bits
                return (shift, bits)
            }
            (element, size) = (.unsigned, packed.size)
            return
        }
        fields = nil
        switch type {
        case 0x1400: (element, size) = (.signed, 1)
        case 0x1401: (element, size) = (.unsigned, 1)
        case 0x1402: (element, size) = (.signed, 2)
        case 0x1403: (element, size) = (.unsigned, 2)
        case 0x1404: (element, size) = (.signed, 4)
        case 0x1405: (element, size) = (.unsigned, 4)
        case 0x1406: (element, size) = (.float, 4)
        default: throw .enumerant
        }
    }

    public var bytesPerPixel: Int { fields == nil ? count * size : size }

    /// How far apart rows are.
    public func stride(width: Int, _ store: PixelStore) -> Int {
        let bytes = (store.rowLength > 0 ? store.rowLength : width) * bytesPerPixel
        return size >= store.alignment ? bytes : (bytes + store.alignment - 1) / store.alignment * store.alignment
    }

    private func load(_ bytes: UnsafeRawPointer, _ swaps: Bool) -> UInt32 {
        switch size {
        case 1: return UInt32(bytes.load(as: UInt8.self))
        case 2:
            let value = bytes.loadUnaligned(as: UInt16.self)
            return UInt32(swaps ? value.byteSwapped : value)
        default:
            let value = bytes.loadUnaligned(as: UInt32.self)
            return swaps ? value.byteSwapped : value
        }
    }

    private func save(_ value: UInt32, _ bytes: UnsafeMutableRawPointer, _ swaps: Bool) {
        switch size {
        case 1: bytes.storeBytes(of: UInt8(truncatingIfNeeded: value), as: UInt8.self)
        case 2:
            let short = UInt16(truncatingIfNeeded: value)
            bytes.storeBytes(of: swaps ? short.byteSwapped : short, as: UInt16.self)
        default: bytes.storeBytes(of: swaps ? value.byteSwapped : value, as: UInt32.self)
        }
    }

    /// The numbers of a pixel, from 0 to 65535. What is less than 0 becomes 0, and more than 1 becomes 1.
    func read(_ bytes: UnsafeRawPointer, _ swaps: Bool, into numbers: inout [Double]) {
        if let fields {
            let word = load(bytes, swaps)
            for field in fields {
                let most = UInt32(1) << field.bits - 1
                numbers.append(Double(word >> field.shift & most) / Double(most) * 65535)
            }
            return
        }
        for index in 0..<count {
            let raw = load(bytes + index * size, swaps)
            switch element {
            case .float:
                let value = Double(Float(bitPattern: raw))
                numbers.append(value > 0 ? min(value, 1) * 65535 : 0)
            case .unsigned: numbers.append(Double(raw) / Double(UInt32.max >> (32 - size * 8)) * 65535)
            case .signed:
                let most = UInt32.max >> (33 - size * 8)
                numbers.append(raw > most ? 0 : Double(raw) / Double(most) * 65535)
            }
        }
    }

    /// Puts a pixel in memory. Without rounding the lower bits are lost, as on macOS 27.0, where only the halves that mipmaps
    /// are made of are rounded.
    func write(_ numbers: ArraySlice<Double>, _ bytes: UnsafeMutableRawPointer, _ swaps: Bool, _ ending: PixelImage.Ending) {
        if let fields {
            var word: UInt32 = 0
            for (field, number) in zip(fields, numbers) {
                word |= UInt32(number / 65535 * Double(UInt32(1) << field.bits - 1) + 0.5) << field.shift
            }
            return save(word, bytes, swaps)
        }
        for (index, number) in numbers.enumerated() {
            let place = bytes + index * size
            if element == .float {
                save(Float(number / 65535).bitPattern, place, swaps)
                continue
            }
            let bits = element == .signed ? size * 8 - 1 : size * 8
            if ending != .shorts {
                let most = Double(UInt32.max >> (32 - bits)), more = ending == .nearest ? 0.5 : 1e-6
                save(UInt32(min((number / 65535 * most + more).rounded(.down), most)), place, swaps)
            } else {
                // Sums of parts can be a little less than what they stand for.
                let short = UInt32(min(number + 1e-6, 65535))
                save(bits <= 16 ? short >> (16 - bits) : short * 65537 >> (32 - bits), place, swaps)
            }
        }
    }
}

/// The pixels of an image, as numbers.
public struct PixelImage: Equatable, Sendable {
    public let width: Int, height: Int, count: Int
    public private(set) var numbers: [Double]
    /// How numbers become those of a type.
    ///
    /// QUIRK: `gluScaleImage` cuts them to 16 bits and those to the type's. The first image of a mipmap is cut to the type's bits at once,
    /// and the smaller ones are rounded. Observed on macOS 27.0; tests: `sizes`, `mipmapBases`, and TestImages in Tests/main.m.
    enum Ending { case shorts, below, nearest }
    private var ending = Ending.shorts

    init(width: Int, height: Int, count: Int, numbers: [Double]) {
        (self.width, self.height, self.count, self.numbers) = (width, height, count, numbers)
    }

    public init(_ data: UnsafeRawPointer, width: Int, height: Int, layout: PixelLayout, store: PixelStore = PixelStore()) {
        (self.width, self.height, count) = (width, height, layout.count)
        numbers = []
        numbers.reserveCapacity(width * height * count)
        let stride = layout.stride(width: width, store)
        for row in 0..<height {
            let start = data + (row + store.skippedRows) * stride + store.skippedPixels * layout.bytesPerPixel
            for column in 0..<width { layout.read(start + column * layout.bytesPerPixel, store.swapsBytes, into: &numbers) }
        }
    }

    public func write(to data: UnsafeMutableRawPointer, layout: PixelLayout, store: PixelStore = PixelStore()) {
        let stride = layout.stride(width: width, store)
        for row in 0..<height {
            let start = data + (row + store.skippedRows) * stride + store.skippedPixels * layout.bytesPerPixel
            for column in 0..<width {
                let first = (row * width + column) * count
                layout.write(numbers[first..<first + count], start + column * layout.bytesPerPixel, store.swapsBytes, ending)
            }
        }
    }

    /// Which pixels go into a new one, and how much of each. A new pixel has the mean of what it covers, which is no less than
    /// one old pixel.
    ///
    /// QUIRK: when an image gets larger, what lies outside it is the other side. Observed on macOS 27.0; pinned by TestImages in
    /// Tests/main.m.
    private static func shares(_ from: Int, _ to: Int, coversOnly: Bool) -> [[(index: Int, share: Double)]] {
        let ratio = Double(from) / Double(to), width = coversOnly ? ratio : max(ratio, 1)
        return (0..<to).map { new in
            let center = (Double(new) + 0.5) * ratio, low = center - width / 2, high = center + width / 2
            return (Int(low.rounded(.down))..<Int(high.rounded(.up))).compactMap { old in
                let share = (min(high, Double(old + 1)) - max(low, Double(old))) / width
                return share > 1e-12 ? (((old % from) + from) % from, share) : nil
            }
        }
    }

    /// The image in another size. Each new pixel is the mean of one old pixel at least, or of just what it covers.
    ///
    /// QUIRK: `gluScaleImage` does the first and the images of mipmaps the second. Observed on macOS 27.0 with images that have one bright
    /// pixel (`gluScaleImage`, `gluBuild2DMipmaps`). Tests: `sizes`, `mipmapBases`.
    public func scaled(width newWidth: Int, height newHeight: Int, coversOnly: Bool = false) -> PixelImage {
        if newWidth == width, newHeight == height { return self }
        let across = Self.shares(width, newWidth, coversOnly: coversOnly), down = Self.shares(height, newHeight, coversOnly: coversOnly)
        var rows = [Double](repeating: 0, count: newWidth * height * count)
        for row in 0..<height {
            for (column, shares) in across.enumerated() {
                for part in 0..<count {
                    rows[(row * newWidth + column) * count + part] = shares.reduce(0) {
                        $0 + numbers[(row * width + $1.index) * count + part] * $1.share
                    }
                }
            }
        }
        var out = [Double](repeating: 0, count: newWidth * newHeight * count)
        for (row, shares) in down.enumerated() {
            for index in 0..<newWidth * count {
                out[row * newWidth * count + index] = shares.reduce(0) { $0 + rows[$1.index * newWidth * count + index] * $1.share }
            }
        }
        var image = PixelImage(width: newWidth, height: newHeight, count: count, numbers: out)
        if coversOnly { image.ending = .below }
        return image
    }

    /// The next smaller image of a mipmap.
    public func halved() -> PixelImage {
        var half = scaled(width: max(width / 2, 1), height: max(height / 2, 1))
        half.ending = .nearest
        return half
    }
}

extension PixelImage {
    /// Slices of a volume, as many as one wants. All have the same size.
    public static func scaled(_ slices: [PixelImage], depth: Int) -> [PixelImage] {
        if slices.count == depth { return slices }
        return shares(slices.count, depth, coversOnly: true).map { shares in
            var numbers = [Double](repeating: 0, count: slices[0].numbers.count)
            for (index, share) in shares { for place in numbers.indices { numbers[place] += slices[index].numbers[place] * share } }
            var slice = PixelImage(width: slices[0].width, height: slices[0].height, count: slices[0].count, numbers: numbers)
            slice.ending = .below
            return slice
        }
    }

    /// The next smaller volume of a mipmap.
    public static func halved(_ slices: [PixelImage]) -> [PixelImage] {
        scaled(slices.map { $0.halved() }, depth: max(slices.count / 2, 1)).map { slice in
            var slice = slice
            slice.ending = .nearest
            return slice
        }
    }
}

/// The images of a mipmap.
public enum Mipmap {
    /// The power of two that a size becomes: the one below, or the one above from halfway between them on.
    public static func size(near size: Int, limit: Int) -> Int {
        var power = 1
        while power * 2 <= size { power *= 2 }
        if power * 3 <= size * 2, power != size { power *= 2 }
        while power > max(limit, 1) { power /= 2 }
        return power
    }

    /// How many levels there are after the first.
    public static func last(width: Int, height: Int, depth: Int = 1) -> Int {
        var size = max(width, height, depth), levels = 0
        while size > 1 { size /= 2; levels += 1 }
        return levels
    }
}
