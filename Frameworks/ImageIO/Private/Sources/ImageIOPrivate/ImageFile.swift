/// What is known of an image before its pixels are read.
public struct ImageShape: Equatable, Sendable {
    public var width: Int, height: Int, model: PixelModel, hasAlpha: Bool
}

/// One of a file's images.
public struct ImageFrame: Sendable {
    /// The pixels, and whether all of them are there.
    public typealias Content = (raster: Raster?, isComplete: Bool)

    /// The size and the kind of the pixels; nil until the first of them is there.
    public var shape: ImageShape?
    /// Reads the pixels, which takes its time whenever it is called.
    public var content: @Sendable () -> Content
    /// What the file says of the image, apart from what comes from the pixels.
    public var properties: PropertyGroups = [:]
    /// The ICC profile of the colors, and whether they are sRGB without one.
    public var profile: [UInt8]?
    public var isSRGB = false
    /// The metadata of the file's packet.
    public var metadata: MetadataTree?

    /// An image whose pixels are read already.
    public init(raster: Raster?, isComplete: Bool = true) {
        content = { (raster, isComplete) }
        shape = raster.map { ImageShape(width: $0.width, height: $0.height, model: $0.model, hasAlpha: $0.hasAlpha) }
    }

    /// The pixels; nil when they aren't there yet or can't be read.
    public var raster: Raster? { content().raster }
    /// Whether all of the image can be read.
    public var isComplete: Bool { content().isComplete }

    /// The whole of the image's metadata: what the packet says, and what the properties say in its terms.
    public var allMetadata: MetadataTree {
        var tree = metadata ?? MetadataTree()
        for tag in PropertyTags.metadata(for: properties).tags {
            // The file's own tags are nearer to its pixels than the packet, whose values may have any form.
            if let known = tree.tag(tag.prefix, tag.name), known.kind == tag.kind, !tag.prefix.hasPrefix("exif"), tag.prefix != "tiff" { continue }
            tree.put(tag)
        }
        return tree
    }

    /// Adds what the metadata says to the properties, where they don't say it already.
    mutating func fillProperties(isPNG: Bool = false) {
        var known = metadata ?? MetadataTree()
        for tag in PropertyTags.metadata(for: properties.filter { $0.key != "{PNG}" }).tags where known.tag(tag.prefix, tag.name) == nil {
            // Only what is said for people is repeated under the other names.
            if ["dc", "photoshop", "xmp"].contains(tag.prefix) { known.put(tag) }
        }
        // QUIRK: IPTC's properties come from its own record and from the packet, not from Exif's tags. Only its dates do, which are then said
        // instead of the record's, but only in files that have a record. And a comment of Exif's isn't one of PNG's. Observed on macOS 27.0;
        // the public test pins it.
        let dates = ["DateCreated", "TimeCreated", "DigitalCreationDate", "DigitalCreationTime"], hasRecord = properties["{IPTC}"] != nil
        var found = PropertyTags.properties(for: known, includingPNG: isPNG)
        let derived = found["{IPTC}"] ?? [:]
        found["{IPTC}"] = metadata.flatMap { PropertyTags.properties(for: $0)["{IPTC}"] }?.filter { !dates.contains($0.key) }
        found["{PNG}"]?["Comment"] = nil
        for (group, values) in found where !values.isEmpty { properties[group, default: [:]].merge(values) { old, _ in old } }
        if hasRecord { for name in dates { if let value = derived[name] { properties["{IPTC}"]![name] = value } } }
        guard properties[""]?["Orientation"] == nil, let orientation = properties["{TIFF}"]?["Orientation"]?.whole else { return }
        if (1...8).contains(orientation) { properties["", default: [:]]["Orientation"] = .integer(orientation) }
    }

    /// Takes the dots per inch from what TIFF's tags say.
    mutating func fillResolution() {
        guard let tags = properties["{TIFF}"], let x = tags["XResolution"]?.number, let y = tags["YResolution"]?.number, x > 0, y > 0,
              let unit = Optional(tags["ResolutionUnit"]?.whole ?? 2), unit != 1 else { return }
        properties["", default: [:]]["DPIWidth"] = .real(unit == 3 ? x * 2.54 : x)
        properties["", default: [:]]["DPIHeight"] = .real(unit == 3 ? y * 2.54 : y)
    }
}

/// What was read of a file.
public struct ImageFile: Sendable {
    /// The file's type, a uniform type identifier.
    public let type: String
    public var frames: [ImageFrame]
    /// What the file says of all its images.
    public var properties: PropertyGroups = [:]

    init(type: String, frames: [ImageFrame], properties: PropertyGroups = [:]) {
        (self.type, self.frames, self.properties) = (type, frames, properties)
    }
}

/// An image that is to be written.
public struct ImageOutput: Sendable {
    public var raster: Raster
    /// What is to be said of it.
    public var properties: PropertyGroups = [:]
    public var metadata: MetadataTree?
    public var profile: [UInt8]?
    public var isSRGB = false
    /// Whether Exif is to say that they are sRGB.
    public var saysColorSpace = false
    /// How well a format that loses something keeps it, from 0 to 1.
    public var quality = 0.75
    /// Whether no packet of metadata is written.
    public var excludesPacket = false

    public init(raster: Raster) { self.raster = raster }

    /// An image of a file, with everything that is known of it, and its pixels.
    public init(raster: Raster, of frame: ImageFrame) {
        self.raster = raster
        (properties, metadata, profile, isSRGB) = (frame.properties, frame.metadata, frame.profile, frame.isSRGB || frame.profile == nil)
    }

    /// Puts other metadata in the place of all that the image has; the resolution stays.
    public mutating func replaceMetadata(_ tree: MetadataTree) {
        properties = ["": (properties[""] ?? [:]).filter { $0.key.hasPrefix("DPI") }]
        metadata = tree
    }

    /// Says which side is up, wherever that is said.
    public mutating func setOrientation(_ orientation: Int) {
        properties["", default: [:]]["Orientation"] = .integer(orientation)
        properties["{TIFF}", default: [:]]["Orientation"] = .integer(orientation)
        _ = metadata?.remove(at: "tiff:Orientation")
    }

    /// Says when the picture was taken, wherever that is said.
    public mutating func setDate(_ date: String) {
        properties["{Exif}", default: [:]].merge(["DateTimeOriginal": .text(date), "DateTimeDigitized": .text(date)]) { $1 }
        for name in ["DateCreated", "TimeCreated", "DigitalCreationDate", "DigitalCreationTime"] { properties["{IPTC}"]?[name] = nil }
        for path in ["photoshop:DateCreated", "xmp:CreateDate"] { _ = metadata?.remove(at: path) }
    }

    /// Says something else of the image, or nothing for nil; what the metadata says of the same is gone.
    public mutating func set(_ value: PropertyValue?, for name: String, in group: String = "") {
        if value != nil || properties[group] != nil { properties[group, default: [:]][name] = value }
        if group.isEmpty, name == "Orientation" { _ = metadata?.remove(at: "tiff:Orientation") }
        if let place = PropertyTags.path(for: name, in: group) { _ = metadata?.remove(at: "\(place.prefix):\(place.name)") }
    }

    /// Takes away a dictionary of properties, with what the metadata says of the same.
    public mutating func remove(group: String) {
        for (name, tag) in PropertyTags.groups.first(where: { $0.name == group })?.tags ?? [:] where metadata?.tag(tag.prefix, tag.name) != nil {
            set(nil, for: name, in: group)
        }
        properties[group] = nil
    }

    /// Takes away where the picture was taken.
    public mutating func removePlace() {
        properties["{GPS}"] = nil
        for tag in metadata?.tags ?? [] where tag.prefix == "exif" && tag.name.hasPrefix("GPS") { _ = metadata?.remove(at: "exif:\(tag.name)") }
    }

    /// The dots per inch, when both are known.
    var resolution: (x: Double, y: Double)? {
        guard let own = properties[""] else { return nil }
        let x = own["DPIWidth"]?.number, y = own["DPIHeight"]?.number
        guard let first = x ?? y, first > 0, let second = y ?? x, second > 0 else { return nil }
        return (first, second)
    }

    /// The orientation that was given, for the image or among TIFF's tags.
    var orientation: Int? {
        (properties[""]?["Orientation"] ?? properties["{TIFF}"]?["Orientation"])?.whole.flatMap { (1...8).contains($0) ? $0 : nil }
    }

    /// The properties as a file's tags have them: with what the metadata says, the resolution, the orientation and the size.
    func tags(withSize: Bool) -> PropertyGroups {
        var all = metadata.map { PropertyTags.properties(for: $0) } ?? [:]
        for (group, values) in properties where group != "" { all[group, default: [:]].merge(values) { $1 } }
        if let png = all.removeValue(forKey: "{PNG}") {
            // A PNG's texts are what TIFF's tags of the same meaning say.
            for (name, tag) in [("Author", "Artist"), ("Description", "ImageDescription"), ("Software", "Software"), ("Copyright", "Copyright")] {
                if let value = png[name], all["{TIFF}"]?[tag] == nil { all["{TIFF}", default: [:]][tag] = value }
            }
        }
        if let resolution {
            all["{TIFF}", default: [:]].merge(["XResolution": .real(resolution.x), "YResolution": .real(resolution.y), "ResolutionUnit": .integer(2)]) { $1 }
        }
        for name in ["Compression", "PhotometricInterpretation", "TileWidth", "TileLength", "TransferFunction"] { all["{TIFF}"]?[name] = nil }
        if let orientation { all["{TIFF}", default: [:]]["Orientation"] = .integer(orientation) }
        if withSize {
            all["{Exif}", default: [:]].merge(["PixelXDimension": .integer(raster.width), "PixelYDimension": .integer(raster.height)]) { $1 }
            if saysColorSpace { all["{Exif}"]?["ColorSpace"] = .integer(1) }
        }
        return all
    }

    /// The packet of metadata, when there is something in it that the tags of Exif don't say. It doesn't say which side is up when the pixels
    /// were turned for that. A file that has the tags of Exif and TIFF needs none for what only those say.
    func packet(isTurned: Bool = false, hasTags: Bool = false) -> [UInt8]? {
        guard !excludesPacket, !hasTags || metadata != nil || properties["{IPTC}"]?.isEmpty == false || properties["{PNG}"]?.isEmpty == false else { return nil }
        var tree = PropertyTags.metadata(for: properties)
        for tag in metadata?.tags ?? [] { tree.put(tag) }
        guard metadata != nil || tree.tags.contains(where: { !["exif", "tiff"].contains($0.prefix) }) else { return nil }
        // The tags that a file has of its own would only say it twice, and wrongly once it is edited.
        for path in ["exif:PixelXDimension", "exif:PixelYDimension"] { _ = tree.remove(at: path) }
        if isTurned, orientation != nil { _ = tree.remove(at: "tiff:Orientation") } else if let orientation { _ = tree.set(MetadataTag(namespace: "", prefix: "", name: "", text: String(orientation)), at: "tiff:Orientation") }
        return XMPPacket.write(tree).map { Array($0.utf8) }
    }
}

/// The types of files that are read and written.
public enum ImageFormat {
    public static let jpeg = "public.jpeg", png = "public.png", gif = "com.compuserve.gif", tiff = "public.tiff", bmp = "com.microsoft.bmp"
    public static let ico = "com.microsoft.ico", cur = "com.microsoft.cur", icns = "com.apple.icns"

    public static let readable = [jpeg, png, gif, tiff, ico, bmp, icns, cur]
    public static let writable = [jpeg, png, gif, tiff, ico, bmp, icns]
    /// Those whose files have many images.
    public static let multiple: Set = [png, gif, tiff, ico, icns]

    /// The type of a file by its first bytes.
    ///
    /// QUIRK: some more bytes than the signature have to be there. Observed on macOS 27.0, by giving a file byte after byte; the public test
    /// pins it.
    public static func type(of data: [UInt8]) -> String? {
        func starts(_ signature: [UInt8]) -> Bool { data.starts(with: signature) }
        let little = ByteCursor(data, isLittle: true)
        if data.count >= 5, starts([0xff, 0xd8, 0xff]) { return jpeg }
        if data.count >= 10, starts([137, 80, 78, 71, 13, 10, 26, 10]) { return png }
        if data.count >= 18, starts(Array("GIF87a".utf8)) || starts(Array("GIF89a".utf8)) { return gif }
        if data.count >= 46, starts([0x49, 0x49, 42, 0]) || starts([0x4d, 0x4d, 0, 42]) { return tiff }
        if data.count >= 5, starts(Array("icns".utf8)) { return icns }
        if data.count >= 18, starts(Array("BM".utf8)), [12, 40, 52, 56, 64, 108, 124].contains(little.long(14)) { return bmp }
        if data.count >= 14, starts([0, 0, 1, 0]) || starts([0, 0, 2, 0]), little.short(4) != 0 { return data[2] == 1 ? ico : cur }
        return nil
    }

    /// Reads as much of a file as is there.
    public static func read(_ data: [UInt8], type: String? = nil) -> ImageFile? {
        guard let type = type ?? self.type(of: data) else { return nil }
        switch type {
        case jpeg: return JPEGFormat.read(data)
        case png: return PNGFormat.read(data)
        case gif: return GIFFormat.read(data)
        case tiff: return TIFFFormat.read(data)
        case bmp: return BitmapFormat.read(data)
        case ico, cur: return BitmapFormat.readIcon(data, type: type)
        case icns: return IconFamilyFormat.read(data)
        default: return nil
        }
    }

    /// A JPEG file with the same pixels, to the byte, and with other metadata.
    public static func rewriteJPEG(_ data: [UInt8], as image: ImageOutput) -> [UInt8]? { JPEGFormat.rewrite(data, as: image) }

    /// The bytes of a file with images; nil when the format can't have them.
    public static func write(_ images: [ImageOutput], type: String, properties: PropertyGroups = [:]) -> [UInt8]? {
        guard let first = images.first else { return nil }
        switch type {
        case jpeg: return JPEGFormat.write(first)
        case png: return PNGFormat.write(images, properties: properties)
        case gif: return GIFFormat.write(images, properties: properties)
        case tiff: return TIFFFormat.write(images)
        case bmp: return BitmapFormat.write(first)
        case ico: return BitmapFormat.writeIcon(images)
        case icns: return IconFamilyFormat.write(images)
        default: return nil
        }
    }
}
