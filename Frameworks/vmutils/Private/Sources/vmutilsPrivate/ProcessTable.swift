#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// One running process.
public struct ProcessEntry: Equatable, Sendable {
    /// The process's number.
    public var pid: Int32
    /// The number of the user it runs as.
    public var owner: UInt32
    /// The name of the program it runs.
    public var name: String

    public init(pid: Int32, owner: UInt32, name: String) {
        (self.pid, self.owner, self.name) = (pid, owner, name)
    }
}

/// The processes a list shows.
public enum ProcessTable {
    /// Those of one user that have a name, in the order of their numbers. A name ends at its first line break, and a
    /// number that comes twice is kept once.
    public static func shown(_ all: [ProcessEntry], owner: UInt32) -> [ProcessEntry] {
        var seen = Set<Int32>(), kept: [ProcessEntry] = []
        for var entry in all where entry.owner == owner && entry.pid > 0 {
            entry.name = String(entry.name.prefix { $0 != "\n" && $0 != "\r" })
            guard !entry.name.isEmpty, seen.insert(entry.pid).inserted else { continue }
            kept.append(entry)
        }
        return kept.sorted { $0.pid < $1.pid }
    }

    /// The processes of the user this program runs as.
    public static func own() -> [ProcessEntry] { shown(running(), owner: getuid()) }

    /// Every process the system tells this program about.
    public static func running() -> [ProcessEntry] {
        #if canImport(Darwin)
        var request: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_ALL]
        // The table can grow between asking for its size and for its contents, so there is room to spare, and another try.
        for _ in 0..<4 {
            var size = 0
            guard sysctl(&request, UInt32(request.count), nil, &size, nil, 0) == 0, size > 0 else { return [] }
            size += size / 8 + MemoryLayout<kinfo_proc>.stride * 8
            var table = [kinfo_proc](repeating: kinfo_proc(), count: size / MemoryLayout<kinfo_proc>.stride)
            size = table.count * MemoryLayout<kinfo_proc>.stride
            guard sysctl(&request, UInt32(request.count), &table, &size, nil, 0) == 0 else { continue }
            return table.prefix(size / MemoryLayout<kinfo_proc>.stride).map { process in
                let name = withUnsafeBytes(of: process.kp_proc.p_comm) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
                return ProcessEntry(pid: process.kp_proc.p_pid, owner: process.kp_eproc.e_ucred.cr_uid, name: name)
            }
        }
        return []
        #elseif os(Linux)
        guard let directory = opendir("/proc") else { return [] }
        defer { closedir(directory) }
        var entries: [ProcessEntry] = []
        while let item = readdir(directory) {
            let file = withUnsafeBytes(of: item.pointee.d_name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            guard let pid = Int32(file) else { continue }
            var status = stat()
            guard stat("/proc/\(file)", &status) == 0, let name = contents("/proc/\(file)/comm") else { continue }
            entries.append(ProcessEntry(pid: pid, owner: status.st_uid, name: name))
        }
        return entries
        #else
        return []
        #endif
    }

    #if os(Linux)
    /// The start of a small file as text.
    private static func contents(_ path: String) -> String? {
        guard let file = fopen(path, "r") else { return nil }
        defer { fclose(file) }
        var bytes = [UInt8](repeating: 0, count: 256)
        let count = fread(&bytes, 1, bytes.count, file)
        return String(decoding: bytes.prefix(count), as: UTF8.self)
    }
    #endif
}
