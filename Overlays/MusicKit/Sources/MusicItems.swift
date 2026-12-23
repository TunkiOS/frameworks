// The music items the player can play: albums, playlists and stations of the
// Apple Music catalog, known by their identifiers. An item comes from
// decoding a catalog resource (the Apple Music API's JSON object for it);
// only its identifier and play parameters are kept.
import Foundation

/// Anything in Apple Music that has an identifier.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public protocol MusicItem: Sendable {
    /// The item's identifier in Apple Music.
    var id: MusicItemID { get }
}

/// The identifier of an item in Apple Music: an opaque string.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
@frozen public struct MusicItemID: Equatable, Hashable, Sendable, RawRepresentable, ExpressibleByStringLiteral {
    /// Makes an identifier from its string.
    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Makes an identifier from its string.
    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// Makes an identifier from a string literal.
    public init(stringLiteral value: String) {
        self.rawValue = value
    }

    /// The identifier's string.
    public let rawValue: String
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicItemID: Codable {
    /// Reads an identifier encoded as a single string.
    public init(from decoder: any Decoder) throws {
        self.rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    /// Writes the identifier as a single string.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicItemID: CustomStringConvertible {
    /// The identifier's string.
    public var description: String { rawValue }
}

/// What a player needs to start playing an item: the identifier it plays by
/// and the kind of item it is.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct PlayParameters: Equatable, Hashable, Sendable {
    let id: MusicItemID
    /// The Apple Music API's kind: "album", "playlist", "radioStation"...
    let kind: String

    init(id: MusicItemID, kind: String) {
        self.id = id
        self.kind = kind
    }

    /// Whether both name the same item of the same kind.
    public static func == (a: PlayParameters, b: PlayParameters) -> Bool {
        a.id == b.id && a.kind == b.kind
    }

    /// Hashes the identifier and kind.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(kind)
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension PlayParameters: Codable {
    private enum Keys: String, CodingKey { case id, kind }

    /// Reads the Apple Music API's play parameters object: `id` and `kind`.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        self.id = try container.decode(MusicItemID.self, forKey: .id)
        self.kind = try container.decode(String.self, forKey: .kind)
    }

    /// Writes the play parameters object: `id` and `kind`.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Keys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kind, forKey: .kind)
    }
}

/// A music item a player can put in its queue and play.
@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
public protocol PlayableMusicItem: MusicItem {
    /// How a player starts the item; nil when it cannot.
    var playParameters: PlayParameters? { get }
}

/// The parts of an Apple Music API resource object that the items keep:
/// `id`, `type` and `attributes.playParams`.
struct CatalogResource: Codable {
    struct Attributes: Codable {
        var playParams: PlayParameters?
    }

    var id: MusicItemID
    var type: String?
    var attributes: Attributes?

    init(id: MusicItemID, type: String, playParameters: PlayParameters?) {
        self.id = id
        self.type = type
        self.attributes = playParameters.map { Attributes(playParams: $0) }
    }
}

/// An album of the Apple Music catalog or of the user's library.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct Album: MusicItem, Equatable, Hashable, Identifiable, Sendable {
    /// The album's identifier.
    public let id: MusicItemID
    let decodedPlayParameters: PlayParameters?

    init(id: MusicItemID, playParameters: PlayParameters? = nil) {
        self.id = id
        self.decodedPlayParameters = playParameters
    }

    /// How a player starts the album: the decoded play parameters, or the
    /// album's own identifier.
    public var playParameters: PlayParameters? {
        decodedPlayParameters ?? PlayParameters(id: id, kind: "album")
    }

    /// Whether both are the same album.
    public static func == (a: Album, b: Album) -> Bool { a.id == b.id }

    /// Hashes the identifier.
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension Album: PlayableMusicItem {}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Album: Codable {
    /// Reads an album from its Apple Music API resource object.
    public init(from decoder: any Decoder) throws {
        let resource = try CatalogResource(from: decoder)
        self.init(id: resource.id, playParameters: resource.attributes?.playParams)
    }

    /// Writes the album as a resource object of type `albums`.
    public func encode(to encoder: any Encoder) throws {
        try CatalogResource(id: id, type: "albums", playParameters: decodedPlayParameters).encode(to: encoder)
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Album: CustomStringConvertible, CustomDebugStringConvertible {
    /// The album's identifier.
    public var description: String { "Album(id: \"\(id)\")" }
    /// The album's identifier and play parameters.
    public var debugDescription: String { "Album(id: \"\(id)\", playParameters: \(String(describing: playParameters)))" }
}

/// A playlist of the Apple Music catalog or of the user's library.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct Playlist: MusicItem, Equatable, Hashable, Identifiable, Sendable {
    /// The playlist's identifier.
    public let id: MusicItemID
    let decodedPlayParameters: PlayParameters?

    init(id: MusicItemID, playParameters: PlayParameters? = nil) {
        self.id = id
        self.decodedPlayParameters = playParameters
    }

    /// How a player starts the playlist: the decoded play parameters, or the
    /// playlist's own identifier.
    public var playParameters: PlayParameters? {
        decodedPlayParameters ?? PlayParameters(id: id, kind: "playlist")
    }

    /// Whether both are the same playlist.
    public static func == (a: Playlist, b: Playlist) -> Bool { a.id == b.id }

    /// Hashes the identifier.
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension Playlist: PlayableMusicItem {}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Playlist: Codable {
    /// Reads a playlist from its Apple Music API resource object.
    public init(from decoder: any Decoder) throws {
        let resource = try CatalogResource(from: decoder)
        self.init(id: resource.id, playParameters: resource.attributes?.playParams)
    }

    /// Writes the playlist as a resource object of type `playlists`.
    public func encode(to encoder: any Encoder) throws {
        try CatalogResource(id: id, type: "playlists", playParameters: decodedPlayParameters).encode(to: encoder)
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Playlist: CustomStringConvertible, CustomDebugStringConvertible {
    /// The playlist's identifier.
    public var description: String { "Playlist(id: \"\(id)\")" }
    /// The playlist's identifier and play parameters.
    public var debugDescription: String { "Playlist(id: \"\(id)\", playParameters: \(String(describing: playParameters)))" }
}

/// A radio station of Apple Music.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct Station: MusicItem, Equatable, Hashable, Identifiable, Sendable {
    /// The station's identifier.
    public let id: MusicItemID
    let decodedPlayParameters: PlayParameters?

    init(id: MusicItemID, playParameters: PlayParameters? = nil) {
        self.id = id
        self.decodedPlayParameters = playParameters
    }

    /// How a player starts the station: the decoded play parameters, or the
    /// station's own identifier.
    public var playParameters: PlayParameters? {
        decodedPlayParameters ?? PlayParameters(id: id, kind: "radioStation")
    }

    /// Whether both are the same station.
    public static func == (a: Station, b: Station) -> Bool { a.id == b.id }

    /// Hashes the identifier.
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension Station: PlayableMusicItem {}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Station: Codable {
    /// Reads a station from its Apple Music API resource object.
    public init(from decoder: any Decoder) throws {
        let resource = try CatalogResource(from: decoder)
        self.init(id: resource.id, playParameters: resource.attributes?.playParams)
    }

    /// Writes the station as a resource object of type `stations`.
    public func encode(to encoder: any Encoder) throws {
        try CatalogResource(id: id, type: "stations", playParameters: decodedPlayParameters).encode(to: encoder)
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension Station: CustomStringConvertible, CustomDebugStringConvertible {
    /// The station's identifier.
    public var description: String { "Station(id: \"\(id)\")" }
    /// The station's identifier and play parameters.
    public var debugDescription: String { "Station(id: \"\(id)\", playParameters: \(String(describing: playParameters)))" }
}
