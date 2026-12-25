// What is in a directory tree at one moment, and what differs between two such moments. A stream learns of changes by
// looking again and comparing: nothing here hears from the kernel.

/// What kind of thing an item is.
public enum ItemKind: Sendable, Equatable {
    case file, directory, symbolicLink, other

    /// The bit of an event that says so.
    public var flag: EventFlags {
        switch self {
        case .file: .isFile
        case .directory: .isDirectory
        case .symbolicLink: .isSymbolicLink
        case .other: []
        }
    }
}

/// What the file system says of one item.
public struct Item: Sendable, Equatable {
    /// The file system's number for the item, which it keeps when it is renamed.
    public var fileID: UInt64
    /// Whether it is a file, a directory, a link or something else.
    public var kind: ItemKind
    /// Its length in bytes.
    public var size: Int64
    /// When its contents last changed, in nanoseconds.
    public var modified: Int64
    /// When anything the file system keeps about it last changed, in nanoseconds.
    public var changed: Int64
    /// Its permissions.
    public var mode: UInt32
    /// The numbers of its owner and group.
    public var owner: UInt32, group: UInt32

    /// An item from what the file system says of it.
    public init(fileID: UInt64, kind: ItemKind, size: Int64 = 0, modified: Int64 = 0, changed: Int64 = 0, mode: UInt32 = 0o644,
                owner: UInt32 = 0, group: UInt32 = 0) {
        self.fileID = fileID
        self.kind = kind
        self.size = size
        self.modified = modified
        self.changed = changed
        self.mode = mode
        self.owner = owner
        self.group = group
    }
}

/// One item that differs between two snapshots.
public struct Change: Sendable, Equatable {
    /// The item's path.
    public var path: String
    /// What happened to it, with the bit for its kind.
    public var flags: EventFlags
    /// The file system's number for it.
    public var fileID: UInt64

    /// A change of an item.
    public init(path: String, flags: EventFlags, fileID: UInt64 = 0) {
        self.path = path
        self.flags = flags
        self.fileID = fileID
    }
}

/// The items below a directory, by their paths. The directory itself is not among them.
public struct Snapshot: Sendable, Equatable {
    /// What is at each path.
    public var items: [String: Item]

    /// A snapshot of these items.
    public init(_ items: [String: Item] = [:]) { self.items = items }

    /// What happened between an earlier snapshot and this one, in the order of the paths.
    ///
    /// An item that keeps its number and kind and is at another path was renamed: both paths say so, the old one first.
    /// Items inside a renamed directory are left out, since they moved with it. A file that appears with contents is
    /// also modified. A directory whose only news is that something inside it changed is left out.
    public func changes(since earlier: Snapshot) -> [Change] {
        let gone = earlier.items.filter { items[$0.key] == nil }
        let new = items.filter { earlier.items[$0.key] == nil }
        var newByNumber: [UInt64: [String]] = [:]
        for (path, item) in new { newByNumber[item.fileID, default: []].append(path) }

        var renames: [(from: String, to: String, item: Item)] = []
        var renamedFrom = Set<String>(), renamedTo = Set<String>()
        for path in gone.keys.sorted() {
            guard let item = gone[path], var candidates = newByNumber[item.fileID] else { continue }
            candidates.sort()
            guard let index = candidates.firstIndex(where: { new[$0]?.kind == item.kind }) else { continue }
            let to = candidates.remove(at: index)
            newByNumber[item.fileID] = candidates
            renames.append((path, to, new[to]!))
            renamedFrom.insert(path)
            renamedTo.insert(to)
        }
        let movedDirectories = renames.filter { $0.item.kind == .directory }.flatMap { [$0.from + "/", $0.to + "/"] }
        func movedWithParent(_ path: String) -> Bool { movedDirectories.contains { path.hasPrefix($0) } }

        var result: [Change] = []
        for rename in renames where !movedWithParent(rename.from) && !movedWithParent(rename.to) {
            result.append(Change(path: rename.from, flags: [.renamed, rename.item.kind.flag], fileID: rename.item.fileID))
            result.append(Change(path: rename.to, flags: [.renamed, rename.item.kind.flag], fileID: rename.item.fileID))
        }
        for path in gone.keys.sorted() where !renamedFrom.contains(path) && !movedWithParent(path) {
            result.append(Change(path: path, flags: [.removed, gone[path]!.kind.flag], fileID: gone[path]!.fileID))
        }
        for path in new.keys.sorted() where !renamedTo.contains(path) && !movedWithParent(path) {
            let item = new[path]!
            var flags: EventFlags = [.created, item.kind.flag]
            if item.kind == .file, item.size > 0 { flags.insert(.modified) }
            result.append(Change(path: path, flags: flags, fileID: item.fileID))
        }
        for path in items.keys.sorted() {
            guard let old = earlier.items[path], let item = items[path], old != item else { continue }
            if old.fileID != item.fileID || old.kind != item.kind {
                // Something else took the name.
                result.append(Change(path: path, flags: [.removed, old.kind.flag], fileID: old.fileID))
                result.append(Change(path: path, flags: [.created, item.kind.flag], fileID: item.fileID))
                continue
            }
            var flags: EventFlags = []
            if item.kind != .directory, old.size != item.size || old.modified != item.modified { flags.insert(.modified) }
            if old.mode != item.mode || old.owner != item.owner || old.group != item.group { flags.insert(.ownerChanged) }
            if flags.isEmpty, item.kind != .directory, old.changed != item.changed { flags.insert(.inodeMetadataModified) }
            guard !flags.isEmpty else { continue }
            result.append(Change(path: path, flags: flags.union(item.kind.flag), fileID: item.fileID))
        }
        return result
    }
}

/// The directory an item is in, with the slash that ends it; a path with no slash is in the current directory.
public func containingDirectory(of path: String) -> String {
    guard let slash = path.lastIndex(of: "/") else { return "./" }
    return String(path[...slash])
}
