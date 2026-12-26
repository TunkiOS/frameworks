import Foundation
import Synchronization
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Copies files and folders, and unpacks archives (`BOMCopier`).
///
/// Which functions of the program are called, in what order and with what, and what their answers do, was observed on macOS 27.0 with
/// `BOMCopierCopyWithOptions`. Pinned by CopierTests, and by Tests/main.m, which runs against the system's library too.
public final class Copier {
    /// Whom a copy tells what it does. The numbers they give back: 1 leaves an item or an error out, and 2 ends the copy.
    public struct Handlers {
        public var started: ((_ path: String, _ kind: ItemKind, _ size: Int) -> Int32)?
        public var finished: ((_ path: String, _ kind: ItemKind, _ size: Int) -> Void)?
        public var updated: ((_ path: String, _ written: Int, _ added: Int) -> Void)?
        public var fatal: ((_ message: String) -> Void)?
        /// The path is that of the copy.
        public var conflict: ((_ path: String, _ existing: ItemKind, _ new: ItemKind) -> Void)?
        public var failed: ((_ path: String, _ error: Int32) -> Int32)?
        public init() {}
    }

    public struct Options: Sendable {
        public var unpacks: ArchiveReader.Format?
        public var copiesAttributes = false
        /// Something that a copy can't do.
        public var refusal: String?
        public init() {}
    }

    /// How a copy ended.
    public enum Outcome: Int32, Sendable { case complete, incomplete, ended }

    private enum Ending: Error { case ended }

    public var handlers = Handlers()
    private let isCancelled = Atomic(false)
    private var isIncomplete = false
    private var options = Options()

    /// How much of a file is written at a time.
    private static let part = 1 << 17

    public init() {}

    /// Ends the copy that is going on, from any thread.
    public func cancel() { isCancelled.store(true, ordering: .relaxed) }

    public func copy(_ source: String?, to destination: String?, _ options: Options = Options()) -> Outcome {
        isCancelled.store(false, ordering: .relaxed)
        (isIncomplete, self.options) = (false, options)
        func refuse(_ message: String) -> Outcome {
            handlers.fatal?(message)
            return .incomplete
        }
        if let refusal = options.refusal { return refuse(refusal) }
        guard let source, let destination else { return refuse("If the source is a filesystem, the fromObj argument cannot be nil") }
        guard let real = realpath(source, nil) else { return refuse("Cannot get the real path for source '\(source)'") }
        let path = String(cString: real)
        free(real)
        do {
            if let format = options.unpacks { try unpack(path, format, into: destination) } else { try copyFiles(path, destination) }
        } catch { return .ended }
        return isIncomplete ? .incomplete : .complete
    }

    /// How many items an archive has, or an `errno`.
    public static func count(_ archive: String) -> (error: Int32, count: Int?) {
        guard let data = contents(archive) else { return (errno, nil) }
        let plain = data.withUnsafeBytes(Inflate.gunzipped)
        return (plain.map { $0 as any ContiguousBytes } ?? data).withUnsafeBytes { data in
            guard let format = ArchiveReader.format(of: data), var reader = try? ArchiveReader(data, format) else { return (3, nil) }
            var count = 0
            do { while try reader.next() != nil { count += 1 } } catch { return (1, nil) }
            return (0, count)
        }
    }

    private static func contents(_ path: String) -> Data? {
        // Not a folder, nor something that has no end.
        var info = stat()
        guard stat(path, &info) == 0 else { return nil }
        guard info.st_mode & S_IFMT == S_IFREG else { errno = 3; return nil }
        return try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
    }

    // MARK: Steps

    private func check() throws(Ending) { if isCancelled.load(ordering: .relaxed) { throw .ended } }

    /// Whether an item is wanted.
    private func begins(_ name: String, _ kind: ItemKind, _ size: Int) throws(Ending) -> Bool {
        let answer = handlers.started?(name, kind, size) ?? 0
        try check()
        if answer == 2 { throw .ended }
        return answer != 1
    }

    private func finish(_ name: String, _ kind: ItemKind, _ size: Int) throws(Ending) {
        handlers.finished?(name, kind, size)
        try check()
    }

    private func fail(_ path: String, _ error: Int32) throws(Ending) {
        let answer = handlers.failed?(path, error) ?? 0
        try check()
        if answer >= 2 { throw .ended }
        if answer != 1 { isIncomplete = true }
    }

    private static func kind(at path: String) -> ItemKind? {
        var info = stat()
        guard lstat(path, &info) == 0 else { return nil }
        return kind(info)
    }

    private static func kind(_ info: stat) -> ItemKind { info.st_mode & S_IFMT == S_IFDIR ? .directory : info.st_mode & S_IFMT == S_IFLNK ? .link : .file }

    /// Whether an item can go where it should. Only a folder can be in a folder's place, and nothing else.
    private func hasPlace(_ path: String, _ kind: ItemKind) throws(Ending) -> Bool {
        guard let existing = Self.kind(at: path), (existing == .directory) != (kind == .directory) else { return true }
        handlers.conflict?(path, existing, kind)
        try check()
        try fail(path, existing == .directory ? EISDIR : ENOTDIR)
        return false
    }

    private static func makeDirectories(_ path: String) -> Int32 {
        var info = stat()
        if stat(path, &info) == 0 { return info.st_mode & S_IFMT == S_IFDIR ? 0 : ENOTDIR }
        let parent = (path as NSString).deletingLastPathComponent
        if !parent.isEmpty, parent != path {
            let error = makeDirectories(parent)
            if error != 0 { return error }
        }
        return mkdir(path, 0o777) == 0 || errno == EEXIST ? 0 : errno
    }

    private static func setTime(_ path: String, _ seconds: Int, _ nanoseconds: Int = 0) {
        var times = [timespec(), timespec()]
        times[0].tv_sec = seconds
        times[0].tv_nsec = nanoseconds
        times[1] = times[0]
        _ = utimensat(AT_FDCWD, path, times, AT_SYMLINK_NOFOLLOW)
    }

    /// Writes a new file from parts that `next` gives, until one is empty. Nothing stays of one that isn't complete.
    private func write(_ name: String, _ path: String, mode: mode_t, _ next: () throws -> ArraySlice<UInt8>) throws(Ending) -> Bool {
        // What was there goes, and a link with it rather than what it names.
        unlink(path)
        let file = open(path, O_WRONLY | O_CREAT | O_EXCL, mode)
        guard file >= 0 else {
            try fail(path, errno)
            return false
        }
        var code: Int32 = 0, written = 0
        var ending: Ending?
        do {
            while true {
                let part = try next()
                if part.isEmpty { break }
                var done = 0
                while done < part.count {
                    #if canImport(Darwin)
                    let count = part.withUnsafeBytes { Darwin.write(file, $0.baseAddress! + done, $0.count - done) }
                    #elseif canImport(Glibc)
                    let count = part.withUnsafeBytes { Glibc.write(file, $0.baseAddress! + done, $0.count - done) }
                    #else
                    let count = part.withUnsafeBytes { Musl.write(file, $0.baseAddress! + done, $0.count - done) }
                    #endif
                    if count < 0 && errno == EINTR { continue }
                    guard count > 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
                    done += count
                }
                written += part.count
                handlers.updated?(name, written, part.count)
                try check()
            }
        } catch let failure as Ending { ending = failure } catch { code = (error as? POSIXError)?.code.rawValue ?? EIO }
        close(file)
        if ending != nil || code != 0 { unlink(path) }
        if let ending { throw ending }
        if code != 0 { try fail(path, code) }
        return code == 0
    }

    private func link(_ target: String, _ path: String) throws(Ending) -> Bool {
        unlink(path)
        if symlink(target, path) == 0 { return true }
        try fail(path, errno)
        return false
    }

    // MARK: Files

    private func copyFiles(_ source: String, _ destination: String) throws(Ending) {
        var info = stat()
        guard lstat(source, &info) == 0 else { return try fail(source, errno) }
        if Self.kind(info) == .directory {
            let error = Self.makeDirectories(destination)
            if error != 0 { return try fail(destination, error) }
            try copyContents(source, destination, ".")
            Self.finishDirectory(destination, info)
            return
        }
        let name = (source as NSString).lastPathComponent
        var target = destination, place = stat()
        // Into a folder that is there already.
        if stat(destination, &place) == 0, Self.kind(place) == .directory {
            target = destination + "/" + name
        } else {
            let parent = (destination as NSString).deletingLastPathComponent
            let error = parent.isEmpty ? 0 : Self.makeDirectories(parent)
            if error != 0 { return try fail(destination, error) }
        }
        var other = stat()
        if stat(target, &other) == 0, other.st_ino == info.st_ino, other.st_dev == info.st_dev { return }
        try copyItem(source, target, "./" + name)
    }

    private static func finishDirectory(_ path: String, _ info: stat) {
        chmod(path, info.st_mode & 0o7777)
        #if canImport(Darwin)
        setTime(path, info.st_mtimespec.tv_sec, info.st_mtimespec.tv_nsec)
        #else
        setTime(path, info.st_mtim.tv_sec, info.st_mtim.tv_nsec)
        #endif
    }

    private func copyContents(_ source: String, _ target: String, _ name: String) throws(Ending) {
        guard let directory = opendir(source) else { return try fail(source, errno) }
        var names: [String] = []
        // In the order that the file system has.
        while let entry = readdir(directory) {
            let name = withUnsafePointer(to: &entry.pointee.d_name) { $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) } }
            if name != ".", name != ".." { names.append(name) }
        }
        closedir(directory)
        for one in names { try copyItem(source + "/" + one, target + "/" + one, name + "/" + one) }
    }

    private func copyItem(_ source: String, _ target: String, _ name: String) throws(Ending) {
        var info = stat()
        guard lstat(source, &info) == 0 else { return try fail(source, errno) }
        let kind = Self.kind(info), size = kind == .file ? Int(info.st_size) : 0
        guard try hasPlace(target, kind), try begins(name, kind, size) else { return }
        switch kind {
        case .directory:
            // It can be written into until all is there.
            guard mkdir(target, 0o700) == 0 || errno == EEXIST else { return try fail(target, errno) }
            try copyContents(source, target, name)
            copyAttributes(source, target)
            Self.finishDirectory(target, info)
        case .link:
            var bytes = [CChar](repeating: 0, count: 4097)
            guard readlink(source, &bytes, 4096) >= 0 else { return try fail(source, errno) }
            guard try link(bytes.withUnsafeBufferPointer { String(cString: $0.baseAddress!) }, target) else { return }
        case .file:
            guard info.st_mode & S_IFMT == S_IFREG else { return try fail(source, EINVAL) }
            let file = open(source, O_RDONLY)
            guard file >= 0 else { return try fail(source, errno) }
            defer { close(file) }
            var buffer = [UInt8](repeating: 0, count: Self.part)
            guard try write(name, target, mode: 0o600, {
                let count = read(file, &buffer, buffer.count)
                guard count >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
                return buffer[..<count]
            }) else { return }
            copyAttributes(source, target)
            Self.finishDirectory(target, info)
        }
        try finish(name, kind, size)
    }

    private func copyAttributes(_ source: String, _ target: String) {
        #if canImport(Darwin)
        guard options.copiesAttributes else { return }
        let size = listxattr(source, nil, 0, XATTR_NOFOLLOW)
        guard size > 0 else { return }
        var names = [UInt8](repeating: 0, count: size)
        let count = names.withUnsafeMutableBytes { listxattr(source, $0.baseAddress!.assumingMemoryBound(to: CChar.self), size, XATTR_NOFOLLOW) }
        guard count > 0 else { return }
        for name in names[..<count].split(separator: 0) {
            let name = String(decoding: name, as: UTF8.self), length = getxattr(source, name, nil, 0, 0, XATTR_NOFOLLOW)
            guard length >= 0 else { continue }
            var value = [UInt8](repeating: 0, count: max(length, 1))
            guard getxattr(source, name, &value, length, 0, XATTR_NOFOLLOW) == length else { continue }
            setxattr(target, name, value, length, 0, XATTR_NOFOLLOW)
        }
        #endif
    }

    // MARK: Archives

    /// A name's parts without those that would lead out of the folder.
    static func parts(_ name: String) -> [String] {
        var out: [String] = []
        for part in name.split(separator: "/") where part != "." {
            if part == ".." { _ = out.popLast() } else { out.append(String(part)) }
        }
        return out
    }

    private func unpack(_ source: String, _ format: ArchiveReader.Format, into folder: String) throws(Ending) {
        let error = Self.makeDirectories(folder)
        if error != 0 { return try fail(folder, error) }
        guard let data = Self.contents(source) else { return try fail(source, errno) }
        let mask = umask(0)
        umask(mask)
        var ending: Ending?
        data.withUnsafeBytes { data in
            do {
                var reader = try ArchiveReader(data, format)
                try unpack(&reader, folder, mask)
            } catch {
                if let error = error as? ArchiveError { handlers.fatal?(error.message) }
                ending = .ended
            }
        }
        if let ending { throw ending }
    }

    /// The items of an archive. An error of the archive itself ends the copy.
    private func unpack(_ reader: inout ArchiveReader, _ folder: String, _ mask: mode_t) throws {
        var open: [(name: String, path: String, item: ArchiveItem)] = []
        // Links are made last, so that nothing in the archive is written through one.
        var links: [(name: String, path: String, target: String, item: ArchiveItem)] = []
        func leave(_ path: String?) throws(Ending) {
            while let last = open.last, path.map({ !$0.hasPrefix(last.path + "/") }) ?? true {
                open.removeLast()
                if let mode = last.item.mode { chmod(last.path, mode_t(mode)) }
                if let time = last.item.modified { Self.setTime(last.path, time) }
                try finish(last.name, .directory, 0)
            }
        }
        while true {
            guard let item = try reader.next() else { break }
            let parts = Self.parts(item.name)
            if parts.isEmpty { continue }
            let name = (item.name.hasPrefix("/") ? "/" : "") + parts.joined(separator: "/"), path = folder + "/" + parts.joined(separator: "/")
            try leave(path)
            // QUIRK: a link in a zip is told as a file with the size of what it names, and one in a cpio archive as a link. Observed with
            // `BOMCopierCopyWithOptions` on macOS 27.0. Pinned by test_archives in Tests/main.m.
            let told: ItemKind = item.kind == .link && reader.format == .zip ? .file : item.kind
            guard try begins(name, told, told == .file ? item.size : 0) else { continue }
            guard try makeParents(folder, parts.dropLast()), try hasPlace(path, item.kind) else { continue }
            if item.kind == .directory {
                guard mkdir(path, 0o777) == 0 || errno == EEXIST else { try fail(path, errno); continue }
                open.append((name, path, item))
                continue
            }
            let bytes = try reader.contents(item)
            if item.kind == .link {
                links.append((name, path, String(decoding: bytes, as: UTF8.self), item))
                continue
            }
            var at = 0
            guard try write(name, path, mode: 0o600, {
                defer { at += Self.part }
                return at < bytes.count ? bytes[at..<min(at + Self.part, bytes.count)] : []
            }) else { continue }
            chmod(path, item.mode.map { mode_t($0) } ?? 0o666 & ~mask)
            if let time = item.modified { Self.setTime(path, time) }
            try finish(name, .file, item.size)
        }
        try leave(nil)
        for one in links {
            guard try hasPlace(one.path, .link), try link(one.target, one.path) else { continue }
            if let time = one.item.modified { Self.setTime(one.path, time) }
            if reader.format == .zip {
                handlers.updated?(one.name, one.item.size, one.item.size)
                try check()
                try finish(one.name, .file, one.item.size)
            } else {
                try finish(one.name, .link, 0)
            }
        }
    }

    /// The folders that an item is in. A link among them isn't followed: it could lead anywhere.
    private func makeParents(_ folder: String, _ parts: ArraySlice<String>) throws(Ending) -> Bool {
        var path = folder
        for part in parts {
            path += "/" + part
            switch Self.kind(at: path) {
            case .directory: continue
            case nil where mkdir(path, 0o777) == 0: continue
            case nil: try fail(path, errno)
            default: try fail(path, ENOTDIR)
            }
            return false
        }
        return true
    }
}
