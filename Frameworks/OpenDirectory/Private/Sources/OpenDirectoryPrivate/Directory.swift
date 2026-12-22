#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Where users and groups are kept.
public protocol Directory: Sendable {
    func users() -> [Entry]
    func groups() -> [Entry]
    func user(named name: String) -> Entry?
    func group(named name: String) -> Entry?
}

extension Directory {
    public func user(named name: String) -> Entry? { users().first { $0.name == name } }
    public func group(named name: String) -> Entry? { groups().first { $0.name == name } }

    public func record(type: String, name: String) -> Entry? {
        switch type {
        case RecordTypes.users: user(named: name)
        case RecordTypes.groups: group(named: name)
        default: nil
        }
    }

    /// The records of a type; a type with none here has an empty list.
    public func records(type: String) -> [Entry] {
        switch type {
        case RecordTypes.users: users()
        case RecordTypes.groups: groups()
        default: []
        }
    }
}

/// A lock around the C library's calls, which share their results' memory.
private final class Lock: @unchecked Sendable {
    private let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)

    init() { pthread_mutex_init(mutex, nil) }
    deinit {
        pthread_mutex_destroy(mutex)
        mutex.deallocate()
    }

    func callAsFunction<Result>(_ body: () -> Result) -> Result {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        return body()
    }
}

/// The system's users and groups, as the C library finds them.
public struct SystemDirectory: Directory {
    private static let lock = Lock()

    public init() {}

    private static func text(_ pointer: UnsafePointer<CChar>?) -> String { pointer.map { String(cString: $0) } ?? "" }

    private static func entry(_ user: passwd) -> Entry {
        // The field with the person's name can have more after a comma.
        let realName = text(user.pw_gecos).prefix { $0 != "," }
        return Entry(name: text(user.pw_name), realName: String(realName), id: user.pw_uid,
                     kind: .user(primaryGroup: user.pw_gid, home: text(user.pw_dir), shell: text(user.pw_shell)))
    }

    private static func entry(_ group: group) -> Entry {
        var members: [String] = []
        var next = group.gr_mem
        while let member = next?.pointee {
            members.append(text(member))
            next = next?.successor()
        }
        return Entry(name: text(group.gr_name), id: group.gr_gid, kind: .group(members: members))
    }

    /// The C library can list a record once for each place it is kept in. The first is the one a search finds.
    private static func unique(_ entries: [Entry]) -> [Entry] {
        var names: Set<String> = []
        return entries.filter { names.insert($0.name).inserted }
    }

    public func user(named name: String) -> Entry? {
        SystemDirectory.lock { getpwnam(name).map { SystemDirectory.entry($0.pointee) } }
    }

    public func group(named name: String) -> Entry? {
        SystemDirectory.lock { getgrnam(name).map { SystemDirectory.entry($0.pointee) } }
    }

    public func users() -> [Entry] {
        SystemDirectory.lock {
            setpwent()
            defer { endpwent() }
            var found: [Entry] = []
            while let user = getpwent() { found.append(SystemDirectory.entry(user.pointee)) }
            return SystemDirectory.unique(found)
        }
    }

    public func groups() -> [Entry] {
        SystemDirectory.lock {
            setgrent()
            defer { endgrent() }
            var found: [Entry] = []
            while let group = getgrent() { found.append(SystemDirectory.entry(group.pointee)) }
            return SystemDirectory.unique(found)
        }
    }
}
