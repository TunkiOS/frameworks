import Foundation

/// The contents of a pasteboard: items, each with flavors (a type and its
/// data, nil while only promised), and how many times the contents have
/// been replaced. Pasteboards of one name share one set of contents.
public final class PasteboardContents: @unchecked Sendable {
    /// One flavor of an item.
    public struct Flavor {
        /// The type name.
        public var type: String
        /// The bytes, or nil while they are promised.
        public var data: Data?

        /// Makes a flavor.
        public init(type: String, data: Data?) {
            self.type = type
            self.data = data
        }
    }

    /// One item: flavors in the order they were added.
    public final class Item {
        /// The flavors.
        public var flavors: [Flavor]

        /// Makes an item with flavors.
        public init(flavors: [Flavor] = []) { self.flavors = flavors }

        /// The types, in order.
        public var types: [String] { flavors.map(\.type) }

        /// Sets the data of a type. A type the item has takes the data in
        /// place of the one it had; a type it lacks is added.
        public func set(_ data: Data?, forType type: String) {
            if let index = flavors.firstIndex(where: { $0.type == type }) {
                flavors[index].data = data
            } else {
                flavors.append(Flavor(type: type, data: data))
            }
        }

        /// The data of a type, nil if the type is absent or promised.
        public func data(forType type: String) -> Data? { flavors.first { $0.type == type }?.data }

        /// A copy that shares nothing with the item.
        public func copy() -> Item { Item(flavors: flavors) }
    }

    /// The items.
    public var items: [Item] = []
    /// How many times the contents have been cleared or declared anew.
    public var changeCount = 0
    /// The name the contents were found under.
    public let name: String

    /// Makes empty contents under a name.
    public init(name: String) { self.name = name }

    /// Throws the items away and counts a change; the count is returned.
    @discardableResult
    public func clear() -> Int {
        items = []
        changeCount += 1
        return changeCount
    }

    private static let lock = NSLock()
    nonisolated(unsafe) private static var named: [String: PasteboardContents] = [:]

    /// The contents of the name, made on first use.
    public static func contents(named name: String) -> PasteboardContents {
        lock.lock(); defer { lock.unlock() }
        if let found = named[name] { return found }
        let made = PasteboardContents(name: name)
        named[name] = made
        return made
    }

    /// Contents under a name that no other has.
    public static func uniqueContents() -> PasteboardContents {
        contents(named: "CFPasteboardUnique-" + String(UInt32.random(in: 0...UInt32.max)) + String(UInt32.random(in: 0...99_999)))
    }

    /// Forgets the contents of the name.
    public static func discard(named name: String) {
        lock.lock(); defer { lock.unlock() }
        named[name] = nil
    }

    /// The older type names a type is also offered under.
    ///
    /// QUIRK: a pasteboard lists a text, TIFF, PNG, RTF, HTML or color type
    /// together with the older names of the same data (the RTF type also
    /// brings the UTF-16 text names); observed on macOS 27.0.1, pinned by
    /// PasteboardTests.
    public static func legacyNames(of type: String) -> [String] {
        switch type {
        case "public.utf8-plain-text": return ["NSStringPboardType"]
        case "public.tiff": return ["NeXT TIFF v4.0 pasteboard type"]
        case "public.png": return ["Apple PNG pasteboard type"]
        case "public.rtf": return ["NeXT Rich Text Format v1.0 pasteboard type", "public.utf16-external-plain-text", "CorePasteboardFlavorType 0x75743136"]
        case "public.html": return ["Apple HTML pasteboard type"]
        case "com.apple.cocoa.pasteboard.color": return ["NSColor pasteboard type"]
        default: return []
        }
    }

    /// The type a legacy name stands for, or the name itself.
    public static func canonical(_ type: String) -> String {
        for candidate in ["public.utf8-plain-text", "public.tiff", "public.png", "public.rtf", "public.html", "com.apple.cocoa.pasteboard.color"]
        where legacyNames(of: candidate).contains(type) && type != "public.utf16-external-plain-text" { return candidate }
        return type
    }

    /// The types of all the items, each followed by its older names, without repeats.
    public var expandedTypes: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for type in items.flatMap(\.types) {
            for name in [type] + Self.legacyNames(of: type) where seen.insert(name).inserted { result.append(name) }
        }
        return result
    }
}
