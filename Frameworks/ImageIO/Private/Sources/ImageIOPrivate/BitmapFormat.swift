/// Windows' bitmaps, and the icons and cursors that are made of them.
enum BitmapFormat {
    /// Reads a channel by its bits, as a number of 8 bits.
    private static func channel(_ pixel: Int, _ mask: Int) -> UInt8 {
        guard mask != 0 else { return 0 }
        let shift = mask.trailingZeroBitCount, most = mask >> shift
        return UInt8(((pixel & mask) >> shift) * 255 / most)
    }

    /// Expands runs of indexes; nil when they aren't well formed.
    private static func expand(_ data: ByteCursor, at start: Int, isHalf: Bool, width: Int, height: Int) -> [UInt8]? {
        var indexes = [UInt8](repeating: 0, count: width * height), at = start, x = 0, y = 0
        func put(_ value: Int) {
            if x < width, y < height { indexes[y * width + x] = UInt8(value) }
            x += 1
        }
        while y < height, let count = data.byte(at), let value = data.byte(at + 1) {
            at += 2
            if count > 0 {
                for index in 0..<count { put(isHalf ? (index % 2 == 0 ? value >> 4 : value & 15) : value) }
                continue
            }
            switch value {
            case 0: (x, y) = (0, y + 1)
            case 1: return indexes
            case 2:
                guard let right = data.byte(at), let up = data.byte(at + 1) else { return nil }
                (x, y, at) = (x + right, y + up, at + 2)
            default:
                let bytes = isHalf ? (value + 1) / 2 : value
                guard let run = data.slice(at, bytes) else { return nil }
                for index in 0..<value { put(isHalf ? (index % 2 == 0 ? Int(run[index / 2]) >> 4 : Int(run[index / 2]) & 15) : Int(run[index])) }
                at += (bytes + 1) / 2 * 2
            }
        }
        return indexes
    }

    /// A bitmap without the header of its file. In an icon the height is twice the image's, and a mask of clear pixels follows the colors.
    private static func bitmap(_ bytes: [UInt8], pixelsAt: Int?, isIcon: Bool) -> ImageFrame? {
        var bytes = bytes, data = ByteCursor(bytes, isLittle: true)
        guard let header = data.long(0) else { return nil }
        var properties: PropertyGroups = [:], masks = [0, 0, 0, 0], compression = 0, used = 0
        let width: Int, stored: Int, bits: Int
        if header == 12 {
            guard let first = data.short(4), let second = data.short(6), let depth = data.short(10) else { return nil }
            (width, stored, bits) = (first, second, depth)
        } else {
            guard header >= 40, let first = data.long(4), let second = data.long(8), let depth = data.short(14), let kind = data.long(16),
                  let x = data.long(24), let y = data.long(28), let colors = data.long(32) else { return nil }
            (width, stored, bits, compression, used) = (first, Int(Int32(truncatingIfNeeded: second)), depth, kind, colors)
            // QUIRK: 72 points an inch, which no whole number of points a meter is, are said to be just that. Observed on macOS 27.0; the public
            // test pins it.
            func inch(_ meter: Int) -> PropertyValue { .real(meter == 2835 ? 72 : Double(meter) * 0.0254) }
            if x > 0, y > 0, !isIcon { properties[""] = ["DPIWidth": inch(x), "DPIHeight": inch(y)] }
        }
        let height = abs(stored) / (isIcon ? 2 : 1)
        guard Raster.isPossible(width, height), [1, 4, 8, 16, 24, 32].contains(bits), [0, 1, 2, 3, 6].contains(compression),
              compression != 1 || bits == 8, compression != 2 || bits == 4 else { return nil }
        properties["", default: [:]]["Depth"] = .integer(8)
        var at = header
        let hasMasks = compression == 3 || compression == 6
        if hasMasks {
            // They follow a short header, and are in a longer one.
            for index in 0..<(header >= 56 || compression == 6 ? 4 : 3) { masks[index] = data.long(40 + index * 4) ?? 0 }
            if header == 40 { at += compression == 6 ? 16 : 12 }
        } else if bits == 16 { masks = [0x7c00, 0x3e0, 0x1f, 0] } else if bits == 32 { masks = [0xff0000, 0xff00, 0xff, 0] }
        var palette: [UInt8] = []
        let entry = header == 12 ? 3 : 4
        if bits <= 8 {
            let count = used > 0 && used <= 256 ? used : 1 << bits
            guard let read = data.slice(at, count * entry) else { return nil }
            palette = read
            at += count * entry
        }
        let start = pixelsAt ?? at, stride = (width * bits + 31) / 32 * 4
        var indexes: [UInt8]?
        if compression == 1 || compression == 2 {
            indexes = expand(data, at: start, isHalf: compression == 2, width: width, height: height)
            guard indexes != nil else { return nil }
        } else if start < 0 || start >= bytes.count { return nil }
        let isComplete = indexes != nil || start + stride * height <= bytes.count
        if !isComplete {
            // Rows that aren't there are black.
            bytes += [UInt8](repeating: 0, count: start + stride * height - bytes.count)
            data = ByteCursor(bytes, isLittle: true)
        }
        func rowStart(_ y: Int, _ stride: Int) -> Int { (stored < 0 ? y : height - 1 - y) * stride }
        // The fourth byte of a pixel is alpha when any isn't zero.
        if bits == 32, masks[3] == 0, !hasMasks {
            search: for y in 0..<height { for x in 0..<width where bytes[start + y * stride + x * 4 + 3] != 0 { masks[3] = 0xff000000; break search } }
        }
        let maskStride = (width + 31) / 32 * 4, maskStart = start + stride * height
        let hasClearMask = isIcon && masks[3] == 0 && compression == 0 && data.slice(maskStart, maskStride * height) != nil
        let isMasked = hasClearMask && bytes[maskStart..<maskStart + maskStride * height].contains { $0 != 0 }
        var raster = Raster(blank: width, height, model: .rgb, hasAlpha: masks[3] != 0 || isMasked)
        for y in 0..<height {
            let row = start + rowStart(y, stride)
            for x in 0..<width {
                let to = (y * width + x) * 4
                raster.pixels[to + 3] = 255
                switch bits {
                case 24: for channel in 0..<3 { raster.pixels[to + channel] = bytes[row + x * 3 + 2 - channel] }
                case 16, 32:
                    let pixel = bits == 16 ? data.short(row + x * 2)! : data.long(row + x * 4)!
                    for index in 0..<3 { raster.pixels[to + index] = channel(pixel, masks[index]) }
                    if masks[3] != 0 { raster.pixels[to + 3] = channel(pixel, masks[3]) }
                default:
                    let index = indexes.map { Int($0[rowStart(y, width) + x]) } ?? Int(bytes[row + x * bits / 8]) >> (8 - bits - x * bits % 8) & (1 << bits - 1)
                    if index * entry + 2 < palette.count { for channel in 0..<3 { raster.pixels[to + channel] = palette[index * entry + 2 - channel] } }
                }
                if isMasked, bytes[maskStart + rowStart(y, maskStride) + x / 8] >> (7 - x % 8) & 1 == 1 { raster.pixels[to + 3] = 0 }
            }
        }
        var frame = ImageFrame(raster: raster, isComplete: isComplete)
        (frame.properties, frame.isSRGB) = (properties, true)
        return frame
    }

    static func read(_ data: [UInt8]) -> ImageFile? {
        let cursor = ByteCursor(data, isLittle: true)
        let frame = cursor.long(10).flatMap { bitmap(Array(data.dropFirst(14)), pixelsAt: $0 - 14, isIcon: false) }
        return ImageFile(type: ImageFormat.bmp, frames: frame.map { [$0] } ?? [])
    }

    static func readIcon(_ data: [UInt8], type: String) -> ImageFile? {
        let cursor = ByteCursor(data, isLittle: true)
        var frames: [ImageFrame] = []
        for index in 0..<(cursor.short(4) ?? 0) {
            let entry = 6 + index * 16
            guard let size = cursor.long(entry + 8), let place = cursor.long(entry + 12) else { break }
            let bytes = Array(data.dropFirst(place).prefix(size))
            if bytes.starts(with: [137, 80, 78, 71]) {
                if let frame = PNGFormat.read(bytes)?.frames.first { frames.append(frame) }
            } else if let frame = bitmap(bytes, pixelsAt: nil, isIcon: true) { frames.append(frame) }
        }
        return ImageFile(type: type, frames: frames)
    }

    // MARK: - Writing

    /// The rows of a bitmap from the bottom, blue first.
    private static func rows(_ raster: Raster, bytes: Int) -> [UInt8] {
        let stride = (raster.width * bytes + 3) / 4 * 4
        var output = [UInt8](repeating: 0, count: stride * raster.height)
        for y in 0..<raster.height {
            for x in 0..<raster.width {
                let from = (y * raster.width + x) * 4, to = (raster.height - 1 - y) * stride + x * bytes
                for channel in 0..<3 { output[to + channel] = raster.pixels[from + 2 - channel] }
                if bytes == 4 { output[to + 3] = raster.pixels[from + 3] }
            }
        }
        return output
    }

    static func write(_ image: ImageOutput) -> [UInt8]? {
        // No tag says which side is up, so the pixels are turned.
        let raster = image.raster.straight.upright(from: image.orientation ?? 1)
        let pixels = rows(raster, bytes: raster.hasAlpha ? 4 : 3), header = raster.hasAlpha ? 124 : 40
        var data = ByteBuilder(isLittle: true)
        data.text("BM")
        data.long(14 + header + pixels.count)
        data.long(0)
        data.long(14 + header)
        data.long(header)
        data.long(raster.width)
        data.long(raster.height)
        data.short(1)
        data.short(raster.hasAlpha ? 32 : 24)
        data.long(raster.hasAlpha ? 3 : 0)
        data.long(pixels.count)
        data.long(image.resolution.map { Int(($0.x / 0.0254).rounded()) } ?? 0)
        data.long(image.resolution.map { Int(($0.y / 0.0254).rounded()) } ?? 0)
        data.long(0)
        data.long(0)
        if raster.hasAlpha {
            for mask in [0xff0000, 0xff00, 0xff, 0xff000000] { data.long(mask) }
            data.text("BGRs")
            // The places of colors and the profile, which sRGB doesn't need, and the intent for pictures.
            data.bytes += [UInt8](repeating: 0, count: 48)
            data.long(4)
            data.bytes += [UInt8](repeating: 0, count: 12)
        }
        return data.bytes + pixels
    }

    static func writeIcon(_ images: [ImageOutput]) -> [UInt8]? {
        var head = ByteBuilder(isLittle: true), body: [UInt8] = []
        head.short(0)
        head.short(1)
        head.short(images.count)
        for image in images {
            let raster = image.raster.straight.upright(from: image.orientation ?? 1)
            guard raster.width <= 256, raster.height <= 256 else { return nil }
            let bytes = raster.hasAlpha ? 4 : 3, pixels = rows(raster, bytes: bytes)
            // Nothing is clear in the mask: alpha says it, where there is any.
            let mask = [UInt8](repeating: 0, count: (raster.width + 31) / 32 * 4 * raster.height)
            var data = ByteBuilder(isLittle: true)
            data.long(40)
            data.long(raster.width)
            data.long(raster.height * 2)
            data.short(1)
            data.short(bytes * 8)
            data.long(0)
            data.long(pixels.count + mask.count)
            for _ in 0..<4 { data.long(0) }
            data.bytes += pixels + mask
            head.bytes += [UInt8(raster.width & 255), UInt8(raster.height & 255), 0, 0]
            head.short(1)
            head.short(bytes * 8)
            head.long(data.bytes.count)
            head.long(6 + images.count * 16 + body.count)
            body += data.bytes
        }
        return head.bytes + body
    }
}
