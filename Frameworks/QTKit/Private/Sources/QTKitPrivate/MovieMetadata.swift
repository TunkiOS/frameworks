import Foundation
import MediaCore
import MediaFiles

/// One thing a movie or a track says of itself.
public struct MovieMetadataItem: Equatable, Sendable {
    public enum Value: Equatable, Sendable {
        case text(String)
        case integer(Int64)
        case real(Double)
        case data(Data)
    }

    public var key: String
    public var keySpace: String
    public var language: String?
    public var value: Value

    public init(key: String, keySpace: String, language: String? = nil, value: Value) {
        self.key = key
        self.keySpace = keySpace
        self.language = language
        self.value = value
    }
}

/// How metadata is stored, each with the names of QTKit's format and key space, and the keys
/// that mean the same in all of them.
public enum MovieMetadata {
    public static let common = "comn"

    /// The key space of each format.
    static let formats = [
        "com.apple.quicktime.udta": "udta", "com.apple.quicktime.mdta": "mdta", "com.apple.itunes": "itsk", "org.id3": "org.id3",
    ]

    /// The common key for each of the keys of a key space that has one.
    private static let commonKeys: [String: [String: String]] = [
        "udta": [
            "@nam": "title", "titl": "title", "@alb": "albumName", "@ART": "artist", "perf": "artist", "@prf": "artist", "@aut": "author",
            "auth": "author", "@wrt": "author", "@cmt": "comment", "@inf": "description", "@des": "description", "dscp": "description",
            "@cpy": "copyrights", "cprt": "copyrights", "@day": "creationDate", "yrrc": "creationDate", "@mak": "make", "@mod": "model",
            "@swr": "software", "@pub": "publisher", "@xyz": "location", "loci": "location", "@gen": "type", "gnre": "type",
        ],
        "mdta": [
            "displayname": "title", "title": "title", "album": "albumName", "artist": "artist", "author": "author", "comment": "comment",
            "description": "description", "information": "description", "copyright": "copyrights", "creationdate": "creationDate",
            "make": "make", "model": "model", "software": "software", "publisher": "publisher", "location.ISO6709": "location", "artwork": "artwork",
        ].reduce(into: [:]) { $0["com.apple.quicktime.\($1.key)"] = $1.value },
        "itsk": [
            "@nam": "title", "@alb": "albumName", "@ART": "artist", "@aut": "author", "@cmt": "comment", "@des": "description", "desc": "description",
            "cprt": "copyrights", "@day": "creationDate", "@too": "software", "@pub": "publisher", "covr": "artwork", "@gen": "type",
        ],
        "org.id3": [
            "TIT2": "title", "TALB": "albumName", "TPE1": "artist", "TEXT": "author", "COMM": "comment", "TIT3": "description", "TCOP": "copyrights",
            "TDRC": "creationDate", "TYER": "creationDate", "TSSE": "software", "TPUB": "publisher", "TLAN": "language", "APIC": "artwork", "TCON": "type",
        ],
    ]

    /// ID3's names for what the engine gives its own.
    private static let id3Keys = [
        "title": "TIT2", "album": "TALB", "artist": "TPE1", "album_artist": "TPE2", "composer": "TCOM", "comment": "COMM", "copyright": "TCOP",
        "date": "TDRC", "encoder": "TSSE", "encoded_by": "TENC", "genre": "TCON", "language": "TLAN", "publisher": "TPUB", "track": "TRCK",
        "disc": "TPOS", "performer": "TPE3", "lyrics": "USLT", "compilation": "TCMP",
    ]

    /// The engine's names for keys in files of no format QTKit has, as common ones.
    private static let otherKeys = [
        "title": "title", "album": "albumName", "artist": "artist", "author": "author", "comment": "comment", "description": "description",
        "copyright": "copyrights", "date": "creationDate", "creation_time": "creationDate", "encoder": "software", "publisher": "publisher",
        "make": "make", "model": "model", "language": "language", "location": "location", "genre": "type",
    ]

    static func item(_ tag: MediaTag) -> MovieMetadataItem {
        let value: MovieMetadataItem.Value = switch tag.value {
        case .text(let text): .text(text)
        case .integer(let number): .integer(number)
        case .real(let number): .real(number)
        case .data(let bytes): .data(Data(bytes))
        }
        // QTKit writes the copyright sign keys start with as an at sign.
        let quickTimeKey = tag.key.replacingOccurrences(of: "\u{A9}", with: "@")
        let (key, space): (String, String) = switch tag.keySpace {
        case .quickTimeUserData: (quickTimeKey, "udta")
        case .quickTimeMetadata: (tag.key, "mdta")
        case .iTunes: (quickTimeKey, "itsk")
        case .id3: (id3Keys[tag.key] ?? tag.key, "org.id3")
        case .other: (otherKeys[tag.key.lowercased()] ?? tag.key, otherKeys[tag.key.lowercased()] == nil ? "" : common)
        }
        return MovieMetadataItem(key: key, keySpace: space, language: tag.language, value: value)
    }

    static func item(_ artwork: MediaArtwork, keySpace: String) -> MovieMetadataItem {
        let keys = ["itsk": "covr", "org.id3": "APIC", "mdta": "com.apple.quicktime.artwork"]
        return MovieMetadataItem(key: keys[keySpace] ?? "artwork", keySpace: keys[keySpace] == nil ? common : keySpace, value: .data(Data(artwork.data.bytes)))
    }

    /// An item under its common key; nil for one that has none.
    static func commonItem(_ item: MovieMetadataItem) -> MovieMetadataItem? {
        if item.keySpace == common { return item }
        guard let key = commonKeys[item.keySpace]?[item.key] else { return nil }
        return MovieMetadataItem(key: key, keySpace: common, language: item.language, value: item.value)
    }

    /// The first text that is one of these common keys'.
    static func text(_ items: [MovieMetadataItem], _ key: String) -> String? {
        for case .text(let text) in items.compactMap(commonItem).filter({ $0.key == key }).map(\.value) { return text }
        return nil
    }
}

/// What has metadata: a movie or a track.
public protocol MovieMetadataSource {
    var metadata: [MovieMetadataItem] { get }
}

extension MovieMetadataSource {
    /// The items every format has a name for, by those names.
    public var commonMetadata: [MovieMetadataItem] { metadata.compactMap(MovieMetadata.commonItem) }

    /// The formats with an item here, by QTKit's names for them.
    public var metadataFormats: [String] {
        let spaces = Set(metadata.map(\.keySpace))
        return MovieMetadata.formats.filter { spaces.contains($0.value) }.keys.sorted()
    }

    public func metadata(inFormat format: String) -> [MovieMetadataItem] {
        MovieMetadata.formats[format].map { space in metadata.filter { $0.keySpace == space } } ?? []
    }
}

extension Movie: MovieMetadataSource {
    public var metadata: [MovieMetadataItem] {
        let items = tags.map(MovieMetadata.item)
        // Artwork is stored as the rest of a file's metadata is.
        let space = items.first { ["itsk", "org.id3"].contains($0.keySpace) }?.keySpace ?? ""
        return items + artwork.map { MovieMetadata.item($0, keySpace: space) }
    }

    /// The title in the movie's user data or other metadata, which may differ from the name
    /// of its file.
    public var displayName: String? {
        get { MovieMetadata.text(metadata, "title") }
        set { setTag("\u{A9}nam", newValue, replacing: "title") }
    }

    public var copyright: String? {
        get { MovieMetadata.text(metadata, "copyrights") }
        set { setTag("\u{A9}cpy", newValue, replacing: "copyrights") }
    }

    /// Stores text in the movie's user data, in place of every item that means the same.
    private func setTag(_ key: String, _ text: String?, replacing common: String) {
        tags.removeAll { MovieMetadata.commonItem(MovieMetadata.item($0))?.key == common }
        if let text, !text.isEmpty { tags.append(MediaTag(key: key, keySpace: .quickTimeUserData, value: .text(text))) }
        modification = Date()
    }
}

extension MovieTrack: MovieMetadataSource {
    public var metadata: [MovieMetadataItem] { tags.map(MovieMetadata.item) }
}
