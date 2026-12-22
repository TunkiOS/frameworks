import Foundation

/// Where a movie's data is: a file, a URL, or memory.
///
/// `type` is the four-character name of the kind of reference and `data` what that kind
/// stores: the text of the address, ended by a zero byte, for a URL; the bytes themselves
/// for memory; an alias record for a file, which only the platform can make and read.
@frozen public struct DataReference: Equatable, Sendable {
    public static let file = "alis", handle = "hndl", url = "url "

    public var type: String
    public var data: Data
    public var name: String?
    public var mimeType: String?

    public init(type: String, data: Data, name: String? = nil, mimeType: String? = nil) {
        self.type = type
        self.data = data
        self.name = name
        self.mimeType = mimeType
    }

    /// A reference to what a URL names.
    public init(url: URL) {
        self.init(type: Self.url, data: Data(url.absoluteString.utf8) + [0])
    }

    /// A reference to bytes in memory.
    public init(contents: Data, name: String?, mimeType: String?) {
        self.init(type: Self.handle, data: contents, name: name, mimeType: mimeType)
    }

    /// The URL of a URL reference.
    public var url: URL? {
        guard type == Self.url else { return nil }
        let text = String(decoding: data.prefix { $0 != 0 }, as: UTF8.self)
        return text.isEmpty ? nil : URL(string: text)
    }

    /// The bytes a memory reference holds.
    public var contents: Data? { type == Self.handle ? data : nil }
}
