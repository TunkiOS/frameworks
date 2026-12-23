/// Preferences as a tree of dictionaries, whose places have paths such as "/System/Network". A place can be a link to another one.
public struct PreferenceTree: Equatable {
    static let linkKey = "__LINK__"
    public var root: StoreDictionary
    public init(_ root: StoreDictionary = [:]) { self.root = root }

    private static func components(_ path: String) throws -> [String] {
        guard path.hasPrefix("/") else { throw Failure(.noKey) }
        return path.split(separator: "/").map(String.init)
    }

    /// The way to a place, with the links before its last part followed.
    private func resolved(_ path: String) throws -> [String] {
        var parts = try Self.components(path), depth = 0, index = 0, here = root
        while index < parts.count - 1 {
            // Something that isn't there, or isn't a dictionary, is for the caller to find.
            guard let next = here[parts[index]]?.dictionary else { return parts }
            if let link = next[Self.linkKey]?.string {
                depth += 1
                guard depth <= 8 else { throw Failure(.tooManyLinks) }
                parts = try Self.components(link) + parts[(index + 1)...]
                (index, here) = (0, root)
            } else {
                (index, here) = (index + 1, next)
            }
        }
        return parts
    }

    private func raw(_ parts: [String]) -> StoreDictionary? {
        parts.reduce(Optional(root)) { $0?[$1]?.dictionary }
    }

    /// The dictionary at a place. If the place is a link, it is the one that the link leads to.
    public func value(at path: String) throws -> StoreDictionary {
        guard let value = raw(try resolved(path)) else { throw Failure(.noKey) }
        guard let link = value[Self.linkKey]?.string else { return value }
        guard let target = raw(try resolved(link)) else { throw Failure(.noKey) }
        return target
    }

    /// Where a link leads.
    public func link(at path: String) throws -> String {
        guard let link = raw(try resolved(path))?[Self.linkKey]?.string else { throw Failure(.noKey) }
        return link
    }

    public mutating func set(_ value: StoreDictionary, at path: String) throws {
        let parts = try resolved(path)
        guard Self.put(value, at: parts[...], in: &root) else { throw Failure(.noKey) }
    }

    private static func put(_ value: StoreDictionary, at parts: ArraySlice<String>, in place: inout StoreDictionary) -> Bool {
        guard let first = parts.first else {
            place = value
            return true
        }
        var next: StoreDictionary = [:]
        if parts.count > 1, let existing = place[first] {
            guard let dictionary = existing.dictionary else { return false }
            next = dictionary
        }
        guard put(value, at: parts.dropFirst(), in: &next) else { return false }
        place[first] = .dictionary(next)
        return true
    }

    public mutating func setLink(_ link: String, at path: String) throws {
        _ = try value(at: link)
        try set([Self.linkKey: .string(link)], at: path)
    }

    /// Removes a place, and with it those above that have nothing else.
    public mutating func remove(at path: String) throws {
        let parts = try resolved(path)
        guard raw(parts) != nil else { throw Failure(.noKey) }
        Self.remove(parts[...], from: &root)
    }

    private static func remove(_ parts: ArraySlice<String>, from place: inout StoreDictionary) {
        guard let first = parts.first else { return place = [:] }
        guard var next = place[first]?.dictionary else { return }
        remove(parts.dropFirst(), from: &next)
        place[first] = next.isEmpty ? nil : .dictionary(next)
    }

    /// Makes an empty place under another one, and answers its path.
    public mutating func addChild(_ identifier: String, at path: String) throws -> String {
        let child = "\(path == "/" ? "" : path)/\(identifier)"
        try set([:], at: child)
        return child
    }

    /// Changes the dictionary at a place, or begins with an empty one if there is none.
    mutating func update(_ path: String, _ change: (inout StoreDictionary) -> Void) throws {
        var value = (try? value(at: path)) ?? [:]
        change(&value)
        try set(value, at: path)
    }

    // MARK: Names of the machine

    public mutating func setComputerName(_ name: String?, encoding: UInt32) throws {
        try update("/System/System") {
            $0["ComputerName"] = name.map(StoreValue.string)
            $0["ComputerNameEncoding"] = name.map { _ in .integer(Int64(encoding)) }
        }
    }

    /// Sets the name of the machine on its local network, which has to be a single part of a domain's name.
    public mutating func setLocalHostName(_ name: String?) throws {
        if let name {
            let isValid = name.utf8.allSatisfy { (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0) || $0 == 45 }
            guard isValid, (1...63).contains(name.utf8.count), !name.hasPrefix("-"), !name.hasSuffix("-") else { throw Failure(.invalidArgument) }
        }
        try update("/System/Network/HostNames") { $0["LocalHostName"] = name.map(StoreValue.string) }
    }
}
