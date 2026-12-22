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
    /// Images, in the order an image is looked for.
    public static let images = ["public.png", "public.jpeg", "com.compuserve.gif", "com.apple.uikit.image"]
    /// A color.
    public static let colors = ["com.apple.uikit.color"]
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
    private var storedItems: [[String: Any]] = []
    private var count = 0

    init(name: String) { self.name = name }

    /// The items, each a dictionary from type to value.
    public var items: [[String: Any]] {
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
    public func replace(with items: [[String: Any]]) -> (added: [String], removed: [String]) {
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
    public func append(_ items: [[String: Any]]) -> (added: [String], removed: [String]) {
        replace(with: self.items + items)
    }

    /// Every type on the board, in the order first seen.
    public var types: [String] { Self.types(of: items) }

    static func types(of items: [[String: Any]]) -> [String] {
        var seen: [String] = []
        for item in items {
            for type in item.keys.sorted(by: { order(of: $0) < order(of: $1) }) where !seen.contains(type) {
                seen.append(type)
            }
        }
        return seen
    }

    /// Known text types first, so a string's own type leads.
    static func order(of type: String) -> (Int, String) {
        (PasteboardTypes.strings.firstIndex(of: type) ?? PasteboardTypes.strings.count, type)
    }

    /// The types of the items at some indexes, or of every item. Indexes
    /// past the last item are skipped.
    public func types(at indexes: [Int]?) -> [[String]] {
        let all = items
        let chosen = (indexes ?? Array(all.indices)).filter(all.indices.contains)
        return chosen.map { Self.types(of: [all[$0]]) }
    }

    /// The indexes of the items that have any of the types.
    public func indexes(withAnyOf types: [String]) -> [Int] {
        items.indices.filter { index in types.contains { items[index][$0] != nil } }
    }

    /// The values of a type in the items at some indexes, or in every item
    /// that has it.
    public func values(for type: String, at indexes: [Int]?) -> [Any] {
        let all = items
        let chosen = indexes ?? Array(all.indices)
        return chosen.filter(all.indices.contains).compactMap { Self.value(in: all[$0], for: type) }
    }

    /// The first value of a type on the board.
    public func firstValue(for type: String) -> Any? {
        items.lazy.compactMap { Self.value(in: $0, for: type) }.first
    }

    /// A value of a type in one item. Plain text answers for `public.text`,
    /// the type it conforms to.
    static func value(in item: [String: Any], for type: String) -> Any? {
        if let value = item[type] { return value }
        if type == "public.text" { return item["public.utf8-plain-text"] }
        return nil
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
