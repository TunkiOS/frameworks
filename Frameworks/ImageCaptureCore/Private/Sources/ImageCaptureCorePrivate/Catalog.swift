/// The contents of a camera.
public struct Catalog: Equatable, Sendable {
    public struct Item: Equatable, Sendable {
        public var entry: CameraEntry
        public var type: String
        /// The place in the catalog of the folder it is in, or nil at the top.
        public var parent: Int?
        public var isMedia: Bool { !entry.isFolder && FileTypes.isMedia(type) }
    }

    /// Each after the folder it is in.
    public private(set) var items: [Item] = []

    public init(_ entries: [CameraEntry]) {
        var folders: [String: Int] = [:]
        for entry in entries {
            if entry.isFolder { folders[(entry.folder == "/" ? "" : entry.folder) + "/" + entry.name] = items.count }
            let type = entry.isFolder ? FileTypes.folder : FileTypes.type(name: entry.name, mime: entry.mime)
            items.append(Item(entry: entry, type: type, parent: folders[entry.folder]))
        }
    }
}
