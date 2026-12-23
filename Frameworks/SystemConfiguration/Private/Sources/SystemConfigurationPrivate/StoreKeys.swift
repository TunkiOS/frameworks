#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The names under which the dynamic store has things.
public enum StoreKey {
    public static let state = "State:", setup = "Setup:"
    public static let computerName = "Setup:/System", hostNames = "Setup:/Network/HostNames"
    public static let consoleUser = "State:/Users/ConsoleUser", proxies = "State:/Network/Global/Proxies"

    public static func global(_ domain: String, _ entity: String) -> String { "\(domain)/Network/Global/\(entity)" }
    public static func interfaces(_ domain: String) -> String { "\(domain)/Network/Interface" }
    public static func interface(_ domain: String, _ name: String, _ entity: String?) -> String { joined("\(domain)/Network/Interface/\(name)", entity) }
    public static func service(_ domain: String, _ identifier: String, _ entity: String?) -> String { joined("\(domain)/Network/Service/\(identifier)", entity) }
    private static func joined(_ path: String, _ entity: String?) -> String { entity.map { "\(path)/\($0)" } ?? path }
}

/// An extended regular expression that a whole key has to match.
public final class KeyPattern {
    private var expression = regex_t()

    public init?(_ text: String) {
        // Not only the pattern but also each of its alternatives has to reach from one end to the other.
        let anchored = "^(\(text))$"
        // A parenthesis too few or too many in the pattern must not pair up with the ones around it.
        var alone = regex_t()
        guard regcomp(&alone, text, REG_EXTENDED | REG_NOSUB) == 0 else { return nil }
        regfree(&alone)
        guard regcomp(&expression, anchored, REG_EXTENDED | REG_NOSUB) == 0 else { return nil }
    }
    deinit { regfree(&expression) }

    public func matches(_ key: String) -> Bool { regexec(&expression, key, 0, nil, 0) == 0 }
}

/// The keys a session wants to hear of, and those that have changed since it last asked.
public struct KeyWatch {
    private var keys: Set<String> = [], patterns: [KeyPattern] = []
    private var changed: [String] = []
    public init() {}

    public mutating func watch(_ keys: [String], patterns: [String]) throws {
        let compiled = try patterns.map { text in
            guard let pattern = KeyPattern(text) else { throw Failure(.invalidArgument) }
            return pattern
        }
        (self.keys, self.patterns) = (Set(keys), compiled)
    }

    /// Notes keys that changed. The answer is whether the session has to be told.
    public mutating func note(_ keys: some Sequence<String>) -> Bool {
        let wanted = keys.filter { key in !changed.contains(key) && (self.keys.contains(key) || patterns.contains { $0.matches(key) }) }
        changed += wanted
        return !wanted.isEmpty
    }

    /// What has changed, which is forgotten with this.
    public mutating func take() -> [String] {
        defer { changed = [] }
        return changed
    }
}

/// The keys whose values differ, in order.
public func changedKeys(from old: StoreDictionary, to new: StoreDictionary) -> [String] {
    Set(old.keys).union(new.keys).filter { old[$0] != new[$0] }.sorted()
}
