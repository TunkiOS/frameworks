/// TIFF files, as Adobe's specification of revision 6 describes them.
enum TIFFFormat {
    // MARK: - Compression

    static func unpackBits(_ data: ArraySlice<UInt8>, count: Int) -> [UInt8] {
        var output: [UInt8] = [], at = data.startIndex
        while at < data.endIndex, output.count < count {
            let length = Int(Int8(bitPattern: data[at]))
            at += 1
            if length >= 0 {
                let end = min(data.endIndex, at + length + 1)
                output += data[at..<end]
                at = end
            } else if length != -128, at < data.endIndex {
                output += [UInt8](repeating: data[at], count: 1 - length)
                at += 1
            }
        }
        return output
    }

    static func packBits(_ data: [UInt8]) -> [UInt8] {
        var output: [UInt8] = [], at = 0
        func run(_ at: Int) -> Int {
            var length = 1
            while length < 128, at + length < data.count, data[at + length] == data[at] { length += 1 }
            return length
        }
        while at < data.count {
            let length = run(at)
            if length > 1 {
                output += [UInt8(257 - length), data[at]]
                at += length
                continue
            }
            let start = at
            while at < data.count, at - start < 128, run(at) < 3 { at += 1 }
            output.append(UInt8(at - start - 1))
            output += data[start..<at]
        }
        return output
    }

    /// Expands LZW, whose codes have their high bit first and get longer one code early.
    static func expandCodes(_ data: ArraySlice<UInt8>, count: Int) -> [UInt8] {
        var parents = [Int](repeating: -1, count: 4096), bytes = [UInt8](repeating: 0, count: 4096), lengths = [Int](repeating: 1, count: 4096)
        for code in 0..<256 { bytes[code] = UInt8(code) }
        var output: [UInt8] = [], next = 258, bits = 9, last = -1, held = 0, heldBits = 0
        for byte in data {
            held = held << 8 | Int(byte)
            heldBits += 8
            guard heldBits >= bits else { continue }
            let code = held >> (heldBits - bits)
            heldBits -= bits
            held &= 1 << heldBits - 1
            if code == 257 || output.count >= count { break }
            if code == 256 { (next, bits, last) = (258, 9, -1); continue }
            guard code < next || (code == next && last >= 0) else { break }
            if last >= 0, next < 4096 {
                var first = code == next ? last : code
                while parents[first] >= 0 { first = parents[first] }
                (parents[next], bytes[next], lengths[next]) = (last, bytes[first], lengths[last] + 1)
                next += 1
                if next >= 1 << bits - 1, bits < 12 { bits += 1 }
            }
            let start = output.count
            output += [UInt8](repeating: 0, count: lengths[code])
            var step = code
            for index in stride(from: lengths[code] - 1, through: 0, by: -1) { output[start + index] = bytes[step]; step = parents[step] }
            last = code
        }
        return output
    }

    static func compressCodes(_ data: [UInt8]) -> [UInt8] {
        var output: [UInt8] = [], held = 0, heldBits = 0, bits = 9, next = 258, codes: [Int: Int] = [:], current = -1
        func put(_ code: Int) {
            held = held << bits | code
            heldBits += bits
            while heldBits >= 8 { output.append(UInt8(held >> (heldBits - 8) & 255)); heldBits -= 8 }
            held &= 1 << heldBits - 1
        }
        put(256)
        for byte in data {
            guard current >= 0 else { current = Int(byte); continue }
            if let known = codes[current << 8 | Int(byte)] { current = known; continue }
            put(current)
            codes[current << 8 | Int(byte)] = next
            next += 1
            if next == 4094 {
                put(256)
                codes.removeAll(keepingCapacity: true)
                (next, bits) = (258, 9)
            } else if next == 1 << bits { bits += 1 }
            current = Int(byte)
        }
        if current >= 0 {
            put(current)
            next += 1
            if next == 1 << bits, bits < 12 { bits += 1 }
        }
        put(257)
        if heldBits > 0 { output.append(UInt8(held << (8 - heldBits) & 255)) }
        return output
    }

    // MARK: - Reading

    static func read(_ data: [UInt8]) -> ImageFile? {
        let cursor = ByteCursor(data, isLittle: data.first == 0x49)
        var file = ImageFile(type: ImageFormat.tiff, frames: []), at = cursor.long(4) ?? 0, seen: Set<Int> = []
        while at > 0, seen.insert(at).inserted, seen.count <= 4096, let (fields, next) = ExifDirectory.fields(cursor, at: at) {
            if let frame = frame(cursor, fields, at: at) { file.frames.append(frame) }
            at = next
        }
        return file
    }

    /// The whole numbers of a field.
    private static func integers(_ data: ByteCursor, _ fields: [Int: ExifDirectory.Field], _ number: Int) -> [Int]? {
        fields[number].map { ExifDirectory.numbers(data, $0).map { Int(max(-9e15, min(9e15, $0.isFinite ? $0 : 0))) } }
    }

    private static func frame(_ data: ByteCursor, _ fields: [Int: ExifDirectory.Field], at place: Int) -> ImageFrame? {
        func one(_ number: Int) -> Int? { integers(data, fields, number)?.first }
        guard let width = one(0x100), let height = one(0x101), Raster.isPossible(width, height) else { return nil }
        var frame = ImageFrame(raster: nil)
        frame.properties = ExifDirectory.read(data.bytes, directory: place) ?? [:]
        let bits = one(0x102) ?? 1
        frame.properties[""] = ["Depth": .integer(bits), "Orientation": .integer(max(1, min(8, one(0x112) ?? 1)))]
        if one(0x106) == 3 { frame.properties[""]!["IsIndexed"] = .flag(true) }
        frame.properties["{TIFF}", default: [:]].merge(["Compression": .integer(1), "Orientation": .integer(1)]) { old, _ in old }
        if let field = fields[0x8773] { frame.profile = data.slice(field.at, field.count) }
        if let field = fields[0x2bc] { frame.metadata = data.slice(field.at, field.count * ExifDirectory.size(ofType: field.type)).flatMap(XMPPacket.read) }
        if let field = fields[0x83bb], let bytes = data.slice(field.at, field.count * ExifDirectory.size(ofType: field.type)) {
            let values = NewsRecord.read(records: bytes)
            if !values.isEmpty { frame.properties["{IPTC}"] = values }
        }
        frame.fillResolution()
        frame.fillProperties()
        if let model = model(photometric: one(0x106) ?? 1) {
            let colors = model == .gray || one(0x106) == 3 ? 1 : model == .rgb ? 3 : 4
            let hasAlpha = (one(0x115) ?? 1) > colors && model != .cmyk && one(0x106) != 3 && one(0x152) != 0
            frame.shape = ImageShape(width: width, height: height, model: model, hasAlpha: hasAlpha)
        }
        frame.content = { raster(data, fields, width: width, height: height, bits: bits) ?? (nil, false) }
        return frame
    }

    private static func model(photometric: Int) -> PixelModel? { [0: .gray, 1: .gray, 2: .rgb, 3: .rgb, 5: .cmyk, 6: .rgb][photometric] }

    private static func raster(_ data: ByteCursor, _ fields: [Int: ExifDirectory.Field], width: Int, height: Int, bits: Int) -> ImageFrame.Content? {
        func all(_ number: Int) -> [Int]? { integers(data, fields, number) }
        func one(_ number: Int) -> Int? { all(number)?.first }
        let samples = one(0x115) ?? 1, photometric = one(0x106) ?? 1, compression = one(0x103) ?? 1, isPlanar = one(0x11c) == 2
        let predictor = one(0x13d) ?? 1, isTurned = one(0x10a) == 2, format = one(0x153) ?? 1
        guard [1, 2, 4, 8, 16].contains(bits), all(0x102)?.allSatisfy({ $0 == bits }) ?? true, (1...16).contains(samples), format == 1,
              samples == 1 || bits >= 8, [1, 2].contains(predictor) else { return nil }
        guard let model = model(photometric: photometric) else { return nil }
        let colors = model == .gray || photometric == 3 ? 1 : model == .rgb ? 3 : 4
        guard samples >= colors, photometric != 6 || compression == 7 else { return nil }
        let extra = one(0x152), hasAlpha = samples > colors && model != .cmyk && photometric != 3 && extra != 0
        let isPremultiplied = hasAlpha && extra == 1
        var raster = Raster(blank: width, height, model: model, hasAlpha: hasAlpha, depth: bits == 16 && photometric != 3 ? 16 : 8)
        raster.isPremultiplied = isPremultiplied
        // Strips are tiles as wide as the image.
        let isTiled = all(0x144) != nil
        let tileWidth = isTiled ? one(0x142) ?? 0 : width, tileHeight = isTiled ? one(0x143) ?? 0 : min(height, max(1, one(0x116) ?? height))
        guard tileWidth > 0, tileHeight > 0, Raster.isPossible(tileWidth, tileHeight),
              let places = all(isTiled ? 0x144 : 0x111), !places.isEmpty else { return nil }
        let across = (width + tileWidth - 1) / tileWidth, down = (height + tileHeight - 1) / tileHeight
        let planes = isPlanar ? samples : 1, inPlane = isPlanar ? 1 : samples
        let sizes = all(isTiled ? 0x145 : 0x117) ?? []
        let palette = photometric == 3 ? all(0x140) ?? [] : []
        let tables = fields[0x15b].flatMap { data.slice($0.at, $0.count) }
        let rowBytes = (tileWidth * inPlane * bits + 7) / 8, most = 1 << bits - 1
        var isComplete = true
        for plane in 0..<planes {
            for tile in 0..<across * down {
                let index = plane * across * down + tile
                guard index < places.count else { isComplete = false; continue }
                let (left, top) = (tile % across * tileWidth, tile / across * tileHeight)
                let rows = isTiled ? tileHeight : min(tileHeight, height - top), needed = rows * rowBytes
                // One strip without a size has all that is left.
                let size = index < sizes.count ? sizes[index] : places.count == 1 && compression == 1 ? needed : 0
                let start = places[index], end = min(data.bytes.count, start + max(0, size))
                guard start >= 0, start < end, size > 0 else { isComplete = false; continue }
                if start + size > data.bytes.count { isComplete = false }
                var stored = data.bytes[start..<end]
                if isTurned { stored = stored.map { byte in (0..<8).reduce(0) { $0 << 1 | byte >> $1 & 1 } }[...] }
                var content: [UInt8]
                switch compression {
                case 1: content = Array(stored)
                case 5: content = expandCodes(stored, count: needed)
                case 8, 32946: content = Flate.expand(Array(stored), limit: needed).bytes
                case 32773: content = unpackBits(stored, count: needed)
                case 7:
                    guard let part = jpeg(Array(stored), tables: tables), part.width >= tileWidth, part.height >= rows, bits == 8,
                          (part.model == .gray) == (inPlane == 1) else { isComplete = false; continue }
                    content = []
                    for y in 0..<rows { for x in 0..<tileWidth { for channel in 0..<inPlane { content.append(channel < part.channels ? part.pixels[y * part.rowBytes + x * part.channels + channel] : 255) } } }
                default: return nil
                }
                if content.count < needed { isComplete = false; content += [UInt8](repeating: 0, count: needed - content.count) }
                // Numbers have the file's order; in the image the high byte is first.
                if bits == 16, data.isLittle { for at in stride(from: 0, to: needed - 1, by: 2) { content.swapAt(at, at + 1) } }
                if predictor == 2, bits >= 8 { undoDifferences(&content, rowBytes: rowBytes, rows: rows, samples: inPlane, bits: bits) }
                for y in 0..<min(rows, height - top) {
                    for x in 0..<min(tileWidth, width - left) {
                        let to = ((top + y) * width + left + x) * raster.pixelBytes
                        func sample(_ index: Int) -> Int {
                            let at = y * rowBytes
                            if bits == 16 { return Int(content[at + (x * inPlane + index) * 2]) << 8 | Int(content[at + (x * inPlane + index) * 2 + 1]) }
                            if bits == 8 { return Int(content[at + x * inPlane + index]) }
                            return Int(content[at + x * bits / 8]) >> (8 - bits - x * bits % 8) & most
                        }
                        func put(_ channel: Int, _ value: Int) {
                            guard channel < raster.channels else { return }
                            if raster.depth == 16 {
                                (raster.pixels[to + channel * 2], raster.pixels[to + channel * 2 + 1]) = (UInt8(value >> 8), UInt8(value & 255))
                            } else { raster.pixels[to + channel] = UInt8(value) }
                        }
                        if photometric == 3 {
                            let index = sample(0), count = palette.count / 3
                            if index < count { for channel in 0..<3 { put(channel, min(255, palette[channel * count + index] >> 8)) } }
                            put(3, 255)
                            continue
                        }
                        for index in 0..<inPlane {
                            let channel = plane + index
                            guard channel < colors || (hasAlpha && channel == colors) else { continue }
                            var value = sample(index)
                            if bits < 8 { value = value * 255 / most }
                            if photometric == 0 { value = (raster.depth == 16 ? 65535 : 255) - value }
                            put(channel, value)
                        }
                        if model == .rgb, !hasAlpha { put(3, raster.depth == 16 ? 65535 : 255) }
                    }
                }
            }
        }
        return (raster, isComplete)
    }

    /// Adds up numbers that were kept as differences from those on their left.
    private static func undoDifferences(_ content: inout [UInt8], rowBytes: Int, rows: Int, samples: Int, bits: Int) {
        for row in 0..<rows {
            let start = row * rowBytes
            if bits == 8 {
                for at in stride(from: samples, to: rowBytes, by: 1) { content[start + at] = content[start + at] &+ content[start + at - samples] }
            } else {
                for at in stride(from: samples * 2, to: rowBytes - 1, by: 2) {
                    let before = UInt16(content[start + at - samples * 2]) << 8 | UInt16(content[start + at - samples * 2 + 1])
                    let value = (UInt16(content[start + at]) << 8 | UInt16(content[start + at + 1])) &+ before
                    (content[start + at], content[start + at + 1]) = (UInt8(value >> 8), UInt8(value & 255))
                }
            }
        }
    }

    /// A strip that is a JPEG file, whose tables may be apart.
    private static func jpeg(_ data: [UInt8], tables: [UInt8]?) -> Raster? {
        var whole = data
        if let tables, tables.count > 4, data.count > 2 { whole = Array(tables.dropLast(2)) + data.dropFirst(2) }
        return JPEGFormat.read(whole)?.frames.first?.raster
    }

    // MARK: - Writing

    static func write(_ images: [ImageOutput]) -> [UInt8]? {
        var data: [UInt8] = [0x4d, 0x4d, 0, 42], link = 4
        data += [0, 0, 0, 0]
        for image in images {
            var raster = image.raster
            // QUIRK: colors with alpha are kept multiplied by it. Observed on macOS 27.0; the public test pins it.
            if raster.hasAlpha, raster.model == .rgb, !raster.isPremultiplied { raster = premultiplied(raster) }
            let samples = raster.model == .rgb && !raster.hasAlpha ? 3 : raster.channels
            var pixels: [UInt8] = []
            pixels.reserveCapacity(raster.width * raster.height * samples * raster.depth / 8)
            if samples == raster.channels { pixels = raster.pixels } else {
                for at in stride(from: 0, to: raster.pixels.count, by: raster.pixelBytes) { pixels += raster.pixels[at..<at + samples * raster.depth / 8] }
            }
            // Kinds of compression that aren't written are left out.
            var compression = image.properties["{TIFF}"]?["Compression"]?.whole ?? 1
            switch compression {
            case 5: pixels = compressCodes(pixels)
            case 8: pixels = Flate.compress(pixels)
            case 32773:
                let row = raster.width * samples * raster.depth / 8
                pixels = stride(from: 0, to: pixels.count, by: row).flatMap { packBits(Array(pixels[$0..<$0 + row])) }
            default: compression = 1
            }
            typealias Output = ExifDirectory.Output
            var own: [Output] = [
                .longs(0x100, [raster.width]), .longs(0x101, [raster.height]), .shorts(0x102, [Int](repeating: raster.depth, count: samples)),
                .shorts(0x103, [compression]), .shorts(0x106, [raster.model == .gray ? 1 : raster.model == .cmyk ? 5 : 2]), .longs(0x111, [data.count]),
                .shorts(0x112, [image.orientation ?? 1]), .shorts(0x115, [samples]), .longs(0x116, [raster.height]), .longs(0x117, [pixels.count]),
                .shorts(0x11c, [1]), .shorts(0x128, [2]),
            ]
            if raster.hasAlpha { own.append(.shorts(0x152, [raster.isPremultiplied ? 1 : 2])) }
            if let packet = image.packet(hasTags: true) { own.append(.raw(0x2bc, packet, type: 1)) }
            if let profile = image.profile { own.append(.raw(0x8773, profile)) }
            var tags = image.tags(withSize: false)
            if let record = NewsRecord.write(tags["{IPTC}"] ?? [:]) { own.append(.raw(0x83bb, record)) }
            data += pixels
            if data.count % 2 == 1 { data.append(0) }
            var builder = ByteBuilder()
            builder.bytes = data
            builder.patch(long: data.count, at: link)
            data = builder.bytes
            if tags["{Exif}"] != nil { tags["{Exif}"]!.merge(["PixelXDimension": .integer(raster.width), "PixelYDimension": .integer(raster.height)]) { $1 } }
            // The place of the next directory is behind the fields of this one.
            let start = data.count
            data += ExifDirectory.directories(tags, adding: own, at: start)
            link = start + 2 + (Int(data[start]) << 8 | Int(data[start + 1])) * 12
            if data.count % 2 == 1 { data.append(0) }
        }
        return data
    }

    private static func premultiplied(_ raster: Raster) -> Raster {
        var result = raster.eightBit
        for at in stride(from: 0, to: result.pixels.count, by: 4) {
            let alpha = Int(result.pixels[at + 3])
            for channel in 0..<3 { result.pixels[at + channel] = UInt8((Int(result.pixels[at + channel]) * alpha + 127) / 255) }
        }
        result.isPremultiplied = true
        return result
    }
}
