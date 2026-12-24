#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Android)
import Android
#endif

// Reading the real file system into a snapshot, through POSIX only.

/// What a stream needs to ask of a file system. The real one is `PosixFileSystem`; tests have their own.
public protocol FileSystem: Sendable {
    /// The item at a path, itself and not what a link at the path points to; nil if there is none.
    func item(at path: String) -> Item?
    /// The names in a directory, without `.` and `..`; empty if it can't be read.
    func names(in directory: String) -> [String]
    /// The path with links followed and `.` and `..` taken out, or nil if nothing is there.
    func resolved(_ path: String) -> String?
}

extension FileSystem {
    /// Everything below a directory, leaving out the places to exclude and what is inside them.
    public func snapshot(of root: String, excluding excluded: [String] = []) -> Snapshot {
        var items: [String: Item] = [:]
        var pending = [root]
        while let directory = pending.popLast() {
            for name in names(in: directory) {
                let path = directory == "/" ? "/" + name : directory + "/" + name
                if excluded.contains(where: { path == $0 || path.hasPrefix($0 + "/") }) { continue }
                guard let item = item(at: path) else { continue }
                items[path] = item
                if item.kind == .directory { pending.append(path) }
            }
        }
        return Snapshot(items)
    }
}

/// The file system of the machine.
public struct PosixFileSystem: FileSystem {
    public init() {}

    public func item(at path: String) -> Item? {
        var info = stat()
        guard lstat(path, &info) == 0 else { return nil }
        let kind: ItemKind
        switch info.st_mode & S_IFMT {
        case S_IFREG: kind = .file
        case S_IFDIR: kind = .directory
        case S_IFLNK: kind = .symbolicLink
        default: kind = .other
        }
        #if canImport(Darwin)
        let modified = info.st_mtimespec, changed = info.st_ctimespec
        #else
        let modified = info.st_mtim, changed = info.st_ctim
        #endif
        return Item(fileID: UInt64(info.st_ino), kind: kind, size: Int64(info.st_size),
                    modified: Int64(modified.tv_sec) * 1_000_000_000 + Int64(modified.tv_nsec),
                    changed: Int64(changed.tv_sec) * 1_000_000_000 + Int64(changed.tv_nsec),
                    mode: UInt32(info.st_mode) & 0o7777, owner: UInt32(info.st_uid), group: UInt32(info.st_gid))
    }

    public func names(in directory: String) -> [String] {
        guard let stream = opendir(directory) else { return [] }
        defer { closedir(stream) }
        var names: [String] = []
        while let entry = readdir(stream) {
            let name = withUnsafePointer(to: &entry.pointee.d_name) { field in
                field.withMemoryRebound(to: CChar.self, capacity: Int(NAME_MAX) + 1) { String(cString: $0) }
            }
            if name != "." && name != ".." { names.append(name) }
        }
        return names
    }

    public func resolved(_ path: String) -> String? {
        guard let real = realpath(path, nil) else { return nil }
        defer { free(real) }
        return String(cString: real)
    }

    /// The number of the device a path is on, or nil if nothing is there.
    public func device(of path: String) -> Int32? {
        var info = stat()
        guard stat(path, &info) == 0 else { return nil }
        return Int32(truncatingIfNeeded: info.st_dev)
    }
}
