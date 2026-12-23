/// Files with an icon in many sizes, which start with "icns".
enum IconFamilyFormat {
    /// The kinds that hold a file of another format, with their sizes in pixels and how many of those are in a point.
    private static let files: [String: (side: Int, scale: Int)] = [
        "icp4": (16, 1), "icp5": (32, 1), "icp6": (64, 1), "ic07": (128, 1), "ic08": (256, 1), "ic09": (512, 1), "ic10": (1024, 2),
        "ic11": (32, 2), "ic12": (64, 2), "ic13": (256, 2), "ic14": (512, 2),
    ]
    /// The kinds that hold packed channels, and those of their alpha.
    private static let packed: [String: (side: Int, mask: String)] = ["is32": (16, "s8mk"), "il32": (32, "l8mk"), "ih32": (48, "h8mk"), "it32": (128, "t8mk")]
    /// The kinds with four packed channels, alpha first.
    private static let withAlpha: [String: (side: Int, scale: Int)] = ["ic04": (16, 1), "ic05": (32, 1)]

    /// Expands a channel's runs.
    private static func unpack(_ data: ArraySlice<UInt8>, count: Int) -> (bytes: [UInt8], next: Int)? {
        var output: [UInt8] = [], at = data.startIndex
        while output.count < count {
            guard at < data.endIndex else { return nil }
            let head = Int(data[at])
            at += 1
            if head >= 128 {
                guard at < data.endIndex else { return nil }
                output += [UInt8](repeating: data[at], count: head - 125)
                at += 1
            } else {
                guard at + head < data.endIndex else { return nil }
                output += data[at...at + head]
                at += head + 1
            }
        }
        return output.count == count ? (output, at) : nil
    }

    private static func pack(_ data: [UInt8]) -> [UInt8] {
        var output: [UInt8] = [], at = 0
        func run(_ at: Int) -> Int {
            var length = 1
            while length < 130, at + length < data.count, data[at + length] == data[at] { length += 1 }
            return length
        }
        while at < data.count {
            let length = run(at)
            if length >= 3 {
                output += [UInt8(length + 125), data[at]]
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

    static func read(_ data: [UInt8]) -> ImageFile? {
        let cursor = ByteCursor(data)
        var parts: [String: [UInt8]] = [:], order: [String] = [], at = 8
        while let kind = cursor.slice(at, 4), let length = cursor.long(at + 4), length >= 8, let content = cursor.slice(at + 8, length - 8) {
            let name = String(decoding: kind, as: UTF8.self)
            if parts.updateValue(content, forKey: name) == nil { order.append(name) }
            at += length
        }
        var found: [(frame: ImageFrame, info: [String: PropertyValue], side: Int)] = []
        for name in order {
            let content = parts[name]!
            var frame: ImageFrame?, scale = 1
            if let kind = files[name] {
                frame = ImageFormat.read(content)?.frames.first
                scale = kind.scale
            } else if let kind = packed[name] ?? withAlpha[name].map({ ($0.side, "") }) {
                let count = kind.side * kind.side
                // The biggest kind has four bytes before its channels, and the one with alpha its name.
                var rest = name == "it32" ? content.dropFirst(4) : withAlpha[name] != nil ? content.dropFirst(4) : content[...]
                var channels: [[UInt8]] = []
                if withAlpha[name] != nil, !content.starts(with: Array("ARGB".utf8)) { frame = ImageFormat.read(content)?.frames.first } else {
                    if rest.count == count * 4, packed[name] != nil {
                        // It may also not be packed.
                        let bytes = Array(rest)
                        channels = (1...3).map { channel in (0..<count).map { bytes[$0 * 4 + channel] } }
                    } else {
                        while channels.count < (kind.mask.isEmpty ? 4 : 3), let part = unpack(rest, count: count) { channels.append(part.bytes); rest = rest[part.next...] }
                    }
                    let alpha = kind.mask.isEmpty ? (channels.count == 4 ? channels.removeFirst() : nil) : parts[kind.mask].flatMap { $0.count == count ? $0 : nil }
                    if channels.count == 3 {
                        var raster = Raster(blank: kind.side, kind.side, model: .rgb, hasAlpha: true)
                        for index in 0..<count {
                            for channel in 0..<3 { raster.pixels[index * 4 + channel] = channels[channel][index] }
                            raster.pixels[index * 4 + 3] = alpha?[index] ?? 255
                        }
                        frame = ImageFrame(raster: raster)
                    }
                }
            } else { continue }
            guard var frame, let raster = frame.raster else { continue }
            let dots = Double(72 * scale)
            frame.isSRGB = frame.profile == nil
            // What a file inside says of itself goes before what its place says.
            frame.properties["", default: [:]].merge(["Depth": .integer(8), "DPIWidth": .real(dots), "DPIHeight": .real(dots)]) { old, _ in old }
            frame.properties[""]!["kCGImagePropertyICNSIndexSelector"] = .text(name)
            found.append((frame, ["IconType": .text(name), "PixelWidth": .integer(raster.width), "PixelHeight": .integer(raster.height),
                                  "DPIWidth": .integer(72 * scale), "DPIHeight": .integer(72 * scale)], raster.width))
        }
        return ImageFile(type: ImageFormat.icns, frames: found.map(\.frame), properties: ["{FileContents}": [
            "ImageCount": .integer(found.count), "Images": .list(found.map { .table($0.info) }),
        ]])
    }

    static func write(_ images: [ImageOutput]) -> [UInt8]? {
        var body = ByteBuilder(), contents = ByteBuilder()
        func add(_ name: String, _ content: [UInt8]) {
            contents.text(name)
            contents.long(content.count + 8)
            body.text(name)
            body.long(content.count + 8)
            body.bytes += content
        }
        for image in images {
            let raster = image.raster.straight
            guard raster.width == raster.height else { return nil }
            // QUIRK: only 144 dots an inch both ways are two to a point, and sizes that icons don't have at a scale aren't written: 16 at two, 64 and
            // 1024 at one. Observed on macOS 27.0; the public test pins it.
            let scale = image.resolution.map { $0.x == 144 && $0.y == 144 } == true ? 2 : 1
            if scale == 1, raster.width < 128, let (name, kind) = packed.first(where: { $0.value.side == raster.width }) {
                var content: [UInt8] = []
                for channel in 0..<3 { content += pack(stride(from: channel, to: raster.pixels.count, by: 4).map { raster.pixels[$0] }) }
                add(name, content)
                add(kind.mask, stride(from: 3, to: raster.pixels.count, by: 4).map { raster.pixels[$0] })
                continue
            }
            guard let name = files.first(where: { $0.value.side == raster.width && $0.value.scale == scale && !$0.key.hasPrefix("icp") })?.key,
                  let file = PNGFormat.write([image], properties: [:]) else { return nil }
            add(name, file)
        }
        var head = ByteBuilder()
        head.text("icns")
        head.long(body.bytes.count + contents.bytes.count + 16)
        head.text("TOC ")
        head.long(contents.bytes.count + 8)
        return head.bytes + contents.bytes + body.bytes
    }
}
