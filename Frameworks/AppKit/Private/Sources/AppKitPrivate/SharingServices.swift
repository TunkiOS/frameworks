import Foundation

/// What kind of thing an item to share is.
public enum SharedItemKind: Equatable, Sendable {
    /// Text.
    case text
    /// A web address.
    case webURL
    /// A file, with its filename extension.
    case file(pathExtension: String)
    /// A picture.
    case image
    /// Anything else.
    case other
}

/// One of the system's named sharing services: its title and what it takes.
public struct SharingServiceEntry: Equatable, Sendable {
    /// The service's name.
    public let name: String
    /// The title shown for it.
    public let title: String
    /// Whether it takes every one of the items.
    public let accepts: @Sendable (SharedItemKind) -> Bool

    public static func == (lhs: SharingServiceEntry, rhs: SharingServiceEntry) -> Bool { lhs.name == rhs.name }

    /// Whether the service can share the items: there must be some, and it
    /// must take each one.
    public func canShare(_ items: [SharedItemKind]) -> Bool {
        !items.isEmpty && items.allSatisfy(accepts)
    }
}

/// The named services there are, as the system lists them on macOS 27.
public enum SharingServiceCatalog {
    private static let pictureExtensions: Set<String> = ["png", "jpg", "jpeg", "heic", "tif", "tiff", "gif", "bmp"]

    /// Every service by name.
    public static let entries: [SharingServiceEntry] = [
        SharingServiceEntry(name: "com.apple.share.Mail.compose", title: "Mail") { _ in true },
        SharingServiceEntry(name: "com.apple.share.Messages.window", title: "Messages") { $0 != .other },
        SharingServiceEntry(name: "com.apple.share.AirDrop.send", title: "AirDrop") { kind in
            if case .file = kind { return true }
            return kind == .webURL || kind == .image
        },
        SharingServiceEntry(name: "com.apple.share.System.add-to-safari-reading-list", title: "Add to Reading List") { $0 == .webURL },
        SharingServiceEntry(name: "com.apple.share.System.add-to-iphoto", title: "Add to Photos") { kind in
            if case let .file(pathExtension) = kind { return pictureExtensions.contains(pathExtension.lowercased()) }
            return kind == .image
        },
        SharingServiceEntry(name: "com.apple.share.System.set-desktop-image", title: "Set Desktop Picture") { kind in
            if case let .file(pathExtension) = kind { return pictureExtensions.contains(pathExtension.lowercased()) }
            return false
        },
        SharingServiceEntry(name: "com.apple.share.CloudSharing", title: "Share File") { _ in false },
    ]

    /// The service of the name, nil for one the system no longer has.
    public static func entry(named name: String) -> SharingServiceEntry? {
        entries.first { $0.name == name }
    }

    /// A mailto: address that starts a message to the recipients, with the
    /// subject and the text items as its body.
    public static func mailtoURL(recipients: [String], subject: String?, body: String?) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipients.joined(separator: ",")
        var query: [URLQueryItem] = []
        if let subject, !subject.isEmpty { query.append(URLQueryItem(name: "subject", value: subject)) }
        if let body, !body.isEmpty { query.append(URLQueryItem(name: "body", value: body)) }
        components.queryItems = query.isEmpty ? nil : query
        return components.url
    }
}
