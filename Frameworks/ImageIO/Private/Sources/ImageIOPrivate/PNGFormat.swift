/// PNG files, as the W3C's specification describes them, animated ones included.
enum PNGFormat {
    private static let signature: [UInt8] = [137, 80, 78, 71, 13, 10, 26, 10]

    /// What the header says.
    private struct Header {
        let width: Int, height: Int, bits: Int, color: Int, isInterlaced: Bool

        init?(_ chunk: [UInt8]) {
            let data = ByteCursor(chunk)
            guard chunk.count >= 13, let width = data.long(0), let height = data.long(4), Raster.isPossible(width, height) else { return nil }
            (self.width, self.height, bits, color, isInterlaced) = (width, height, Int(chunk[8]), Int(chunk[9]), chunk[12] == 1)
            let allowed = [0: [1, 2, 4, 8, 16], 2: [8, 16], 3: [1, 2, 4, 8], 4: [8, 16], 6: [8, 16]]
            guard allowed[color]?.contains(bits) == true, chunk[10] == 0, chunk[11] == 0, chunk[12] < 2 else { return nil }
        }

        var samples: Int { [0: 1, 2: 3, 3: 1, 4: 2, 6: 4][color]! }
    }

    /// A frame of an animation.
    private struct FrameControl { var width: Int, height: Int, x: Int, y: Int, delay: Double, disposal: Int, isBlended: Bool, data: [UInt8] = [] }

    // MARK: - Reading

    static func read(_ data: [UInt8]) -> ImageFile? {
        let cursor = ByteCursor(data)
        var at = 8, header: Header?, palette: [UInt8] = [], transparency: [UInt8]?, pixels: [UInt8] = []
        var frame = ImageFrame(raster: nil), png: [String: PropertyValue] = [:], own: [String: PropertyValue] = [:]
        var controls: [FrameControl] = [], loops: Int?, isEnded = false, hasPixels = false, firstIsShown = false
        while !isEnded, let length = cursor.long(at), let kind = cursor.slice(at + 4, 4) {
            let name = String(decoding: kind, as: UTF8.self)
            let present = min(length, data.count - at - 8)
            // Pixels may be cut off; anything else has to be whole.
            guard present == length || name == "IDAT" else { break }
            let chunk = Array(data[at + 8..<at + 8 + present])
            let inside = ByteCursor(chunk)
            at += 12 + length
            if name != "IHDR", header == nil { break }
            switch name {
            case "IHDR":
                guard let read = Header(chunk) else { return ImageFile(type: ImageFormat.png, frames: []) }
                header = read
            case "PLTE": palette = chunk
            case "tRNS": transparency = chunk
            case "IDAT":
                pixels += chunk
                if !hasPixels, !controls.isEmpty { firstIsShown = true }
                hasPixels = true
            case "IEND": isEnded = true
            case "gAMA": png["Gamma"] = inside.long(0).map { .real(Double($0) / 100000) }
            case "cHRM": if chunk.count >= 32 { png["Chromaticities"] = .list((0..<8).map { .real(Double(inside.long($0 * 4)!) * 0.00001) }) }
            case "sRGB":
                frame.isSRGB = true
                png["sRGBIntent"] = inside.byte(0).map { .integer($0) }
            case "iCCP":
                if let end = chunk.firstIndex(of: 0), end + 2 <= chunk.count {
                    let profile = Flate.expand(Array(chunk[(end + 2)...]), limit: 1 << 24)
                    if profile.isComplete { frame.profile = profile.bytes }
                }
            case "pHYs":
                guard chunk.count >= 9, let x = inside.long(0), let y = inside.long(4) else { break }
                if chunk[8] == 1 {
                    (png["XPixelsPerMeter"], png["YPixelsPerMeter"]) = (.integer(x), .integer(y))
                    (own["DPIWidth"], own["DPIHeight"]) = (.real(Double(x) * 0.0254), .real(Double(y) * 0.0254))
                } else if y > 0 { png["PixelAspectRatio"] = .real(Double(x) / Double(y)) }
            case "tIME":
                guard chunk.count >= 7 else { break }
                func two(_ index: Int) -> String { (chunk[index] < 10 ? "0" : "") + String(chunk[index]) }
                png["ModificationTime"] = .text("\(inside.short(0)!)-\(two(2))-\(two(3))T\(two(4)):\(two(5)):\(two(6))")
            case "tEXt", "zTXt", "iTXt":
                guard let (key, value) = text(chunk, kind: name) else { break }
                if key == "XML:com.adobe.xmp" { frame.metadata = XMPPacket.read(value) }
                else if textKeys.contains(key) { png[key] = .text(value.decodedText) }
            case "eXIf": frame.properties.merge(ExifDirectory.read(chunk) ?? [:]) { $1 }
            case "acTL": loops = inside.long(4)
            case "fcTL":
                guard chunk.count >= 26, let width = inside.long(4), let height = inside.long(8), let x = inside.long(12), let y = inside.long(16),
                      let top = inside.short(20), let bottom = inside.short(22), let header, width > 0, height > 0,
                      x + width <= header.width, y + height <= header.height else { break }
                controls.append(FrameControl(width: width, height: height, x: x, y: y, delay: Double(top) / Double(bottom == 0 ? 100 : bottom),
                                             disposal: Int(chunk[24]), isBlended: chunk[25] == 1))
            case "fdAT": if !controls.isEmpty { controls[controls.count - 1].data += chunk.dropFirst(4) }
            default: break
            }
        }
        guard let header else { return ImageFile(type: ImageFormat.png, frames: []) }
        if frame.isSRGB {
            // QUIRK: a file that says it is sRGB is said to have its gamma and colors too. Observed on macOS 27.0; the public test pins it.
            if png["Gamma"] == nil { png["Gamma"] = .real(0.45455) }
            if png["Chromaticities"] == nil { png["Chromaticities"] = .list([31270, 32900, 64000, 33000, 30000, 60000, 15000, 6000].map { .real($0 * 0.00001) }) }
        }
        png["InterlaceType"] = .integer(header.isInterlaced ? 1 : 0)
        own["Depth"] = .integer(header.bits)
        if header.color == 3 { own["IsIndexed"] = .flag(true) }
        frame.fillResolution()
        frame.properties["", default: [:]].merge(own) { old, _ in old }
        frame.properties["{PNG}"] = png
        frame.fillProperties(isPNG: true)
        func raster(_ data: [UInt8], _ width: Int, _ height: Int) -> ImageFrame.Content? {
            decode(data, header, width: width, height: height, palette: palette, transparency: transparency)
        }
        if controls.count > 1 || (controls.count == 1 && !firstIsShown) {
            if firstIsShown { controls[0].data = pixels }
            return animation(controls, of: header, from: frame, loops: loops ?? 0, raster)
        }
        if hasPixels {
            let isGray = header.color == 0 || header.color == 4
            frame.shape = ImageShape(width: header.width, height: header.height, model: isGray ? .gray : .rgb, hasAlpha: header.color >= 4 || transparency != nil)
            frame.content = { [palette, transparency, pixels] in
                decode(pixels, header, width: header.width, height: header.height, palette: palette, transparency: transparency) ?? (nil, false)
            }
        } else { frame.content = { (nil, false) } }
        return ImageFile(type: ImageFormat.png, frames: [frame])
    }

    private static let textKeys: Set = ["Title", "Author", "Description", "Copyright", "Creation Time", "Software", "Disclaimer", "Warning", "Source", "Comment"]

    private static func text(_ chunk: [UInt8], kind: String) -> (key: String, value: [UInt8])? {
        guard let end = chunk.firstIndex(of: 0) else { return nil }
        let key = Array(chunk[..<end]).decodedText
        var rest = Array(chunk[(end + 1)...]), isCompressed = false
        if kind == "zTXt" {
            guard !rest.isEmpty else { return nil }
            (rest, isCompressed) = (Array(rest[1...]), true)
        } else if kind == "iTXt" {
            guard rest.count >= 2 else { return nil }
            isCompressed = rest[0] == 1
            rest = Array(rest[2...])
            // The language and the translated key.
            for _ in 0..<2 {
                guard let end = rest.firstIndex(of: 0) else { return nil }
                rest = Array(rest[(end + 1)...])
            }
        }
        return (key, isCompressed ? Flate.expand(rest, limit: 1 << 24).bytes : rest)
    }

    private static func animation(_ controls: [FrameControl], of header: Header, from first: ImageFrame, loops: Int,
                                  _ decode: ([UInt8], Int, Int) -> ImageFrame.Content?) -> ImageFile {
        var canvas = Canvas(header.width, header.height)
        var frames: [ImageFrame] = [], infos: [PropertyValue] = []
        for control in controls {
            var frame = first
            // QUIRK: one of the two went through a shorter kind of number. Observed on macOS 27.0; the public test pins it.
            frame.properties["{PNG}", default: [:]].merge(["DelayTime": .real(Double(Float(control.delay))), "UnclampedDelayTime": .real(control.delay)]) { $1 }
            infos.append(.table(["DelayTime": .real(control.delay)]))
            if let part = decode(control.data, control.width, control.height), let pixels = part.raster {
                let shown = canvas.show(pixels.straight, x: control.x, y: control.y, isBlended: control.isBlended,
                                        disposal: control.disposal == 1 ? .clear : control.disposal == 2 ? .restore : .keep)
                let image = ImageFrame(raster: shown, isComplete: part.isComplete)
                (frame.shape, frame.content) = (image.shape, image.content)
            } else { frame.content = { (nil, false) } }
            frames.append(frame)
        }
        return ImageFile(type: ImageFormat.png, frames: frames, properties: ["{PNG}": [
            "LoopCount": .integer(loops), "CanvasPixelWidth": .integer(header.width), "CanvasPixelHeight": .integer(header.height), "FrameInfo": .list(infos),
        ]])
    }

    /// The pixels of the compressed rows; those that are missing are clear.
    private static func decode(_ data: [UInt8], _ header: Header, width: Int, height: Int, palette: [UInt8],
                               transparency: [UInt8]?) -> ImageFrame.Content? {
        let depth = header.bits == 16 ? 16 : 8, bitsPerPixel = header.samples * header.bits
        let isGray = header.color == 0 || header.color == 4
        var raster = Raster(blank: width, height, model: isGray ? .gray : .rgb, hasAlpha: header.color >= 4 || transparency != nil, depth: depth)
        /// The passes of an interlaced image: where they start, and how far apart their pixels are.
        let passes = header.isInterlaced ? [(0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4), (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2)] : [(0, 0, 1, 1)]
        func size(_ pass: (Int, Int, Int, Int)) -> (columns: Int, rows: Int) {
            ((max(0, width - pass.0) + pass.2 - 1) / pass.2, (max(0, height - pass.1) + pass.3 - 1) / pass.3)
        }
        let needed = passes.reduce(0) { total, pass in
            let size = size(pass)
            return size.columns == 0 ? total : total + size.rows * ((size.columns * bitsPerPixel + 7) / 8 + 1)
        }
        let rows = Flate.expand(data, limit: needed).bytes
        // A file that was cut off has an image as soon as its pixels begin; one whose pixels are wrong has none.
        if rows.isEmpty { return data.count < 64 && needed > data.count ? (raster, false) : nil }
        let clear = transparency.map { data in stride(from: 0, to: data.count - 1, by: 2).map { Int(data[$0]) << 8 | Int(data[$0 + 1]) } } ?? []
        let pixelStep = max(1, bitsPerPixel / 8), most = 1 << header.bits - 1
        var at = 0
        for pass in passes {
            let (columns, count) = size(pass)
            guard columns > 0 else { continue }
            let length = (columns * bitsPerPixel + 7) / 8
            var before = [UInt8](repeating: 0, count: length)
            for row in 0..<count {
                guard at + 1 + length <= rows.count else { return (raster, false) }
                let filter = rows[at]
                var line = Array(rows[at + 1..<at + 1 + length])
                at += 1 + length
                unfilter(&line, filter, before, pixelStep)
                before = line
                let y = pass.1 + row * pass.3
                for column in 0..<columns {
                    let to = (y * width + pass.0 + column * pass.2) * raster.pixelBytes
                    func sample(_ index: Int) -> Int {
                        if header.bits == 16 { return Int(line[(column * header.samples + index) * 2]) << 8 | Int(line[(column * header.samples + index) * 2 + 1]) }
                        if header.bits == 8 { return Int(line[column * header.samples + index]) }
                        let bit = column * header.bits
                        return Int(line[bit / 8]) >> (8 - header.bits - bit % 8) & most
                    }
                    func put(_ channel: Int, _ value: Int) {
                        if depth == 16 {
                            raster.pixels[to + channel * 2] = UInt8(value >> 8)
                            raster.pixels[to + channel * 2 + 1] = UInt8(value & 255)
                        } else { raster.pixels[to + channel] = UInt8(value) }
                    }
                    let full = depth == 16 ? 65535 : 255
                    switch header.color {
                    case 0:
                        let value = sample(0)
                        put(0, header.bits < 8 ? value * 255 / most : value)
                        if raster.hasAlpha { put(1, clear.first == value ? 0 : full) }
                    case 2:
                        let values = (0..<3).map(sample)
                        for channel in 0..<3 { put(channel, values[channel]) }
                        put(3, raster.hasAlpha && values == clear ? 0 : full)
                    case 3:
                        let index = sample(0)
                        for channel in 0..<3 where index * 3 + channel < palette.count { put(channel, Int(palette[index * 3 + channel])) }
                        put(3, transparency.map { index < $0.count ? Int($0[index]) : 255 } ?? 255)
                    default: for channel in 0..<header.samples { put(channel, sample(channel)) }
                    }
                }
            }
        }
        return (raster, true)
    }

    private static func unfilter(_ line: inout [UInt8], _ filter: UInt8, _ before: [UInt8], _ step: Int) {
        for index in line.indices {
            let left = index >= step ? Int(line[index - step]) : 0, up = Int(before[index]), corner = index >= step ? Int(before[index - step]) : 0
            let guess: Int = switch filter {
            case 1: left
            case 2: up
            case 3: (left + up) / 2
            case 4: paeth(left, up, corner)
            default: 0
            }
            line[index] = line[index] &+ UInt8(guess)
        }
    }

    private static func paeth(_ left: Int, _ up: Int, _ corner: Int) -> Int {
        let guess = left + up - corner
        let (a, b, c) = (abs(guess - left), abs(guess - up), abs(guess - corner))
        return a <= b && a <= c ? left : b <= c ? up : corner
    }

    // MARK: - Writing

    private static func chunk(_ name: String, _ content: [UInt8]) -> [UInt8] {
        var data = ByteBuilder()
        data.long(content.count)
        let body = Array(name.utf8) + content
        data.bytes += body
        data.long(Int(Flate.crc(body)))
        return data.bytes
    }

    /// The compressed rows, each with the filter that leaves the least.
    private static func rows(_ raster: Raster, samples: Int) -> [UInt8] {
        let bytes = samples * raster.depth / 8, length = raster.width * bytes
        var output: [UInt8] = [], before = [UInt8](repeating: 0, count: length)
        output.reserveCapacity((length + 1) * raster.height)
        for y in 0..<raster.height {
            var line = [UInt8](repeating: 0, count: length)
            for x in 0..<raster.width {
                let from = y * raster.rowBytes + x * raster.pixelBytes
                for byte in 0..<bytes { line[x * bytes + byte] = raster.pixels[from + byte] }
            }
            var best: (filter: UInt8, line: [UInt8], weight: Int)?
            for filter in UInt8(0)...4 {
                var weight = 0
                var filtered = line
                for index in line.indices {
                    let left = index >= bytes ? Int(line[index - bytes]) : 0, up = Int(before[index]), corner = index >= bytes ? Int(before[index - bytes]) : 0
                    let guess = filter == 0 ? 0 : filter == 1 ? left : filter == 2 ? up : filter == 3 ? (left + up) / 2 : paeth(left, up, corner)
                    filtered[index] = line[index] &- UInt8(guess)
                    weight += abs(Int(Int8(bitPattern: filtered[index])))
                }
                if best == nil || weight < best!.weight { best = (filter, filtered, weight) }
            }
            output.append(best!.filter)
            output += best!.line
            before = line
        }
        return Flate.compress(output)
    }

    static func write(_ images: [ImageOutput], properties: PropertyGroups) -> [UInt8]? {
        var first = images[0]
        if first.raster.model == .cmyk { first.raster = first.raster.straight }
        if first.raster.isPremultiplied { first.raster = first.raster.straight }
        // The images of an animation have the same kind of pixels, and the size of the first.
        let rasters: [Raster] = images.count == 1 ? [first.raster] : images.map {
            var raster = $0.raster.straight.resized(width: first.raster.width, height: first.raster.height)
            if !raster.hasAlpha { raster = Raster(width: raster.width, height: raster.height, model: .rgb, hasAlpha: true, pixels: raster.pixels)! }
            return raster
        }
        let raster = rasters[0], isGray = raster.model == .gray
        let samples = isGray ? raster.channels : raster.hasAlpha ? 4 : 3
        var header = ByteBuilder()
        header.long(raster.width)
        header.long(raster.height)
        header.bytes += [UInt8(raster.depth), isGray ? (raster.hasAlpha ? 4 : 0) : (raster.hasAlpha ? 6 : 2), 0, 0, 0]
        var output = signature + chunk("IHDR", header.bytes)
        if !isGray, first.isSRGB { output += chunk("sRGB", [0]) } else if let profile = first.profile {
            output += chunk("iCCP", Array("ICC Profile".utf8) + [0, 0] + Flate.compress(profile))
        }
        if let resolution = first.resolution {
            var data = ByteBuilder()
            data.long(Int((resolution.x / 0.0254).rounded()))
            data.long(Int((resolution.y / 0.0254).rounded()))
            data.byte(1)
            output += chunk("pHYs", data.bytes)
        }
        if let exif = ExifDirectory.write(first.tags(withSize: true)) { output += chunk("eXIf", exif) }
        if let packet = first.packet() { output += chunk("iTXt", Array("XML:com.adobe.xmp".utf8) + [0, 0, 0, 0, 0] + packet) }
        for key in textKeys.sorted() where PropertyTags.tag(for: key, in: "{PNG}") == nil {
            if let text = first.properties["{PNG}"]?[key]?.plainText { output += chunk("iTXt", Array(key.utf8) + [0, 0, 0, 0, 0] + Array(text.utf8)) }
        }
        guard images.count > 1 else { return output + chunk("IDAT", rows(raster, samples: samples)) + chunk("IEND", []) }
        var control = ByteBuilder()
        control.long(images.count)
        control.long(max(0, properties["{PNG}"]?["LoopCount"]?.whole ?? 0))
        output += chunk("acTL", control.bytes)
        var sequence = 0
        for (index, raster) in rasters.enumerated() {
            let delay = images[index].properties["{PNG}"]?["DelayTime"]?.number ?? 0
            var data = ByteBuilder()
            data.long(sequence)
            data.long(raster.width)
            data.long(raster.height)
            data.long(0)
            data.long(0)
            data.short(Int(max(0, min(65, delay)) * 1000))
            data.short(1000)
            data.bytes += [0, 0]
            output += chunk("fcTL", data.bytes)
            sequence += 1
            let compressed = rows(raster, samples: samples)
            if index == 0 { output += chunk("IDAT", compressed); continue }
            var place = ByteBuilder()
            place.long(sequence)
            output += chunk("fdAT", place.bytes + compressed)
            sequence += 1
        }
        return output + chunk("IEND", [])
    }
}

/// What an animation shows, onto which each frame is put.
struct Canvas {
    /// What becomes of a frame before the next.
    enum Disposal { case keep, clear, restore }

    private var raster: Raster
    private var before: Raster?
    private var cleared: (x: Int, y: Int, width: Int, height: Int)?

    init(_ width: Int, _ height: Int) { raster = Raster(blank: width, height, model: .rgb, hasAlpha: true) }

    /// Puts a frame on the canvas and gives all of it.
    mutating func show(_ part: Raster, x: Int, y: Int, isBlended: Bool, disposal: Disposal) -> Raster {
        if let before { raster = before }
        if let cleared {
            for row in cleared.y..<min(raster.height, cleared.y + cleared.height) {
                for index in (row * raster.width + cleared.x) * 4..<(row * raster.width + min(raster.width, cleared.x + cleared.width)) * 4 { raster.pixels[index] = 0 }
            }
        }
        (before, cleared) = (disposal == .restore ? raster : nil, disposal == .clear ? (x, y, part.width, part.height) : nil)
        for row in 0..<min(part.height, max(0, raster.height - y)) {
            for column in 0..<min(part.width, max(0, raster.width - x)) {
                let from = (row * part.width + column) * 4, to = ((y + row) * raster.width + x + column) * 4
                let alpha = Int(part.pixels[from + 3])
                if !isBlended || alpha == 255 {
                    for channel in 0..<4 { raster.pixels[to + channel] = part.pixels[from + channel] }
                } else if alpha > 0 {
                    let under = Int(raster.pixels[to + 3]) * (255 - alpha) / 255, total = alpha + under
                    for channel in 0..<3 {
                        raster.pixels[to + channel] = UInt8((Int(part.pixels[from + channel]) * alpha + Int(raster.pixels[to + channel]) * under) / total)
                    }
                    raster.pixels[to + 3] = UInt8(total)
                }
            }
        }
        return raster
    }
}
