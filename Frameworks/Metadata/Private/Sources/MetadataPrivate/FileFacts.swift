/// A value of an attribute.
@frozen public enum AttributeValue: Sendable, Equatable {
    /// Text.
    case string(String)
    /// A whole number.
    case number(Int64)
    /// A moment, in seconds since the start of 1970.
    case date(Double)
    /// True or false.
    case flag(Bool)
    /// Several texts.
    case strings([String])
}

/// The names of the attributes read from the file system.
public enum AttributeName {
    /// The whole path of the file.
    public static let path = "kMDItemPath"
    /// The name the file is shown under.
    public static let displayName = "kMDItemDisplayName"
    /// The title, which for a file no index knows is its name.
    public static let title = "kMDItemTitle"
    /// The identifier of the file's type.
    public static let contentType = "kMDItemContentType"
    /// The identifiers the type conforms to, and its own.
    public static let contentTypeTree = "kMDItemContentTypeTree"
    /// The type's description.
    public static let kind = "kMDItemKind"
    /// When the content was made.
    public static let contentCreationDate = "kMDItemContentCreationDate"
    /// When the content last changed.
    public static let contentModificationDate = "kMDItemContentModificationDate"
    /// The size of the content in bytes.
    public static let logicalSize = "kMDItemLogicalSize"
    /// When the file last changed.
    public static let fileContentChangeDate = "kMDItemFSContentChangeDate"
    /// When the file was made.
    public static let fileCreationDate = "kMDItemFSCreationDate"
    /// The file's creator code.
    public static let fileCreatorCode = "kMDItemFSCreatorCode"
    /// The file's Finder flags.
    public static let fileFinderFlags = "kMDItemFSFinderFlags"
    /// Whether the file has an icon of its own.
    public static let fileHasCustomIcon = "kMDItemFSHasCustomIcon"
    /// Whether the file is hidden.
    public static let fileInvisible = "kMDItemFSInvisible"
    /// Whether the name's extension is hidden.
    public static let fileIsExtensionHidden = "kMDItemFSIsExtensionHidden"
    /// Whether the file is stationery.
    public static let fileIsStationery = "kMDItemFSIsStationery"
    /// The number of the file's color label.
    public static let fileLabel = "kMDItemFSLabel"
    /// The file's name.
    public static let fileName = "kMDItemFSName"
    /// A directory's number of entries, or a file's size.
    public static let fileNodeCount = "kMDItemFSNodeCount"
    /// The number of the file's group.
    public static let fileOwnerGroupID = "kMDItemFSOwnerGroupID"
    /// The number of the file's owner.
    public static let fileOwnerUserID = "kMDItemFSOwnerUserID"
    /// The file's size in bytes.
    public static let fileSize = "kMDItemFSSize"
    /// The file's type code.
    public static let fileTypeCode = "kMDItemFSTypeCode"
}

/// What the file system says of a file, and what was worked out of its type.
public struct FileFacts: Sendable, Equatable {
    /// The file's whole path.
    public var path: String
    /// Whether it is a directory.
    public var isDirectory: Bool
    /// Its size in bytes.
    public var size: Int64
    /// How many entries a directory has. Not used for a file.
    public var entryCount: Int64
    /// When it was made, in seconds since the start of 1970.
    public var created: Double
    /// When its content last changed, in seconds since the start of 1970.
    public var modified: Double
    /// The number of its owner.
    public var owner: Int64
    /// The number of its group.
    public var group: Int64
    /// Its type's identifier, where known.
    public var contentType: String?
    /// The identifiers the type conforms to, and its own. Empty where the type is not known.
    public var contentTypeTree: [String]
    /// The type's description, where known.
    public var kind: String?

    /// Facts from their parts. The type is unknown until it is set.
    public init(path: String, isDirectory: Bool, size: Int64, entryCount: Int64 = 0, created: Double, modified: Double, owner: Int64, group: Int64) {
        self.path = path
        self.isDirectory = isDirectory
        self.size = size
        self.entryCount = entryCount
        self.created = created
        self.modified = modified
        self.owner = owner
        self.group = group
        contentTypeTree = []
    }

    /// The last part of the path, or the path itself for the root.
    public var name: String {
        path.split(separator: "/").last.map(String.init) ?? path
    }

    /// What comes after the name's last dot, or nothing when the name has no dot after its first character.
    public var nameExtension: String? {
        let name = name
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex, name.index(after: dot) != name.endIndex else { return nil }
        return String(name[name.index(after: dot)...])
    }

    /// The attributes an item lists as its own, by name: the ones of the file system, in the order of their
    /// names. A file that no index knows has these and no others. A directory's size is zero and its node
    /// count the number of its entries; a file's node count is its size.
    public var listedAttributes: [(name: String, value: AttributeValue)] {
        [
            (AttributeName.fileContentChangeDate, .date(modified)),
            (AttributeName.fileCreationDate, .date(created)),
            (AttributeName.fileCreatorCode, .number(0)),
            (AttributeName.fileFinderFlags, .number(0)),
            (AttributeName.fileHasCustomIcon, .flag(false)),
            (AttributeName.fileInvisible, .flag(name.hasPrefix("."))),
            (AttributeName.fileIsExtensionHidden, .flag(false)),
            (AttributeName.fileIsStationery, .flag(false)),
            (AttributeName.fileLabel, .number(0)),
            (AttributeName.fileName, .string(name)),
            (AttributeName.fileNodeCount, .number(isDirectory ? entryCount : size)),
            (AttributeName.fileOwnerGroupID, .number(group)),
            (AttributeName.fileOwnerUserID, .number(owner)),
            (AttributeName.fileSize, .number(isDirectory ? 0 : size)),
            (AttributeName.fileTypeCode, .number(0)),
        ]
    }

    /// The value of an attribute: one of the listed ones, or one of those that are answered without being
    /// listed (the path, the name to show, the title, the type and the content's dates and size). Nothing for any other.
    public func value(of attribute: String) -> AttributeValue? {
        if let listed = listedAttributes.first(where: { $0.name == attribute }) { return listed.value }
        switch attribute {
        case AttributeName.path: return .string(path)
        case AttributeName.displayName, AttributeName.title: return .string(name)
        case AttributeName.contentType: return contentType.map(AttributeValue.string)
        case AttributeName.contentTypeTree: return contentTypeTree.isEmpty ? nil : .strings(contentTypeTree)
        case AttributeName.kind: return kind.map(AttributeValue.string)
        case AttributeName.contentCreationDate: return .date(created)
        case AttributeName.contentModificationDate: return .date(modified)
        case AttributeName.logicalSize: return .number(isDirectory ? 0 : size)
        default: return nil
        }
    }
}
