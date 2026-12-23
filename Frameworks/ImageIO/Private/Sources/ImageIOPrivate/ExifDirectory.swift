/// The directories of tags that Exif and TIFF share, read and written.
struct ExifDirectory {
    /// The types of values that properties have.
    enum ValueType { case text, byte, short, long, fraction, signedFraction, bytes }

    /// A tag that a property comes from.
    struct Entry {
        let number: Int, name: String, type: ValueType, isList: Bool, isVersion: Bool
        init(_ number: Int, _ name: String, _ type: ValueType, isList: Bool = false, isVersion: Bool = false) {
            (self.number, self.name, self.type, self.isList, self.isVersion) = (number, name, type, isList, isVersion)
        }
    }

    // The numbers and types are Exif 2.32's.

    static let tiffEntries = [
        Entry(0x103, "Compression", .short), Entry(0x106, "PhotometricInterpretation", .short), Entry(0x10d, "DocumentName", .text),
        Entry(0x10e, "ImageDescription", .text), Entry(0x10f, "Make", .text), Entry(0x110, "Model", .text), Entry(0x112, "Orientation", .short),
        Entry(0x11a, "XResolution", .fraction), Entry(0x11b, "YResolution", .fraction), Entry(0x11e, "XPosition", .fraction),
        Entry(0x11f, "YPosition", .fraction), Entry(0x128, "ResolutionUnit", .short), Entry(0x12d, "TransferFunction", .short, isList: true),
        Entry(0x131, "Software", .text), Entry(0x132, "DateTime", .text), Entry(0x13b, "Artist", .text), Entry(0x13c, "HostComputer", .text),
        Entry(0x13e, "WhitePoint", .fraction, isList: true), Entry(0x13f, "PrimaryChromaticities", .fraction, isList: true),
        Entry(0x142, "TileWidth", .long), Entry(0x143, "TileLength", .long), Entry(0x8298, "Copyright", .text),
    ]
    static let exifEntries = [
        Entry(0x829a, "ExposureTime", .fraction), Entry(0x829d, "FNumber", .fraction), Entry(0x8822, "ExposureProgram", .short),
        Entry(0x8824, "SpectralSensitivity", .text), Entry(0x8827, "ISOSpeedRatings", .short, isList: true), Entry(0x8828, "OECF", .bytes),
        Entry(0x8830, "SensitivityType", .short), Entry(0x8831, "StandardOutputSensitivity", .long), Entry(0x8832, "RecommendedExposureIndex", .long),
        Entry(0x8833, "ISOSpeed", .long), Entry(0x8834, "ISOSpeedLatitudeyyy", .long), Entry(0x8835, "ISOSpeedLatitudezzz", .long),
        Entry(0x9000, "ExifVersion", .bytes, isVersion: true), Entry(0x9003, "DateTimeOriginal", .text), Entry(0x9004, "DateTimeDigitized", .text),
        Entry(0x9010, "OffsetTime", .text), Entry(0x9011, "OffsetTimeOriginal", .text), Entry(0x9012, "OffsetTimeDigitized", .text),
        Entry(0x9101, "ComponentsConfiguration", .bytes, isList: true, isVersion: true), Entry(0x9102, "CompressedBitsPerPixel", .fraction),
        Entry(0x9201, "ShutterSpeedValue", .signedFraction), Entry(0x9202, "ApertureValue", .fraction), Entry(0x9203, "BrightnessValue", .signedFraction),
        Entry(0x9204, "ExposureBiasValue", .signedFraction), Entry(0x9205, "MaxApertureValue", .fraction), Entry(0x9206, "SubjectDistance", .fraction),
        Entry(0x9207, "MeteringMode", .short), Entry(0x9208, "LightSource", .short), Entry(0x9209, "Flash", .short), Entry(0x920a, "FocalLength", .fraction),
        Entry(0x9214, "SubjectArea", .short, isList: true), Entry(0x927c, "MakerNote", .bytes), Entry(0x9286, "UserComment", .bytes),
        Entry(0x9290, "SubsecTime", .text), Entry(0x9291, "SubsecTimeOriginal", .text), Entry(0x9292, "SubsecTimeDigitized", .text),
        Entry(0xa000, "FlashPixVersion", .bytes, isVersion: true), Entry(0xa001, "ColorSpace", .short), Entry(0xa002, "PixelXDimension", .long),
        Entry(0xa003, "PixelYDimension", .long), Entry(0xa004, "RelatedSoundFile", .text), Entry(0xa20b, "FlashEnergy", .fraction),
        Entry(0xa20c, "SpatialFrequencyResponse", .bytes), Entry(0xa20e, "FocalPlaneXResolution", .fraction), Entry(0xa20f, "FocalPlaneYResolution", .fraction),
        Entry(0xa210, "FocalPlaneResolutionUnit", .short), Entry(0xa214, "SubjectLocation", .short, isList: true), Entry(0xa215, "ExposureIndex", .fraction),
        Entry(0xa217, "SensingMethod", .short), Entry(0xa300, "FileSource", .bytes), Entry(0xa301, "SceneType", .bytes), Entry(0xa302, "CFAPattern", .bytes),
        Entry(0xa401, "CustomRendered", .short), Entry(0xa402, "ExposureMode", .short), Entry(0xa403, "WhiteBalance", .short),
        Entry(0xa404, "DigitalZoomRatio", .fraction), Entry(0xa405, "FocalLenIn35mmFilm", .short), Entry(0xa406, "SceneCaptureType", .short),
        Entry(0xa407, "GainControl", .short), Entry(0xa408, "Contrast", .short), Entry(0xa409, "Saturation", .short), Entry(0xa40a, "Sharpness", .short),
        Entry(0xa40b, "DeviceSettingDescription", .bytes), Entry(0xa40c, "SubjectDistRange", .short), Entry(0xa420, "ImageUniqueID", .text),
        Entry(0xa430, "CameraOwnerName", .text), Entry(0xa431, "BodySerialNumber", .text), Entry(0xa432, "LensSpecification", .fraction, isList: true),
        Entry(0xa433, "LensMake", .text), Entry(0xa434, "LensModel", .text), Entry(0xa435, "LensSerialNumber", .text),
        Entry(0xa460, "CompositeImage", .short), Entry(0xa461, "SourceImageNumberOfCompositeImage", .short, isList: true),
        Entry(0xa462, "SourceExposureTimesOfCompositeImage", .bytes), Entry(0xa500, "Gamma", .fraction),
    ]
    static let gpsEntries = [
        Entry(0, "GPSVersion", .byte, isList: true), Entry(1, "LatitudeRef", .text), Entry(2, "Latitude", .fraction), Entry(3, "LongitudeRef", .text),
        Entry(4, "Longitude", .fraction), Entry(5, "AltitudeRef", .byte), Entry(6, "Altitude", .fraction), Entry(7, "TimeStamp", .fraction),
        Entry(8, "Satellites", .text), Entry(9, "Status", .text), Entry(10, "MeasureMode", .text), Entry(11, "DOP", .fraction), Entry(12, "SpeedRef", .text),
        Entry(13, "Speed", .fraction), Entry(14, "TrackRef", .text), Entry(15, "Track", .fraction), Entry(16, "ImgDirectionRef", .text),
        Entry(17, "ImgDirection", .fraction), Entry(18, "MapDatum", .text), Entry(19, "DestLatitudeRef", .text), Entry(20, "DestLatitude", .fraction),
        Entry(21, "DestLongitudeRef", .text), Entry(22, "DestLongitude", .fraction), Entry(23, "DestBearingRef", .text), Entry(24, "DestBearing", .fraction),
        Entry(25, "DestDistanceRef", .text), Entry(26, "DestDistance", .fraction), Entry(27, "ProcessingMethod", .bytes), Entry(28, "AreaInformation", .bytes),
        Entry(29, "DateStamp", .text), Entry(30, "Differential", .short), Entry(31, "HPositioningError", .fraction),
    ]
    /// The values that are three fractions: degrees or hours, minutes and seconds.
    private static let sexagesimal: Set = ["Latitude", "Longitude", "DestLatitude", "DestLongitude", "TimeStamp"]

    // MARK: - Reading

    /// The field of a directory: its type, how many values it has, and where they are.
    struct Field { let type: Int, count: Int, at: Int }

    static func size(ofType type: Int) -> Int { [1: 1, 2: 1, 3: 2, 4: 4, 5: 8, 6: 1, 7: 1, 8: 2, 9: 4, 10: 8, 11: 4, 12: 8, 13: 4][type] ?? 0 }

    /// The fields of the directory at a place, and where the next one is.
    static func fields(_ data: ByteCursor, at start: Int) -> (fields: [Int: Field], next: Int)? {
        guard start > 0, let count = data.short(start) else { return nil }
        var fields: [Int: Field] = [:]
        for index in 0..<count {
            let at = start + 2 + index * 12
            guard let number = data.short(at), let type = data.short(at + 2), let values = data.long(at + 4) else { break }
            let bytes = size(ofType: type) * values
            guard bytes > 0, let place = bytes <= 4 ? at + 8 : data.long(at + 8), place + bytes <= data.bytes.count else { continue }
            fields[number] = Field(type: type, count: values, at: place)
        }
        return (fields, data.long(start + 2 + count * 12) ?? 0)
    }

    /// The numbers of a field.
    static func numbers(_ data: ByteCursor, _ field: Field) -> [Double] {
        (0..<field.count).compactMap { index in
            let at = field.at + index * size(ofType: field.type)
            func signed(_ value: Int?) -> Double? { value.map { Double(Int32(truncatingIfNeeded: $0)) } }
            switch field.type {
            case 1, 7: return data.byte(at).map(Double.init)
            case 6: return data.byte(at).map { Double(Int8(truncatingIfNeeded: $0)) }
            case 3: return data.short(at).map(Double.init)
            case 8: return data.short(at).map { Double(Int16(truncatingIfNeeded: $0)) }
            case 4, 13: return data.long(at).map(Double.init)
            case 9: return signed(data.long(at))
            case 5:
                guard let top = data.long(at), let bottom = data.long(at + 4) else { return nil }
                return bottom == 0 ? 0 : Double(top) / Double(bottom)
            case 10:
                guard let top = signed(data.long(at)), let bottom = signed(data.long(at + 4)) else { return nil }
                return bottom == 0 ? 0 : top / bottom
            case 11: return data.long(at).map { Double(Float(bitPattern: UInt32($0))) }
            case 12:
                guard let first = data.long(at), let second = data.long(at + 4) else { return nil }
                return Double(bitPattern: data.isLittle ? UInt64(second) << 32 | UInt64(first) : UInt64(first) << 32 | UInt64(second))
            default: return nil
            }
        }
    }

    private static func value(_ data: ByteCursor, _ field: Field, _ entry: Entry, inGPS: Bool) -> PropertyValue? {
        guard field.count <= 1 << 20, let bytes = data.slice(field.at, field.count * size(ofType: field.type)) else { return nil }
        if entry.name == "UserComment" {
            // The first eight bytes name the encoding.
            guard bytes.count > 8 else { return nil }
            let rest = Array(bytes[8...])
            if bytes.starts(with: Array("UNICODE".utf8)) {
                let units = stride(from: 0, to: rest.count - 1, by: 2).map { data.isLittle ? UInt16(rest[$0 + 1]) << 8 | UInt16(rest[$0]) : UInt16(rest[$0]) << 8 | UInt16(rest[$0 + 1]) }
                return .text(String(decoding: units.prefix { $0 != 0 }, as: UTF16.self))
            }
            return .text(rest.decodedText)
        }
        if entry.type == .text || field.type == 2 {
            var text = bytes.decodedText
            while text.last == " " { text.removeLast() }
            return .text(text)
        }
        if entry.type == .bytes {
            if inGPS { return .text((bytes.count > 8 ? Array(bytes[8...]) : bytes).decodedText) }
            // Versions are digits, such as "0232".
            if entry.isVersion { return .list(bytes.map { .integer(entry.isList ? Int($0) : Int($0) - 48) }.filter { $0.whole! >= 0 }) }
            return bytes.count == 1 ? .integer(Int(bytes[0])) : .bytes(bytes)
        }
        let numbers = numbers(data, field)
        guard !numbers.isEmpty else { return nil }
        if inGPS, sexagesimal.contains(entry.name), numbers.count == 3 {
            guard entry.name == "TimeStamp" else { return .real(numbers[0] + numbers[1] / 60 + numbers[2] / 3600) }
            func two(_ value: Double) -> String { (value < 10 ? "0" : "") + String(Int(value)) }
            return .text("\(two(numbers[0])):\(two(numbers[1])):\(two(numbers[2]))")
        }
        let isReal = entry.type == .fraction || entry.type == .signedFraction
        let values: [PropertyValue] = numbers.map { isReal ? .real($0) : .integer(Int($0)) }
        return entry.isList ? .list(values) : values[0]
    }

    static func properties(_ data: ByteCursor, _ fields: [Int: Field], _ entries: [Entry], inGPS: Bool = false) -> [String: PropertyValue] {
        var result: [String: PropertyValue] = [:]
        for entry in entries { if let field = fields[entry.number] { result[entry.name] = value(data, field, entry, inGPS: inGPS) } }
        return result
    }

    /// The properties of a block that starts like a TIFF file, or of the file's directory at a place.
    static func read(_ block: [UInt8], directory: Int? = nil) -> PropertyGroups? {
        guard block.count >= 8, block[0] == block[1], block[0] == 0x49 || block[0] == 0x4d else { return nil }
        let data = ByteCursor(block, isLittle: block[0] == 0x49)
        guard data.short(2) == 42, let start = directory ?? data.long(4), let (fields, _) = fields(data, at: start) else { return nil }
        var result: PropertyGroups = [:]
        func add(_ name: String, _ values: [String: PropertyValue]) { if !values.isEmpty { result[name] = values } }
        add("{TIFF}", properties(data, fields, tiffEntries))
        func inner(_ number: Int) -> [Int: Field]? {
            fields[number].flatMap { numbers(data, $0).first }.flatMap { self.fields(data, at: Int($0)) }?.fields
        }
        if let inside = inner(0x8769) { add("{Exif}", properties(data, inside, exifEntries)) }
        if let inside = inner(0x8825) { add("{GPS}", properties(data, inside, gpsEntries, inGPS: true)) }
        return result
    }

    // MARK: - Writing

    /// A field that is to be written.
    struct Output {
        let number: Int, type: Int, count: Int, bytes: [UInt8]

        static func shorts(_ number: Int, _ values: [Int], isLittle: Bool = false) -> Output {
            var data = ByteBuilder(isLittle: isLittle)
            values.forEach { data.short($0) }
            return Output(number: number, type: 3, count: values.count, bytes: data.bytes)
        }
        static func longs(_ number: Int, _ values: [Int]) -> Output {
            var data = ByteBuilder()
            values.forEach { data.long($0) }
            return Output(number: number, type: 4, count: values.count, bytes: data.bytes)
        }
        static func fractions(_ number: Int, _ values: [Double], isSigned: Bool = false) -> Output {
            var data = ByteBuilder()
            for value in values {
                let parts = PropertyTags.fraction(isSigned ? value : max(0, value))
                data.long(parts.top)
                data.long(parts.bottom)
            }
            return Output(number: number, type: isSigned ? 10 : 5, count: values.count, bytes: data.bytes)
        }
        static func text(_ number: Int, _ text: String) -> Output {
            Output(number: number, type: 2, count: text.utf8.count + 1, bytes: Array(text.utf8) + [0])
        }
        static func raw(_ number: Int, _ bytes: [UInt8], type: Int = 7) -> Output { Output(number: number, type: type, count: bytes.count, bytes: bytes) }
    }

    private static func output(_ entry: Entry, _ value: PropertyValue, inGPS: Bool) -> Output? {
        let numbers = value.elements.compactMap(\.number)
        if entry.name == "UserComment" {
            guard let text = value.plainText else { return nil }
            if text.utf8.allSatisfy({ $0 < 128 }) { return .raw(entry.number, Array("ASCII\0\0\0".utf8) + Array(text.utf8)) }
            return .raw(entry.number, Array("UNICODE\0".utf8) + text.utf16.flatMap { [UInt8($0 >> 8), UInt8($0 & 255)] })
        }
        if inGPS, sexagesimal.contains(entry.name) {
            if entry.name == "TimeStamp" {
                let parts = (value.plainText ?? "").split(separator: ":").compactMap { Double($0) }
                return parts.count == 3 ? .fractions(entry.number, parts) : nil
            }
            guard let degrees = numbers.first.map(abs) else { return nil }
            // Seconds are kept to a hundred thousandth, less than a millimeter on the ground.
            let seconds = (degrees * 3600 * 100_000).rounded() / 100_000
            let hours = (seconds / 3600).rounded(.down), minutes = ((seconds - hours * 3600) / 60).rounded(.down)
            return .fractions(entry.number, [hours, minutes, ((seconds - hours * 3600 - minutes * 60) * 100_000).rounded() / 100_000])
        }
        switch entry.type {
        case .text: return value.elements.compactMap(\.plainText).first.map { .text(entry.number, $0) }
        case .byte: return numbers.isEmpty ? nil : .raw(entry.number, numbers.map { UInt8(max(0, min(255, $0))) }, type: 1)
        case .short, .long:
            let most = entry.type == .short ? 65535.0 : 4294967295.0
            let values = (entry.isList ? numbers : Array(numbers.prefix(1))).map { Int(max(0, min(most, $0))) }
            return values.isEmpty ? nil : entry.type == .short ? .shorts(entry.number, values) : .longs(entry.number, values)
        case .fraction, .signedFraction:
            let values = entry.isList ? numbers : Array(numbers.prefix(1))
            return values.isEmpty ? nil : .fractions(entry.number, values, isSigned: entry.type == .signedFraction)
        case .bytes:
            if case .bytes(let bytes) = value { return bytes.isEmpty ? nil : .raw(entry.number, bytes) }
            if inGPS { return value.plainText.map { .raw(entry.number, Array("ASCII\0\0\0".utf8) + Array($0.utf8)) } }
            if entry.isVersion, !entry.isList, case .text(let text) = value { return .raw(entry.number, Array(text.utf8)) }
            return numbers.isEmpty ? nil : .raw(entry.number, numbers.map { UInt8(max(0, min(255, $0 + (entry.isVersion && !entry.isList ? 48 : 0)))) })
        }
    }

    static func outputs(_ values: [String: PropertyValue]?, _ entries: [Entry], inGPS: Bool = false) -> [Output] {
        entries.compactMap { entry in values?[entry.name].flatMap { output(entry, $0, inGPS: inGPS) } }
    }

    /// A directory at a place, with the values that don't fit in it behind it.
    static func directory(_ outputs: [Output], at start: Int, next: Int = 0) -> [UInt8] {
        let sorted = outputs.sorted { $0.number < $1.number }
        var head = ByteBuilder(), tail: [UInt8] = []
        let after = start + 2 + sorted.count * 12 + 4
        head.short(sorted.count)
        for field in sorted {
            head.short(field.number)
            head.short(field.type)
            head.long(field.count)
            if field.bytes.count <= 4 { head.bytes += field.bytes + [UInt8](repeating: 0, count: 4 - field.bytes.count) } else {
                head.long(after + tail.count)
                tail += field.bytes
                if tail.count % 2 == 1 { tail.append(0) }
            }
        }
        head.long(next)
        return head.bytes + tail
    }

    /// The directories of properties from a place in a file on, the main one first, with fields of the caller's in it.
    static func directories(_ properties: PropertyGroups, adding own: [Output] = [], at start: Int, next: Int = 0) -> [UInt8] {
        let taken = Set(own.map(\.number))
        var main = outputs(properties["{TIFF}"], tiffEntries).filter { !taken.contains($0.number) } + own
        let exif = outputs(properties["{Exif}"], exifEntries), gps = outputs(properties["{GPS}"], gpsEntries, inGPS: true)
        if !exif.isEmpty { main.append(.longs(0x8769, [0])) }
        if !gps.isEmpty { main.append(.longs(0x8825, [0])) }
        // The main one's length doesn't depend on where the others are.
        let exifStart = start + directory(main, at: start).count
        let exifBytes = exif.isEmpty ? [] : directory(exif, at: exifStart)
        let gpsStart = exifStart + exifBytes.count
        main = main.map { $0.number == 0x8769 ? .longs(0x8769, [exifStart]) : $0.number == 0x8825 ? .longs(0x8825, [gpsStart]) : $0 }
        return directory(main, at: start, next: next) + exifBytes + (gps.isEmpty ? [] : directory(gps, at: gpsStart))
    }

    /// A block that starts like a TIFF file, with everything that properties have for it; nil when that is nothing.
    static func write(_ properties: PropertyGroups) -> [UInt8]? {
        guard !outputs(properties["{TIFF}"], tiffEntries).isEmpty || !outputs(properties["{Exif}"], exifEntries).isEmpty
                || !outputs(properties["{GPS}"], gpsEntries, inGPS: true).isEmpty else { return nil }
        return [0x4d, 0x4d, 0, 42, 0, 0, 0, 8] + directories(properties, at: 8)
    }
}
