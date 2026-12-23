#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Checks passwords against the hashes in a shadow file, which only privileged programs can read.
public struct Passwords: Sendable {
    public enum Answer: Equatable, Sendable {
        case right, wrong
        /// There is no hash to check it with.
        case unsupported
    }

    /// Hashes a password the way a hash was made.
    public typealias Hash = @Sendable (_ password: String, _ hash: String) -> String?

    private let path: String
    private let hash: Hash

    public init(path: String = "/etc/shadow", hash: @escaping Hash = Passwords.systemHash) { (self.path, self.hash) = (path, hash) }

    public func check(_ password: String, user: String) -> Answer {
        // An account that has no password, or is locked, has no hash.
        guard let known = storedHash(of: user), let first = known.first, first != "!", first != "*",
              let made = hash(password, known) else { return .unsupported }
        return made == known ? .right : .wrong
    }

    private func storedHash(of user: String) -> String? {
        guard let file = fopen(path, "r") else { return nil }
        defer { fclose(file) }
        var line: UnsafeMutablePointer<CChar>?
        var capacity = 0
        defer { free(line) }
        while getline(&line, &capacity, file) >= 0, let line {
            let fields = String(cString: line).split(separator: ":", maxSplits: 2, omittingEmptySubsequences: false)
            if fields.count > 1, fields[0] == user { return fields[1].trimmingSuffix("\n") }
        }
        return nil
    }

    /// The C library's crypt, which on Linux is in a library of its own that may not be there.
    public static let systemHash: Hash = { password, hash in
        typealias Crypt = @convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?
        let library = dlopen("libcrypt.so.1", RTLD_NOW | RTLD_LOCAL) ?? dlopen("libcrypt.so.2", RTLD_NOW | RTLD_LOCAL) ?? dlopen(nil, RTLD_NOW)
        guard let library, let symbol = dlsym(library, "crypt") else { return nil }
        return unsafeBitCast(symbol, to: Crypt.self)(password, hash).map { String(cString: $0) }
    }
}

extension Substring {
    fileprivate func trimmingSuffix(_ suffix: String) -> String { String(hasSuffix(suffix) ? dropLast(suffix.count) : self) }
}
