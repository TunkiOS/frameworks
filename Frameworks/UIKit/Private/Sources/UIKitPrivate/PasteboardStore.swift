import Foundation
import Synchronization

// Pasteboards kept in the process: named boards of items, each item a set of
// representations keyed by type identifier.

/// The type identifiers UIKit's convenience properties read and write.
public enum PasteboardTypes {
    /// Text, in the order a string is looked for.
    public static let strings = ["public.utf8-plain-text", "public.text"]
    /// A URL.
    public static let urls = ["public.url"]
    /// A file's URL, beside `urls`.
    public static let fileURL = "public.file-url"
    /// The types an image is written as, the first one the image itself.
    public static let images = ["com.apple.uikit.image", "public.heic", "public.png", "public.jpeg"]
    /// A color.
    public static let colors = ["com.apple.uikit.color"]

    /// Whether a type is another or a kind of it, as far as is known without a list of types.
    public static func matches(_ type: String, _ other: String) -> Bool {
        type == other || (type == strings[0] && other == "public.text")
    }
}

/// One item: its values by type, and the order of the types.
public struct PasteboardItem {
    public let values: [String: Any]
    public let types: [String]

    /// Types that are not in the order given come after it, known ones first.
    public init(_ values: [String: Any], order: [String] = []) {
        self.values = values
        var seen = Set<String>()
        let first = order.filter { values[$0] != nil && seen.insert($0).inserted }
        let known = PasteboardTypes.strings + PasteboardTypes.images
        func place(_ type: String) -> (Int, String) { (known.firstIndex(of: type) ?? known.count, type) }
        types = first + values.keys.filter { !seen.contains($0) }.sorted { place($0) < place($1) }
    }

    /// The first type that is the one asked for or a kind of it.
    public func type(for wanted: String, matches: (String, String) -> Bool = PasteboardTypes.matches) -> String? {
        values[wanted] != nil ? wanted : types.first { matches($0, wanted) }
    }
}

/// One pasteboard: its items, and a count that changes with every write.
// Unchecked: every stored property is read and written only under `lock`,
// but the items hold `Any` values (strings, data, images, colors, objects
// of the caller's), which the compiler cannot prove `Sendable`. A board is
// shared by every part of the process, as the system's is, so it has to
// cross threads.
public final class PasteboardBoard: @unchecked Sendable {
    public let name: String
    private let lock = NSLock()
    private var storedItems: [PasteboardItem] = []
    private var count = 0

    init(name: String) { self.name = name }

    /// The items, in order.
    public var items: [PasteboardItem] {
        lock.lock(); defer { lock.unlock() }
        return storedItems
    }

    /// The number of writes so far.
    public var changeCount: Int {
        lock.lock(); defer { lock.unlock() }
        return count
    }

    /// Replaces the items; the change count goes up. Returns the types
    /// added and removed by the write.
    @discardableResult
    public func replace(with items: [PasteboardItem]) -> (added: [String], removed: [String]) {
        lock.lock()
        let before = Self.types(of: storedItems)
        storedItems = items
        count += 1
        let after = Self.types(of: items)
        lock.unlock()
        return (after.filter { !before.contains($0) }, before.filter { !after.contains($0) })
    }

    /// Adds items after the ones there.
    @discardableResult
    public func append(_ items: [PasteboardItem]) -> (added: [String], removed: [String]) {
        replace(with: self.items + items)
    }

    /// The types of the first item.
    public var types: [String] { items.first?.types ?? [] }

    /// Every type of the items, in the order first seen.
    static func types(of items: [PasteboardItem]) -> [String] {
        var seen = Set<String>()
        return items.flatMap(\.types).filter { seen.insert($0).inserted }
    }

    /// The items at some indexes, or every item. Indexes past the last item are skipped.
    public func items(at indexes: [Int]?) -> [PasteboardItem] {
        let all = items
        return indexes?.filter(all.indices.contains).map { all[$0] } ?? all
    }

    /// The indexes of the items that have any of the types, or a kind of one.
    public func indexes(withAnyOf types: [String], matches: (String, String) -> Bool = PasteboardTypes.matches) -> [Int] {
        let all = items
        return all.indices.filter { index in types.contains { all[index].type(for: $0, matches: matches) != nil } }
    }
}

/// The pasteboards of the process, by name.
public final class PasteboardStore: Sendable {
    /// The pasteboards every part of the process shares.
    public static let shared = PasteboardStore()

    private let boards = Mutex<[String: PasteboardBoard]>([:])

    public init() {}

    /// The pasteboard of a name, made if it is not there.
    ///
    /// QUIRK: on Mac Catalyst a pasteboard is answered for any name, even
    /// when asked not to create it and after it was removed; observed by
    /// asking for unknown names on Mac Catalyst 27.0, pinned by
    /// `pasteboardNames`.
    public func board(named name: String) -> PasteboardBoard {
        boards.withLock { boards in
            if let board = boards[name] { return board }
            let board = PasteboardBoard(name: name)
            boards[name] = board
            return board
        }
    }

    /// A pasteboard under a new name.
    public func uniqueBoard() -> PasteboardBoard {
        board(named: UUID().uuidString)
    }

    /// Forgets a pasteboard and its items.
    public func remove(named name: String) {
        boards.withLock { $0[name] = nil }
    }

    /// Whether a pasteboard of a name is kept.
    public func contains(named name: String) -> Bool {
        boards.withLock { $0[name] != nil }
    }
}
