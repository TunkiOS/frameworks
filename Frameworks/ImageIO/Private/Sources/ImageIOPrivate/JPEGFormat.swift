import JPEG

/// JPEG files: their segments, as T.81 and JFIF describe them. The pixels are the work of swift-jpeg.
enum JPEGFormat {
    private static let exifName = Array("Exif\0\0".utf8), xmpName = Array("http://ns.adobe.com/xap/1.0/\0".utf8), profileName = Array("ICC_PROFILE\0".utf8)
    private static let photoshopName = Array("Photoshop 3.0\0".utf8)

    /// A part of a file before its pixels: its marker, where it starts, and what it holds.
    struct Segment { let marker: UInt8, start: Int, content: [UInt8] }

    /// The segments up to the first pixels, and where those start; the place is nil when the file ends before.
    static func segments(_ data: [UInt8]) -> (segments: [Segment], pixels: Int?) {
        let cursor = ByteCursor(data)
        var segments: [Segment] = [], at = 2
        while let first = cursor.byte(at), first == 0xff, let marker = cursor.byte(at + 1) {
            if marker == 0xff { at += 1; continue }
            if marker == 0xda { return (segments, at) }
            if marker == 0xd9 { break }
            guard let length = cursor.short(at + 2), length >= 2, let content = cursor.slice(at + 4, length - 2) else { break }
            segments.append(Segment(marker: UInt8(marker), start: at, content: content))
            at += 2 + length
        }
        return (segments, nil)
    }

    private static func isFrame(_ marker: UInt8) -> Bool { (0xc0...0xcf).contains(marker) && ![0xc4, 0xc8, 0xcc].contains(marker) }

    // MARK: - Reading

    static func read(_ data: [UInt8]) -> ImageFile? {
        let (segments, pixels) = segments(data)
        guard let header = segments.first(where: { isFrame($0.marker) }), header.content.count >= 6 else { return ImageFile(type: ImageFormat.jpeg, frames: []) }
        var frame = ImageFrame(raster: nil), own: [String: PropertyValue] = ["Depth": .integer(Int(header.content[0]))]
        var profile: [Int: [UInt8]] = [:]
        for segment in segments {
            let content = segment.content
            switch segment.marker {
            case 0xe0 where content.starts(with: Array("JFIF\0".utf8)) && content.count >= 12:
                let inside = ByteCursor(content), unit = Int(content[7]), x = inside.short(8)!, y = inside.short(10)!
                frame.properties["{JFIF}"] = [
                    // The minor version's digits are apart: 1.01 and 1.02.
                    "JFIFVersion": .list([.integer(Int(content[5])), .integer(Int(content[6]) / 10), .integer(Int(content[6]) % 10)]),
                    "DensityUnit": .integer(unit), "XDensity": .integer(x), "YDensity": .integer(y),
                ]
                if unit == 1 || unit == 2, x > 0, y > 0 {
                    let scale = unit == 2 ? 2.54 : 1
                    (own["DPIWidth"], own["DPIHeight"]) = (.real(Double(x) * scale), .real(Double(y) * scale))
                }
            case 0xe1 where content.starts(with: exifName):
                frame.properties.merge(ExifDirectory.read(Array(content[exifName.count...])) ?? [:]) { old, _ in old }
            case 0xe1 where content.starts(with: xmpName): frame.metadata = XMPPacket.read(Array(content[xmpName.count...]))
            case 0xe2 where content.starts(with: profileName) && content.count > 14: profile[Int(content[12])] = Array(content[14...])
            case 0xed where content.starts(with: photoshopName):
                let values = NewsRecord.read(resources: Array(content[photoshopName.count...]))
                if !values.isEmpty { frame.properties["{IPTC}"] = values }
            default: break
            }
        }
        if header.marker == 0xc2 { frame.properties["{JFIF}", default: [:]]["IsProgressive"] = .flag(true) }
        if !profile.isEmpty { frame.profile = profile.sorted { $0.key < $1.key }.flatMap(\.value) }
        frame.fillResolution()
        frame.properties["", default: [:]].merge(own) { old, _ in old }
        frame.fillProperties()
        let size = ByteCursor(header.content), kinds: [Int: PixelModel] = [1: .gray, 3: .rgb, 4: .cmyk]
        if pixels != nil, let height = size.short(1), let width = size.short(3), Raster.isPossible(width, height), let model = kinds[Int(header.content[5])] {
            frame.shape = ImageShape(width: width, height: height, model: model, hasAlpha: false)
            frame.content = { decode(data, segments) }
        } else { frame.content = { (nil, false) } }
        return ImageFile(type: ImageFormat.jpeg, frames: [frame])
    }

    /// Reads the pixels. A file that was cut off is ended, so that what there is of it is shown.
    private static func decode(_ data: [UInt8], _ segments: [Segment]) -> ImageFrame.Content {
        if let raster = decode(whole: data, segments) { return (raster, true) }
        return (decode(whole: data + [0xff, 0xd9], segments), false)
    }

    private static func decode(whole data: [UInt8], _ segments: [Segment]) -> Raster? {
        var stream = data
        guard let image = try? JPEG.Data.Rectangular<JPEG.Common>.decompress(stream: &stream) else { return nil }
        let shift = max(0, image.layout.format.precision - 8)
        func small(_ value: UInt16) -> UInt8 { UInt8(min(255, value >> shift)) }
        switch image.layout.format {
        case .y:
            return Raster(width: image.width, height: image.height, model: .gray, hasAlpha: false, pixels: image.values.map(small))
        case .rgb, .ycc:
            var pixels = [UInt8](repeating: 255, count: image.width * image.height * 4)
            // Three numbers are inks of light when Adobe's segment says so.
            let isPlain = adobeTransform(segments) == 0
            if shift == 0, !isPlain {
                for (index, pixel) in image.unpack(as: JPEG.RGB.self).enumerated() {
                    (pixels[index * 4], pixels[index * 4 + 1], pixels[index * 4 + 2]) = (pixel.r, pixel.g, pixel.b)
                }
            } else {
                for index in 0..<image.width * image.height {
                    let (a, b, c) = (small(image.values[index * 3]), small(image.values[index * 3 + 1]), small(image.values[index * 3 + 2]))
                    let color = isPlain ? JPEG.RGB(a, b, c) : JPEG.YCbCr(y: a, cb: b, cr: c).rgb
                    (pixels[index * 4], pixels[index * 4 + 1], pixels[index * 4 + 2]) = (color.r, color.g, color.b)
                }
            }
            return Raster(width: image.width, height: image.height, model: .rgb, hasAlpha: false, pixels: pixels)
        case .nonconforming(let keys, _):
            guard keys.count == 4 else { return nil }
            let transform = adobeTransform(segments)
            var pixels = image.values.map(small)
            for at in stride(from: 0, to: pixels.count, by: 4) {
                if transform == 2 {
                    let color = JPEG.YCbCr(y: pixels[at], cb: pixels[at + 1], cr: pixels[at + 2]).rgb
                    (pixels[at], pixels[at + 1], pixels[at + 2]) = (color.r, color.g, color.b)
                }
                // Adobe's files have the inks the other way round.
                if transform != nil { for channel in 0..<4 { pixels[at + channel] = 255 - pixels[at + channel] } }
            }
            return Raster(width: image.width, height: image.height, model: .cmyk, hasAlpha: false, pixels: pixels)
        }
    }

    private static func adobeTransform(_ segments: [Segment]) -> UInt8? {
        segments.first { $0.marker == 0xee && $0.content.count >= 12 && $0.content.starts(with: Array("Adobe".utf8)) }?.content[11]
    }

    // MARK: - Writing

    private static func segment(_ marker: UInt8, _ content: [UInt8]) -> [UInt8] {
        guard content.count <= 65533 else { return [] }
        return [0xff, marker, UInt8((content.count + 2) >> 8), UInt8((content.count + 2) & 255)] + content
    }

    /// The segments that say things of an image, from the start of the file on.
    private static func head(_ image: ImageOutput) -> [UInt8] {
        var output: [UInt8] = [0xff, 0xd8]
        // QUIRK: the density is written without a unit, 72 when nothing is known; Exif has the real one. Observed on macOS 27.0; the public
        // test pins it.
        func density(_ value: Double?) -> [UInt8] { let whole = Int(max(1, min(65535, (value ?? 72).rounded()))); return [UInt8(whole >> 8), UInt8(whole & 255)] }
        output += segment(0xe0, Array("JFIF\0".utf8) + [1, 1, 0] + density(image.resolution?.x) + density(image.resolution?.y) + [0, 0])
        let tags = image.tags(withSize: true)
        if let exif = ExifDirectory.write(tags) { output += segment(0xe1, exifName + exif) }
        if let record = NewsRecord.write(tags["{IPTC}"] ?? [:]) { output += segment(0xed, photoshopName + NewsRecord.resource(record)) }
        if let packet = image.packet(hasTags: true) { output += segment(0xe1, xmpName + packet) }
        if !image.isSRGB, let profile = image.profile {
            let parts = stride(from: 0, to: profile.count, by: 65519).map { Array(profile[$0..<min(profile.count, $0 + 65519)]) }
            if parts.count < 256 {
                for (index, part) in parts.enumerated() { output += segment(0xe2, profileName + [UInt8(index + 1), UInt8(parts.count)] + part) }
            }
        }
        return output
    }

    static func write(_ image: ImageOutput) -> [UInt8]? {
        let raster = image.raster.flattened().eightBit, isGray = raster.model == .gray
        guard raster.width <= 65535, raster.height <= 65535 else { return nil }
        let values: [UInt16]
        let format: JPEG.Common, sampling: [JPEG.Component.Sampling], selectors: [JPEG.Table.Quantization.Key]
        if isGray {
            (values, format, sampling, selectors) = (raster.pixels.map { UInt16($0) }, .y(1, precision: 8), [.init(x: 1, y: 1)], [0])
        } else {
            let source = raster.straight
            var samples = [UInt16](repeating: 0, count: raster.width * raster.height * 3)
            for index in 0..<raster.width * raster.height {
                let color = JPEG.YCbCr(JPEG.RGB(source.pixels[index * 4], source.pixels[index * 4 + 1], source.pixels[index * 4 + 2]))
                (samples[index * 3], samples[index * 3 + 1], samples[index * 3 + 2]) = (UInt16(color.y), UInt16(color.cb), UInt16(color.cr))
            }
            // The colors are kept at half the size, but not where every one was asked for.
            let step = image.quality >= 0.9 ? 1 : 2
            (values, format, sampling, selectors) = (samples, .ycc(1, 2, 3, precision: 8), [.init(x: step, y: step), .init(x: 1, y: 1), .init(x: 1, y: 1)], [0, 1, 1])
        }
        var stream: [UInt8] = []
        let quality = Int((max(0, min(1, image.quality)) * 100).rounded())
        guard let layout = try? JPEG.Layout<JPEG.Common>(format: format, process: .baseline, width: raster.width, height: raster.height,
                                                         sampling: sampling, selectors: selectors),
              (try? JPEG.Data.Rectangular(layout: layout, values: values).compress(stream: &stream, quality: max(1, quality))) != nil else { return nil }
        return replaceHead(of: stream, with: head(image))
    }

    /// The file with other segments in place of those that programs put into it. The others are needed to read the pixels.
    private static func replaceHead(of data: [UInt8], with head: [UInt8]) -> [UInt8]? {
        let (segments, pixels) = segments(data)
        guard let pixels else { return nil }
        let kept = segments.filter { !(0xe0...0xef).contains($0.marker) && $0.marker != 0xfe }
        return head + kept.flatMap { [0xff, $0.marker, UInt8(($0.content.count + 2) >> 8), UInt8(($0.content.count + 2) & 255)] + $0.content } + data[pixels...]
    }

    /// The same pixels, to the byte, with other metadata; `image` has it, and what of its raster is asked for is only the size.
    static func rewrite(_ data: [UInt8], as image: ImageOutput) -> [UInt8]? {
        let segments = segments(data).segments
        guard let changed = replaceHead(of: data, with: head(image)) else { return nil }
        // Adobe's segment says how the colors are to be read.
        guard let adobe = segments.first(where: { $0.marker == 0xee }) else { return changed }
        return Array(changed[..<2]) + segment(0xee, adobe.content) + changed[2...]
    }
}

/// The records of the news agencies' older standard, IPTC-IIM, inside Photoshop's resources.
enum NewsRecord {
    /// The names of the second record's fields by their numbers, and which can come many times.
    private static let names: [Int: (name: String, isList: Bool)] = [
        3: ("ObjectTypeReference", false), 4: ("ObjectAttributeReference", true), 5: ("ObjectName", false), 7: ("EditStatus", false), 10: ("Urgency", false),
        12: ("SubjectReference", true), 15: ("Category", false), 20: ("SupplementalCategory", true), 22: ("FixtureIdentifier", false), 25: ("Keywords", true),
        26: ("ContentLocationCode", true), 27: ("ContentLocationName", true), 30: ("ReleaseDate", false), 35: ("ReleaseTime", false),
        37: ("ExpirationDate", false), 38: ("ExpirationTime", false), 40: ("SpecialInstructions", false), 42: ("ActionAdvised", false),
        45: ("ReferenceService", true), 47: ("ReferenceDate", true), 50: ("ReferenceNumber", true), 55: ("DateCreated", false), 60: ("TimeCreated", false),
        62: ("DigitalCreationDate", false), 63: ("DigitalCreationTime", false), 65: ("OriginatingProgram", false), 70: ("ProgramVersion", false),
        75: ("ObjectCycle", false), 80: ("Byline", true), 85: ("BylineTitle", true), 90: ("City", false), 92: ("SubLocation", false),
        95: ("Province/State", false), 100: ("Country/PrimaryLocationCode", false), 101: ("Country/PrimaryLocationName", false),
        103: ("OriginalTransmissionReference", false), 105: ("Headline", false), 110: ("Credit", false), 115: ("Source", false), 116: ("CopyrightNotice", false),
        118: ("Contact", true), 120: ("Caption/Abstract", false), 122: ("Writer/Editor", true), 130: ("ImageType", false), 131: ("ImageOrientation", false),
        135: ("LanguageIdentifier", false),
    ]

    /// The record with those of the properties that it has fields for; nil when there are none.
    static func write(_ values: [String: PropertyValue]) -> [UInt8]? {
        // The first says that the text is UTF-8, the second which version of the standard this is.
        var output: [UInt8] = [0x1c, 1, 90, 0, 3, 0x1b, 0x25, 0x47, 0x1c, 2, 0, 0, 2, 0, 2]
        let start = output.count
        for (number, field) in names.sorted(by: { $0.key < $1.key }) {
            guard let value = values[field.name] else { continue }
            for text in value.plainText.map({ [$0] }) ?? value.elements.compactMap(\.plainText) {
                let bytes = Array(text.utf8)
                guard bytes.count < 0x8000 else { continue }
                output += [0x1c, 2, UInt8(number), UInt8(bytes.count >> 8), UInt8(bytes.count & 255)] + bytes
            }
        }
        return output.count > start ? output : nil
    }

    /// A record as one of Photoshop's resources.
    static func resource(_ record: [UInt8]) -> [UInt8] {
        var builder = ByteBuilder()
        builder.text("8BIM")
        builder.short(0x404)
        builder.short(0)
        builder.long(record.count)
        return builder.bytes + record + (record.count % 2 == 1 ? [0] : [])
    }

    static func read(resources: [UInt8]) -> [String: PropertyValue] {
        let cursor = ByteCursor(resources)
        var at = 0
        while cursor.has("8BIM", at: at), let number = cursor.short(at + 4), let name = cursor.byte(at + 6) {
            let content = at + 6 + (name + 2) / 2 * 2
            guard let length = cursor.long(content), let bytes = cursor.slice(content + 4, length) else { break }
            if number == 0x404 { return read(records: bytes) }
            at = content + 4 + (length + 1) / 2 * 2
        }
        return [:]
    }

    static func read(records: [UInt8]) -> [String: PropertyValue] {
        let cursor = ByteCursor(records)
        var result: [String: PropertyValue] = [:], at = 0
        while cursor.byte(at) == 0x1c, let record = cursor.byte(at + 1), let number = cursor.byte(at + 2), let length = cursor.short(at + 3),
              length < 0x8000, let bytes = cursor.slice(at + 5, length) {
            at += 5 + length
            guard record == 2, let field = names[number] else { continue }
            let text = PropertyValue.text(bytes.decodedText)
            if field.isList { result[field.name] = .list((result[field.name]?.elements ?? []) + [text]) } else { result[field.name] = text }
        }
        return result
    }
}
