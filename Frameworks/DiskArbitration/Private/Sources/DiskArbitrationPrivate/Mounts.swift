// The file systems that are mounted, as the system lists them, and which of them a path or a disk name means.

/// One mounted file system.
public struct Mount: Sendable, Equatable {
    /// Where it is mounted.
    public var path: String
    /// The kind of file system, such as "apfs" or "msdos".
    public var kind: String
    /// What is mounted: a device file such as "/dev/disk3s1", or something else for a file system with no disk.
    public var source: String
    /// Whether it can't be written to.
    public var isReadOnly: Bool
    /// Whether it is on this machine, and not reached over a network.
    public var isLocal: Bool
    /// Its size in bytes, and the size of its blocks.
    public var size: Int64, blockSize: Int64
    /// The volume's name, or nil if the system gives none.
    public var name: String?

    /// A mounted file system.
    public init(path: String, kind: String, source: String, isReadOnly: Bool = false, isLocal: Bool = true, size: Int64 = 0,
                blockSize: Int64 = 4096, name: String? = nil) {
        self.path = path
        self.kind = kind
        self.source = source
        self.isReadOnly = isReadOnly
        self.isLocal = isLocal
        self.size = size
        self.blockSize = blockSize
        self.name = name
    }

    /// The disk it is on, or nil for a file system with no disk.
    public var disk: DiskName? {
        guard source.hasPrefix("/dev/") else { return nil }
        let name = DiskName(source)
        return name.unit == nil ? nil : name
    }

    /// The volume's name: the one the system gives, or the last part of where it is mounted.
    public var volumeName: String {
        if let name, !name.isEmpty { return name }
        return path.split(separator: "/").last.map(String.init) ?? "Macintosh HD"
    }
}

/// What a disk reference stands for.
@frozen public enum DiskIdentity: Sendable, Hashable {
    /// A disk with a BSD name, whether or not there is such a disk.
    case named(DiskName)
    /// A mounted file system with no disk, by where it is mounted.
    case mounted(path: String)
}

/// The mounted file systems, and what can be asked of them.
public struct MountTable: Sendable {
    /// The file systems, in the order the system lists them.
    public var mounts: [Mount]

    /// A table of these file systems.
    public init(_ mounts: [Mount]) { self.mounts = mounts }

    /// A path without the slashes at its end; the root stays.
    public static func trimmed(_ path: String) -> String {
        var path = path
        while path.count > 1, path.hasSuffix("/") { path.removeLast() }
        return path
    }

    /// The file system mounted exactly at a path, which is one with its links resolved. A path inside a volume
    /// is not the volume. When several are mounted at one place, the last counts.
    public func mount(at path: String) -> Mount? {
        let path = Self.trimmed(path)
        return mounts.last { $0.path == path }
    }

    /// The disk mounted at a path, or nil if the path isn't where something is mounted.
    public func identity(at path: String) -> DiskIdentity? {
        guard let mount = mount(at: path) else { return nil }
        return mount.disk.map(DiskIdentity.named) ?? .mounted(path: mount.path)
    }

    /// The file system on a disk, if one of it is mounted; the first listed, which is the volume's main place.
    public func mount(of disk: DiskName) -> Mount? {
        mounts.first { $0.disk == disk }
    }

    /// Whether there is such a disk: one that is mounted, or the whole disk of one.
    public func exists(_ disk: DiskName) -> Bool {
        mounts.contains { $0.disk == disk || (disk.isWhole && $0.disk?.whole == disk) }
    }

    /// Every disk there is, whole disks before their slices, each once, in the order of their numbers.
    public var disks: [DiskName] {
        var seen = Set<DiskName>(), result: [DiskName] = []
        let slices = mounts.compactMap(\.disk).sorted { ($0.unit ?? 0, $0.text.count, $0.text) < ($1.unit ?? 0, $1.text.count, $1.text) }
        for slice in slices {
            if let whole = slice.whole, seen.insert(whole).inserted { result.append(whole) }
            if seen.insert(slice).inserted { result.append(slice) }
        }
        return result
    }
}
