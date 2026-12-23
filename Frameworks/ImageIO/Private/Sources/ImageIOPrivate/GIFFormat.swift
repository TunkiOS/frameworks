/// GIF files, as CompuServe's specification of 1990 describes them.
enum GIFFormat {
    // MARK: - Codes

    /// Expands the codes of an image; the second value is false when they end too soon.
    static func expand(_ data: [UInt8], firstBits: Int, count: Int) -> (indexes: [UInt8], isComplete: Bool) {
        let clear = 1 << firstBits, end = clear + 1
        // A code stands for another one and a byte after it.
        var parents = [Int](repeating: -1, count: 4096), bytes = [UInt8](repeating: 0, count: 4096), lengths = [Int](repeating: 0, count: 4096)
        for code in 0..<clear { bytes[code] = UInt8(code); lengths[code] = 1 }
        var output: [UInt8] = [], next = end + 1, bits = firstBits + 1, last = -1, held = 0, heldBits = 0
        output.reserveCapacity(count)
        func write(_ code: Int) -> UInt8 {
            let start = output.count, length = lengths[code]
            output += [UInt8](repeating: 0, count: length)
            var code = code
            for index in stride(from: length - 1, through: 0, by: -1) { output[start + index] = bytes[code]; code = parents[code] }
            return output[start]
        }
        for byte in data {
            held |= Int(byte) << heldBits
            heldBits += 8
            while heldBits >= bits {
                let code = held & (1 << bits - 1)
                held >>= bits
                heldBits -= bits
                if code == clear { (next, bits, last) = (end + 1, firstBits + 1, -1); continue }
                if code == end || output.count >= count { return finished() }
                guard code < next || (code == next && last >= 0) else { return finished() }
                if last >= 0, next < 4096 {
                    (parents[next], lengths[next]) = (last, lengths[last] + 1)
                    var first = code == next ? last : code
                    while parents[first] >= 0 { first = parents[first] }
                    bytes[next] = bytes[first]
                    next += 1
                    if next == 1 << bits, bits < 12 { bits += 1 }
                }
                guard lengths[code] > 0 else { return finished() }
                _ = write(code)
                last = code
            }
        }
        func finished() -> ([UInt8], Bool) {
            let isComplete = output.count >= count
            if output.count > count { output.removeLast(output.count - count) }
            return (output, isComplete)
        }
        return finished()
    }

    static func compress(_ indexes: [UInt8], firstBits: Int) -> [UInt8] {
        let clear = 1 << firstBits, end = clear + 1
        var output: [UInt8] = [], held = 0, heldBits = 0, bits = firstBits + 1, next = end + 1
        var codes: [Int: Int] = [:]
        func put(_ code: Int) {
            held |= code << heldBits
            heldBits += bits
            while heldBits >= 8 { output.append(UInt8(held & 255)); held >>= 8; heldBits -= 8 }
        }
        put(clear)
        var current = -1
        for index in indexes {
            guard current >= 0 else { current = Int(index); continue }
            if let known = codes[current << 8 | Int(index)] { current = known; continue }
            put(current)
            if next < 4096 {
                codes[current << 8 | Int(index)] = next
                next += 1
                if next > 1 << bits, bits < 12 { bits += 1 }
            } else {
                put(clear)
                (next, bits) = (end + 1, firstBits + 1)
                codes.removeAll(keepingCapacity: true)
            }
            current = Int(index)
        }
        if current >= 0 {
            put(current)
            // The reader has made one more code by now, which may be the last of its length.
            if next == 1 << bits, bits < 12 { bits += 1 }
        }
        put(end)
        if heldBits > 0 { output.append(UInt8(held & 255)) }
        return output
    }

    // MARK: - Reading

    /// The delay that is shown for a frame.
    ///
    /// QUIRK: a frame of less than 20 milliseconds is said to last a tenth of a second. Observed on macOS 27.0; the public test pins it.
    static func shownDelay(_ delay: Double) -> Double { delay < 0.02 ? 0.1 : delay }

    static func read(_ data: [UInt8]) -> ImageFile? {
        let cursor = ByteCursor(data, isLittle: true)
        var file = ImageFile(type: ImageFormat.gif, frames: [])
        guard let width = cursor.short(6), let height = cursor.short(8), let flags = cursor.byte(10), Raster.isPossible(width, height) else { return file }
        var at = 13, global: [UInt8]?, loops: Int?, infos: [PropertyValue] = [], canvas = Canvas(width, height), metadata: MetadataTree?
        var delay = 0.0, clearIndex: Int?, disposal = Canvas.Disposal.keep, hasAlpha = false, isEnded = false
        if flags & 128 != 0 {
            let size = 3 << (flags & 7 + 1)
            global = cursor.slice(at, size)
            at += size
        }
        /// The blocks from a place on; nil when their end isn't there.
        func blocks() -> [UInt8]? {
            var content: [UInt8] = []
            while let length = cursor.byte(at) {
                if length == 0 { at += 1; return content }
                guard let block = cursor.slice(at + 1, length) else { return nil }
                content += block
                at += 1 + length
            }
            return nil
        }
        reading: while !isEnded, let kind = cursor.byte(at) {
            at += 1
            switch kind {
            case 0x3b: isEnded = true
            case 0x21:
                guard let label = cursor.byte(at) else { break reading }
                at += 1
                if label == 0xff, cursor.has("XMP DataXMP", at: at + 1) {
                    let start = at + 12
                    if cursor.byte(start) != 0x3c || cursor.byte(start + 1) == 0x3c {
                        // The packet is in blocks as other content is.
                        guard let content = blocks() else { break reading }
                        metadata = XMPPacket.read(Array(content.dropFirst(11)))
                        continue
                    }
                    // It isn't: a run of bytes behind it ends it for readers that think so.
                    guard let end = (start..<max(start, data.count - 1)).first(where: { data[$0] == 1 && data[$0 + 1] == 255 }) else { break reading }
                    metadata = XMPPacket.read(Array(data[start..<end]))
                    at = end
                    guard blocks() != nil else { break reading }
                    continue
                }
                let isLoop = label == 0xff && (cursor.has("NETSCAPE2.0", at: at + 1) || cursor.has("ANIMEXTS1.0", at: at + 1))
                guard let content = blocks() else { break reading }
                let inside = ByteCursor(content, isLittle: true)
                if label == 0xf9, let flags = inside.byte(0), let hundredths = inside.short(1), let index = inside.byte(3) {
                    delay = Double(hundredths) / 100
                    clearIndex = flags & 1 != 0 ? index : nil
                    if clearIndex != nil { hasAlpha = true }
                    disposal = flags >> 2 & 7 == 2 ? .clear : flags >> 2 & 7 == 3 ? .restore : .keep
                } else if isLoop, inside.byte(11) == 1 { loops = inside.short(12).map { $0 == 0 ? 0 : $0 + 1 } }
            case 0x2c:
                guard let x = cursor.short(at), let y = cursor.short(at + 2), let partWidth = cursor.short(at + 4), let partHeight = cursor.short(at + 6),
                      let flags = cursor.byte(at + 8), Raster.isPossible(partWidth, partHeight) else { break reading }
                at += 9
                var palette = global ?? []
                if flags & 128 != 0 {
                    let size = 3 << (flags & 7 + 1)
                    guard let own = cursor.slice(at, size) else { break reading }
                    palette = own
                    at += size
                }
                guard let bits = cursor.byte(at), (1...8).contains(bits) else { break reading }
                at += 1
                guard let content = blocks() else { break reading }
                let codes = expand(content, firstBits: bits, count: partWidth * partHeight)
                var part = Raster(blank: partWidth, partHeight, model: .rgb, hasAlpha: true)
                // Interlaced rows come in four passes.
                let order = flags & 64 == 0 ? Array(0..<partHeight)
                    : [(0, 8), (4, 8), (2, 4), (1, 2)].flatMap { Array(stride(from: $0.0, to: partHeight, by: $0.1)) }
                for (place, index) in codes.indexes.enumerated() where Int(index) != clearIndex && Int(index) * 3 + 2 < palette.count {
                    let to = (order[place / partWidth] * partWidth + place % partWidth) * 4
                    for channel in 0..<3 { part.pixels[to + channel] = palette[Int(index) * 3 + channel] }
                    part.pixels[to + 3] = 255
                }
                let shown = canvas.show(part, x: x, y: y, isBlended: true, disposal: disposal)
                var frame = ImageFrame(raster: shown, isComplete: codes.isComplete)
                frame.isSRGB = true
                let times: [String: PropertyValue] = ["DelayTime": .real(shownDelay(delay)), "UnclampedDelayTime": .real(delay)]
                frame.properties = ["": ["Depth": .integer(8)], "{GIF}": times]
                infos.append(.table(times))
                file.frames.append(frame)
                (delay, clearIndex, disposal) = (0, nil, .keep)
            default: break reading
            }
        }
        // Without an index for clear pixels, and with every pixel painted, there is no alpha.
        let isSeeThrough = hasAlpha || file.frames.contains { frame in stride(from: 3, to: frame.raster!.pixels.count, by: 4).contains { frame.raster!.pixels[$0] < 255 } }
        for index in file.frames.indices {
            if !isSeeThrough {
                let shown = file.frames[index].content()
                let image = ImageFrame(raster: Raster(width: width, height: height, model: .rgb, hasAlpha: false, pixels: shown.raster!.pixels), isComplete: shown.isComplete)
                (file.frames[index].shape, file.frames[index].content) = (image.shape, image.content)
            }
            file.frames[index].metadata = metadata
            file.frames[index].fillProperties()
        }
        // QUIRK: a file that doesn't say how often it is shown again has a count of 1, and one that does has one more than it says; 0 is without
        // end. Observed on macOS 27.0; the public test pins it.
        file.properties["{GIF}"] = ["LoopCount": .integer(loops ?? 1), "HasGlobalColorMap": .flag(global != nil), "CanvasPixelWidth": .integer(width),
                                    "CanvasPixelHeight": .integer(height), "FrameInfo": .list(infos)]
        return file
    }

    // MARK: - Writing

    /// Up to 256 colors for images, and the color of any pixel among them.
    struct Palette {
        private(set) var colors: [Int] = []
        private var places: [Int: UInt8] = [:]

        /// The colors themselves when there are few enough, or the means of boxes that are split where they are longest.
        init(_ rasters: [Raster], most: Int) {
            var counts: [Int: Int] = [:]
            for raster in rasters {
                for at in stride(from: 0, to: raster.pixels.count, by: 4) where raster.pixels[at + 3] >= 128 {
                    counts[Int(raster.pixels[at]) << 16 | Int(raster.pixels[at + 1]) << 8 | Int(raster.pixels[at + 2]), default: 0] += 1
                }
            }
            if counts.count <= most {
                colors = counts.keys.sorted()
            } else {
                func channel(_ color: Int, _ index: Int) -> Int { color >> (16 - index * 8) & 255 }
                func widest(_ box: [Int]) -> (channel: Int, length: Int) {
                    (0..<3).map { index in (index, box.map { channel($0, index) }.max()! - box.map { channel($0, index) }.min()!) }.max { $0.1 < $1.1 }!
                }
                var boxes = [(colors: Array(counts.keys), side: widest(Array(counts.keys)))]
                while boxes.count < most, let index = boxes.indices.max(by: { boxes[$0].side.length < boxes[$1].side.length }), boxes[index].side.length > 0 {
                    let box = boxes[index]
                    let sorted = box.colors.sorted { (channel($0, box.side.channel), $0) < (channel($1, box.side.channel), $1) }
                    let half = sorted.reduce(0) { $0 + counts[$1]! } / 2
                    var seen = 0, split = 0
                    while split < sorted.count - 1, seen < half || split == 0 { seen += counts[sorted[split]]!; split += 1 }
                    let parts = (Array(sorted[..<split]), Array(sorted[split...]))
                    boxes[index] = (parts.0, widest(parts.0))
                    boxes.append((parts.1, widest(parts.1)))
                }
                colors = boxes.map { box in
                    let total = box.colors.reduce(0) { $0 + counts[$1]! }
                    return (0..<3).reduce(0) { result, index in result << 8 | (box.colors.reduce(0) { $0 + channel($1, index) * counts[$1]! } + total / 2) / total }
                }
            }
            for (index, color) in colors.enumerated() { places[color] = UInt8(index) }
        }

        /// The place of the color that is nearest.
        mutating func place(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> UInt8 {
            let color = Int(red) << 16 | Int(green) << 8 | Int(blue)
            if let known = places[color] { return known }
            var best = (distance: Int.max, index: 0)
            for (index, other) in colors.enumerated() {
                let dr = Int(red) - (other >> 16), dg = Int(green) - (other >> 8 & 255), db = Int(blue) - (other & 255)
                let distance = dr * dr + dg * dg + db * db
                if distance < best.distance { best = (distance, index) }
            }
            places[color] = UInt8(best.index)
            return UInt8(best.index)
        }
    }

    static func write(_ images: [ImageOutput], properties: PropertyGroups) -> [UInt8]? {
        // No tag says which side is up, so the pixels are turned.
        let rasters = images.map { $0.raster.straight.upright(from: $0.orientation ?? 1) }
        let width = rasters.map(\.width).max()!, height = rasters.map(\.height).max()!
        let hasAlpha = rasters.contains(where: \.hasAlpha)
        var palette = Palette(rasters, most: hasAlpha ? 255 : 256)
        let clear = palette.colors.count, count = max(2, clear + (hasAlpha ? 1 : 0))
        var bits = 1
        while 1 << bits < count { bits += 1 }
        var data = ByteBuilder(isLittle: true)
        data.text("GIF89a")
        data.short(width)
        data.short(height)
        data.bytes += [UInt8(0x80 | (bits - 1) << 4 | (bits - 1)), 0, 0]
        for index in 0..<1 << bits {
            let color = index < clear ? palette.colors[index] : 0
            data.bytes += [UInt8(color >> 16), UInt8(color >> 8 & 255), UInt8(color & 255)]
        }
        // The file says how often the images are shown again after the first time.
        if let loops = properties["{GIF}"]?["LoopCount"]?.whole, loops != 1 {
            data.bytes += [0x21, 0xff, 11]
            data.text("NETSCAPE2.0")
            data.bytes += [3, 1]
            data.short(max(0, min(65535, loops - 1)))
            data.byte(0)
        }
        if let packet = images[0].packet(isTurned: true) {
            data.bytes += [0x21, 0xff, 11]
            data.text("XMP DataXMP")
            for start in stride(from: 0, to: packet.count, by: 255) {
                let block = packet[start..<min(packet.count, start + 255)]
                data.byte(block.count)
                data.bytes += block
            }
            data.byte(0)
        }
        for (image, raster) in zip(images, rasters) {
            let delay = image.properties["{GIF}"]?["DelayTime"]?.number ?? 0
            data.bytes += [0x21, 0xf9, 4, hasAlpha ? 9 : 0]
            data.short(Int(max(0, min(655.35, delay)) * 100 + 0.0001))
            data.bytes += [hasAlpha ? UInt8(clear) : 0, 0, 0x2c]
            data.short(0)
            data.short(0)
            data.short(raster.width)
            data.short(raster.height)
            data.byte(0)
            var indexes = [UInt8](repeating: 0, count: raster.width * raster.height)
            for index in indexes.indices {
                let at = index * 4
                indexes[index] = hasAlpha && raster.pixels[at + 3] < 128 ? UInt8(clear) : palette.place(raster.pixels[at], raster.pixels[at + 1], raster.pixels[at + 2])
            }
            let firstBits = max(2, bits), codes = compress(indexes, firstBits: firstBits)
            data.byte(firstBits)
            for start in stride(from: 0, to: codes.count, by: 255) {
                let block = codes[start..<min(codes.count, start + 255)]
                data.byte(block.count)
                data.bytes += block
            }
            data.byte(0)
        }
        data.byte(0x3b)
        return data.bytes
    }
}
