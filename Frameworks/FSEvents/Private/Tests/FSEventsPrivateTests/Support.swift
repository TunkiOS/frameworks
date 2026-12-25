import FSEventsPrivate
import Synchronization

/// A file system in memory: directories and files by path, changed by the tests.
final class FakeFiles: FileSystem {
    private let items = Mutex<[String: Item]>(["/": Item(fileID: 1, kind: .directory)])
    private let nextID = Atomic<UInt64>(2)

    @discardableResult
    func add(_ path: String, _ kind: ItemKind = .file, size: Int64 = 0) -> UInt64 {
        let id = nextID.add(1, ordering: .relaxed).oldValue
        items.withLock { $0[path] = Item(fileID: id, kind: kind, size: size) }
        return id
    }

    func remove(_ path: String) {
        items.withLock { items in
            for key in items.keys where key == path || key.hasPrefix(path + "/") { items[key] = nil }
        }
    }

    func move(_ from: String, to: String) {
        items.withLock { items in
            for key in Array(items.keys) where key == from || key.hasPrefix(from + "/") {
                items[to + key.dropFirst(from.count)] = items.removeValue(forKey: key)
            }
        }
    }

    func change(_ path: String, _ body: (inout Item) -> Void) {
        items.withLock { items in
            guard var item = items[path] else { return }
            body(&item)
            items[path] = item
        }
    }

    func item(at path: String) -> Item? { items.withLock { $0[path] } }

    func names(in directory: String) -> [String] {
        let prefix = directory == "/" ? "/" : directory + "/"
        return items.withLock { items in
            items.keys.filter { $0.hasPrefix(prefix) && $0 != "/" && !$0.dropFirst(prefix.count).contains("/") }
                .map { String($0.dropFirst(prefix.count)) }.sorted()
        }
    }

    /// Paths resolve to themselves without the slashes at their end, when something is there.
    func resolved(_ path: String) -> String? {
        var path = path
        while path.count > 1, path.hasSuffix("/") { path.removeLast() }
        return item(at: path) == nil ? nil : path
    }
}
