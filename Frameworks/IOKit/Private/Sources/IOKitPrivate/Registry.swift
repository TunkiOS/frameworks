/// Something in the registry: a service, or the root above all of them.
public final class RegistryEntry {
    public let className: String
    public let name: String
    /// What tells the entry from others of its name, as it stands after the "@" in a path.
    public let location: String?
    public var properties: [String: RegistryValue]
    public internal(set) var identifier: UInt64 = 0
    public internal(set) weak var parent: RegistryEntry?
    public internal(set) var children: [RegistryEntry] = []
    /// False once the entry has left the registry.
    public internal(set) var isRegistered = false

    public init(className: String, name: String, location: String? = nil, properties: [String: RegistryValue] = [:]) {
        self.className = className
        self.name = name
        self.location = location
        self.properties = properties
    }

    public var isService: Bool { conforms(to: "IOService") }
    public func conforms(to name: String) -> Bool { ClassTree.class(className, isKindOf: name) }

    var pathComponent: String { location.map { name + "@" + $0 } ?? name }
    /// The entries above this one, the nearest first.
    var ancestors: [RegistryEntry] { Array(sequence(first: self, next: \.parent).dropFirst()) }
    /// The entries below this one. Each comes before those below it.
    var descendants: [RegistryEntry] { children.flatMap { [$0] + $0.descendants } }
}

/// How a search or an iterator goes through the registry.
public struct RegistryWalk: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let recursively = RegistryWalk(rawValue: 1)
    public static let parents = RegistryWalk(rawValue: 2)
}

/// The tree of everything the machine has, seen through its planes.
///
/// Every entry is in the service plane. Of the others there is only what programs look for: the platform's own entry in the device tree.
public final class Registry {
    public static let servicePlane = "IOService", deviceTreePlane = "IODeviceTree"
    private static let planes: Set<String> = [servicePlane, deviceTreePlane]

    public let root: RegistryEntry
    /// Goes up whenever an entry comes or goes.
    public private(set) var generation = 0
    private var lastIdentifier: UInt64 = 0x1_0000_0100

    public init() {
        root = RegistryEntry(className: "IORegistryEntry", name: "Root")
        root.identifier = lastIdentifier
        root.isRegistered = true
    }

    /// The platform's own entry, the first below the root.
    public var platform: RegistryEntry? { root.children.first }

    public func add(_ entry: RegistryEntry, to parent: RegistryEntry) {
        lastIdentifier += 1
        generation += 1
        entry.identifier = lastIdentifier
        entry.parent = parent
        entry.isRegistered = true
        parent.children.append(entry)
    }

    /// Takes an entry out, with everything below it, and gives those entries.
    @discardableResult
    public func remove(_ entry: RegistryEntry) -> [RegistryEntry] {
        guard entry.isRegistered, let parent = entry.parent else { return [] }
        parent.children.removeAll { $0 === entry }
        generation += 1
        let removed = [entry] + entry.descendants
        for entry in removed { entry.isRegistered = false }
        return removed
    }

    public func isPlane(_ name: String) -> Bool { Self.planes.contains(name) }

    /// Whether an entry is in a plane.
    ///
    /// QUIRK: every entry is in a plane that doesn't exist. Observed with IORegistryEntryInPlane on macOS 27.0; Tests/main.m pins it.
    public func contains(_ entry: RegistryEntry, plane: String) -> Bool {
        switch plane {
        case Self.deviceTreePlane: entry === root || entry === platform
        default: true
        }
    }

    public func children(of entry: RegistryEntry, plane: String) -> [RegistryEntry] {
        isPlane(plane) ? entry.children.filter { contains($0, plane: plane) } : []
    }

    public func parent(of entry: RegistryEntry, plane: String) -> RegistryEntry? {
        isPlane(plane) && contains(entry, plane: plane) ? entry.parent : nil
    }

    /// The entries an iterator goes through, which don't include the one it starts at.
    public func entries(from entry: RegistryEntry, plane: String, walk: RegistryWalk) -> [RegistryEntry] {
        let all = walk.contains(.parents) ? entry.ancestors : walk.contains(.recursively) ? entry.descendants : entry.children
        let present = all.filter { contains($0, plane: plane) }
        return walk == .parents ? Array(present.prefix(1)) : present
    }

    /// The path of an entry, which starts below the root. The root has none.
    public func path(of entry: RegistryEntry, plane: String) -> String? {
        guard isPlane(plane), entry !== root, contains(entry, plane: plane), entry.isRegistered else { return nil }
        // The platform's own entry is what the path starts at.
        let components = ([entry] + entry.ancestors).dropLast(2).reversed()
        return plane + ":/" + components.map(\.pathComponent).joined(separator: "/")
    }

    public func entry(at path: String) -> RegistryEntry? {
        guard let colon = path.firstIndex(of: ":"), path[path.index(after: colon)...].hasPrefix("/") else { return nil }
        let plane = String(path[..<colon])
        guard isPlane(plane), var entry = platform else { return nil }
        for component in path[path.index(after: colon)...].split(separator: "/") {
            guard let next = children(of: entry, plane: plane).first(where: { $0.pathComponent == component })
                ?? children(of: entry, plane: plane).first(where: { $0.name == component }) else { return nil }
            entry = next
        }
        return entry
    }

    /// A property of an entry, or of the first of those the walk goes through that has it.
    public func property(_ key: String, of entry: RegistryEntry, plane: String, walk: RegistryWalk) -> RegistryValue? {
        if let value = entry.properties[key] { return value }
        guard walk.contains(.recursively) else { return nil }
        return entries(from: entry, plane: plane, walk: walk).lazy.compactMap { $0.properties[key] }.first
    }

    /// The services that a matching dictionary describes.
    public func services(matching query: [String: RegistryValue]) -> [RegistryEntry] {
        root.descendants.filter { $0.isService && matches($0, query) }
    }
}
