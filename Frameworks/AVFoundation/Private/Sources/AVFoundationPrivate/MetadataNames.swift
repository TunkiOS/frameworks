import MediaFiles

/// The name of an item of metadata: which names the key is one of, and the key's bytes. It is written `space/key`, with the bytes that
/// aren't letters or digits as `%` and two hexadecimal digits.
public struct MetadataName: Hashable, Sendable {
    public var space: String
    public var key: [UInt8]
    public init(space: String, key: [UInt8]) { (self.space, self.key) = (space, key) }

    /// Spaces that are written otherwise than they are called.
    private static let written = ["comn": "common", "org.id3": "id3"]

    /// Nil for text without a slash.
    public init?(_ identifier: String) {
        guard let slash = identifier.firstIndex(of: "/"), slash != identifier.startIndex else { return nil }
        let name = String(identifier[..<slash])
        space = MetadataName.written.first { $0.value == name }?.key ?? name
        key = []
        var rest = Array(identifier[identifier.index(after: slash)...].utf8)[...]
        while let byte = rest.popFirst() {
            if byte == UInt8(ascii: "%"), rest.count >= 2, let value = UInt8(String(decoding: rest.prefix(2), as: UTF8.self), radix: 16) {
                key.append(value)
                rest = rest.dropFirst(2)
            } else {
                key.append(byte)
            }
        }
    }
    /// The name for a key of characters, which old kinds of files have as one byte each.
    public init(space: String, text: String) {
        let isOld = MetadataName.hasNumbers(space), scalars = text.unicodeScalars
        let bytes = isOld && scalars.allSatisfy { $0.value < 256 } ? scalars.map { UInt8($0.value) } : Array(text.utf8)
        self.init(space: space, key: bytes)
    }
    /// The name for a key that is a number: its four bytes.
    public init(space: String, number: UInt32) {
        self.init(space: space, key: [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: number >> $0) })
    }

    public var identifier: String {
        let digits = Array("0123456789ABCDEF")
        let text = key.map { byte -> String in
            let character = Character(UnicodeScalar(byte))
            if byte < 128, character.isLetter || character.isNumber || "-._~".contains(character) { return String(character) }
            return "%\(digits[Int(byte >> 4)])\(digits[Int(byte & 15)])"
        }
        return (MetadataName.written[space] ?? space) + "/" + text.joined()
    }

    /// Whether the keys of a space are numbers of four characters.
    static func hasNumbers(_ space: String) -> Bool { ["itsk", "udta", "uiso"].contains(space) }
    /// The key as a number, where it is one.
    public var number: UInt32? {
        guard MetadataName.hasNumbers(space), key.count == 4 else { return nil }
        return key.reduce(0) { $0 << 8 | UInt32($1) }
    }
    /// The key as text.
    public var text: String { String(decoding: key, as: UTF8.self) }

    /// What the key is in every kind of file, where there is a name for that.
    public var common: String? {
        if space == "comn" { return text }
        return MetadataName.commonKeys[identifier]
    }
    /// Whether an item may go along when a file is shared: nothing that tells about the person who made it.
    public var isForSharing: Bool { MetadataName.shared.contains(identifier) }

    /// What the names of each kind of file mean, by the common name.
    private static let commonKeys: [String: String] = {
        let meanings: [(space: String, prefix: String, keys: [String: String])] = [
            ("icy", "", ["StreamTitle": "title"]),
            ("id3", "", ["APIC": "artwork", "TALB": "albumName", "TCOM": "creator", "TCON": "type", "TCOP": "copyrights", "TDAT": "creationDate",
                         "TEXT": "author", "TFLT": "format", "TIT1": "subject", "TIT2": "title", "TIT3": "description", "TLAN": "language",
                         "TOFN": "source", "TOPE": "contributor", "TPE1": "artist", "TPUB": "publisher", "UFID": "identifier"]),
            ("itsk", "%A9", ["ART": "artist", "alb": "albumName", "aut": "author", "des": "description", "dir": "contributor", "nam": "title",
                             "ope": "contributor", "prd": "contributor", "prf": "contributor", "pub": "publisher", "src": "source",
                             "too": "software"]),
            ("itsk", "", ["covr": "artwork", "cprt": "copyrights", "gnre": "type"]),
            ("mdta", "com.apple.quicktime.", [
                "accessibility.description": "accessibilityDescription", "album": "albumName", "artist": "artist", "artwork": "artwork",
                "author": "author", "content.identifier": "identifier", "copyright": "copyrights", "creationdate": "creationDate",
                "description": "description", "director": "contributor", "displayname": "title", "information": "description",
                "keywords": "subject", "location.ISO6709": "location", "make": "make", "model": "model", "originalartist": "contributor",
                "performer": "contributor", "producer": "contributor", "publisher": "publisher", "software": "software", "title": "title",
            ]),
            ("udta", "%A9", ["ART": "artist", "ade": "accessibilityDescription", "alb": "albumName", "aut": "author", "cpy": "copyrights",
                             "day": "creationDate", "des": "description", "dir": "contributor", "fmt": "format", "gen": "type",
                             "inf": "description", "key": "subject", "mak": "make", "mod": "model", "nam": "title", "ope": "contributor",
                             "prd": "contributor", "prf": "contributor", "pub": "publisher", "src": "source", "swr": "software",
                             "xyz": "location"]),
            ("udta", "", ["tnam": "title"]),
            ("uiso", "", ["ades": "accessibilityDescription", "auth": "author", "cprt": "copyrights", "date": "creationDate",
                          "dscp": "description", "loci": "location", "perf": "contributor", "thmb": "artwork", "titl": "title"]),
        ]
        var found: [String: String] = [:]
        for meaning in meanings { for (key, common) in meaning.keys { found["\(meaning.space)/\(meaning.prefix)\(key)"] = common } }
        return found
    }()
    private static let shared: Set<String> = {
        let groups: [(prefix: String, keys: [String])] = [
            ("common/", ["copyrights", "creationDate", "identifier", "language", "make", "model", "software"]),
            ("id3/", ["AENC", "ENCR", "TBPM", "TCOP", "TDAT", "TLEN", "TMED", "TSIZ", "UFID", "WCOP"]),
            ("itsk/", ["akID", "apID", "cprt", "tmpo"]),
            ("mdta/com.apple.proresraw.whitebalance.bycct.", ["colormatrices", "whitebalancefactors"]),
            ("mdta/com.apple.quicktime.", [
                "aime-data", "camera.focal_length.35mm_equivalent", "camera.lens_irisfnumber", "camera.lens_model", "cinematic-video-intent",
                "content.identifier", "copyright", "creationdate", "detected-face", "full-frame-rate-playback-intent", "is-montage",
                "live-photo.auto", "live-photo.vitality-score", "live-photo.vitality-scoring-version", "make", "model", "phonogramrights",
                "preferred-affine-transform", "software", "spatial-overcapture.quality-score", "spatial-overcapture.quality-scoring-version",
                "video-orientation",
            ]),
            ("mdta/org.smpte.rdd18.camera.", ["isosensitivity", "shutterspeed_angle", "shutterspeed_time", "whitebalance"]),
            ("udta/", ["tagc"]), ("uiso/", ["cprt", "tagc", "thmb"]),
        ]
        return Set(groups.flatMap { group in group.keys.map { group.prefix + $0 } })
    }()
}

/// Something a file says about itself or a track, under the name its kind of file has for it.
public struct MetadataEntry: Hashable, Sendable {
    public var name: MetadataName
    public var language: String?
    public var value: MediaTag.Value
    public init(name: MetadataName, language: String? = nil, value: MediaTag.Value) { (self.name, self.language, self.value) = (name, language, value) }

    /// The kind of metadata it is from.
    public var format: String {
        switch name.space {
        case "itsk", "itlk": "com.apple.itunes"
        case "udta": "com.apple.quicktime.udta"
        case "uiso": "org.mp4ra"
        case "mdta": "com.apple.quicktime.mdta"
        case "org.id3": "org.id3"
        default: "public.unknown"
        }
    }

    /// Keys of the user data that 3GPP's files brought.
    private static let mobile: Set<String> = ["titl", "auth", "dscp", "cprt", "perf", "gnre", "albm", "yrrc", "loci", "date", "thmb", "ades", "tagc", "kywd", "rtng", "clsf", "coll"]
    /// Frames of ID3 tags, by the names the reader gives them.
    private static let frames = ["title": "TIT2", "artist": "TPE1", "album": "TALB", "genre": "TCON", "composer": "TCOM", "copyright": "TCOP",
                                 "date": "TDRC", "track": "TRCK", "disc": "TPOS", "encoder": "TSSE", "encoded_by": "TENC", "publisher": "TPUB",
                                 "album_artist": "TPE2", "language": "TLAN", "comment": "COMM", "performer": "TPE3", "lyrics": "USLT"]
    /// Names of files that have no kind of metadata of their own here.
    private static let others = ["title": "title", "artist": "artist", "album": "albumName", "genre": "type", "composer": "creator",
                                 "copyright": "copyrights", "date": "creationDate", "encoder": "software", "author": "author",
                                 "publisher": "publisher", "description": "description", "language": "language", "location": "location",
                                 "make": "make", "model": "model"]

    public init(_ tag: MediaTag) {
        let name: MetadataName
        switch tag.keySpace {
        case .iTunes where tag.key.hasPrefix("----:"):
            name = MetadataName(space: "itlk", text: tag.key.dropFirst(5).replacingColons())
        case .iTunes: name = MetadataName(space: "itsk", text: tag.key)
        case .quickTimeUserData: name = MetadataName(space: MetadataEntry.mobile.contains(tag.key) ? "uiso" : "udta", text: tag.key)
        case .quickTimeMetadata: name = MetadataName(space: "mdta", text: tag.key)
        case .id3: name = MetadataName(space: "org.id3", text: MetadataEntry.frames[tag.key.lowercased()] ?? tag.key)
        case .other:
            let common = tag.name.flatMap { MetadataEntry.others[$0] }
            name = MetadataName(space: common == nil ? "org.matroska" : "comn", text: common ?? tag.key)
        }
        self.init(name: name, language: tag.language, value: tag.value)
    }

    /// The tag a file is given for it. Nil for one that no file has a place for.
    public var tag: MediaTag? {
        let key = String(String.UnicodeScalarView(name.key.map { UnicodeScalar($0) }))
        switch name.space {
        case "itsk": return MediaTag(key: key, keySpace: .iTunes, language: language, value: value)
        case "udta", "uiso": return MediaTag(key: key, keySpace: .quickTimeUserData, language: language, value: value)
        case "mdta": return MediaTag(key: name.text, keySpace: .quickTimeMetadata, language: language, value: value)
        case "org.id3":
            guard let known = MetadataEntry.frames.first(where: { $0.value == key }) else { return nil }
            return MediaTag(key: known.key, keySpace: .id3, language: language, value: value)
        default:
            guard let common = name.common, let known = MetadataEntry.others.first(where: { $0.value == common }) else { return nil }
            return MediaTag(key: known.key, keySpace: .other, language: language, value: value)
        }
    }
}
private extension Substring {
    func replacingColons() -> String { String(map { $0 == ":" ? "." : $0 }) }
}

/// How well languages match, and the order that gives things in several languages.
public enum Languages {
    private static func parts(_ tag: String) -> [String] {
        let parts = tag.lowercased().split { $0 == "-" || $0 == "_" }.map(String.init)
        guard let first = parts.first else { return [] }
        return [short[first] ?? first] + parts.dropFirst()
    }
    /// Codes of three letters that also have one of two.
    private static let short = [
        "eng": "en", "fra": "fr", "fre": "fr", "deu": "de", "ger": "de", "spa": "es", "ita": "it", "jpn": "ja", "kor": "ko", "zho": "zh",
        "chi": "zh", "por": "pt", "rus": "ru", "nld": "nl", "dut": "nl", "swe": "sv", "dan": "da", "nor": "no", "nob": "nb", "nno": "nn",
        "fin": "fi", "pol": "pl", "ces": "cs", "cze": "cs", "slk": "sk", "slo": "sk", "hun": "hu", "ron": "ro", "rum": "ro", "bul": "bg",
        "ell": "el", "gre": "el", "tur": "tr", "ara": "ar", "heb": "he", "hin": "hi", "tha": "th", "vie": "vi", "ind": "id", "msa": "ms",
        "may": "ms", "ukr": "uk", "hrv": "hr", "srp": "sr", "slv": "sl", "cat": "ca", "eus": "eu", "baq": "eu", "isl": "is", "ice": "is",
        "fas": "fa", "per": "fa", "lit": "lt", "lav": "lv", "est": "et",
    ]
    private static let bibliographic: Set = ["fre", "ger", "chi", "dut", "cze", "slo", "rum", "gre", "baq", "ice", "per", "may"]
    /// The language as tags are written: `en` for `eng`. Nil for none, or for one that isn't known to the file.
    public static func tag(_ code: String?) -> String? {
        guard let code, code != "und", !code.isEmpty else { return nil }
        return short[code] ?? code
    }
    /// The code of three letters files are written with.
    public static func code(_ tag: String) -> String {
        guard let first = parts(tag).first else { return "und" }
        let codes = short.filter { $0.value == first }.keys
        // Of two codes for a language, files have the one its own speakers' name for it gives.
        return codes.first { !bibliographic.contains($0) } ?? (first.count == 3 ? first : "und")
    }
    /// The places of what is in a language: what says it exactly first, and what has another region after that.
    public static func matches(_ wanted: String, among tags: [String?]) -> [Int] {
        let wanted = parts(wanted)
        guard !wanted.isEmpty else { return [] }
        let found = tags.map { $0.map(parts) ?? [] }
        let same = found.indices.filter { found[$0].first == wanted[0] }
        return same.filter { found[$0] == wanted } + same.filter { found[$0] != wanted }
    }
    /// The places of what is in any of some languages, in the order of those.
    public static func sorted(_ tags: [String?], preferring languages: [String]) -> [Int] {
        var order: [Int] = []
        for language in languages { order += matches(language, among: tags).filter { !order.contains($0) } }
        return order
    }
}
