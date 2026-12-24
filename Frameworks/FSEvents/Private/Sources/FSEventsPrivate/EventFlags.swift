// The bits that say what happened to a watched place. The numbers are the public interface's.

/// What an event says happened, as a set of bits.
@frozen public struct EventFlags: OptionSet, Sendable, Hashable {
    public let rawValue: UInt32

    @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }

    /// Everything from before the stream started has been told.
    public static let historyDone = EventFlags(rawValue: 0x10)
    /// A watched path itself, or a directory above it, appeared, went away or moved.
    public static let rootChanged = EventFlags(rawValue: 0x20)
    /// The item appeared.
    public static let created = EventFlags(rawValue: 0x100)
    /// The item went away.
    public static let removed = EventFlags(rawValue: 0x200)
    /// Something the file system keeps about the item changed, other than its contents and its owner.
    public static let inodeMetadataModified = EventFlags(rawValue: 0x400)
    /// The item got or lost this name.
    public static let renamed = EventFlags(rawValue: 0x800)
    /// The item's contents changed.
    public static let modified = EventFlags(rawValue: 0x1000)
    /// The item's owner, group or permissions changed.
    public static let ownerChanged = EventFlags(rawValue: 0x4000)
    /// The item is a regular file.
    public static let isFile = EventFlags(rawValue: 0x10000)
    /// The item is a directory.
    public static let isDirectory = EventFlags(rawValue: 0x20000)
    /// The item is a symbolic link.
    public static let isSymbolicLink = EventFlags(rawValue: 0x40000)
}

/// What a program asks of a stream when it makes one, as a set of bits.
@frozen public struct StreamOptions: OptionSet, Sendable, Hashable {
    public let rawValue: UInt32

    @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }

    /// Paths are handed over as Core Foundation strings in an array, not C strings.
    public static let coreFoundationTypes = StreamOptions(rawValue: 0x1)
    /// The watched paths themselves are watched too, for appearing, going away and moving.
    public static let watchRoot = StreamOptions(rawValue: 0x4)
    /// Events name the items that changed, not just the directories they are in.
    public static let fileEvents = StreamOptions(rawValue: 0x10)
    /// Each event is a dictionary with the path and the file's number.
    public static let extendedData = StreamOptions(rawValue: 0x40)
}

/// One thing a stream tells its program.
public struct Event: Sendable, Equatable {
    /// The item, or the directory something changed in, which then ends in a slash.
    public var path: String
    /// What happened.
    public var flags: EventFlags
    /// The event's number; later events have larger ones.
    public var id: UInt64
    /// The file system's number for the item, or 0 where there is none to give.
    public var fileID: UInt64

    /// An event of a place, with what happened to it.
    public init(path: String, flags: EventFlags, id: UInt64 = 0, fileID: UInt64 = 0) {
        self.path = path
        self.flags = flags
        self.id = id
        self.fileID = fileID
    }
}
