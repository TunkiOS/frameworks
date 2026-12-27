// The Desktop Manager: the volume's database of the applications that open
// the files of a creator, of icons, and of comments. It lasts as long as the
// program.
import GraphiteCore
import GraphiteFiles
import Synchronization

public final class DesktopDatabase: Sendable {

    public static let shared = DesktopDatabase(ClassicFiles.shared)

    /// afpItemNotFound: the database has no such application, icon or comment.
    private static let notFound: Int16 = -5012
    /// rfNumErr: no database's number.
    private static let badReference: Int16 = -51
    /// The number of the volume's database.
    private static let reference: Int16 = 1
    private static let commentLimit = 200

    private struct Application {
        var creator: UInt32, folder: Int32
        var name: PascalString
        /// When its file was made.
        var created: UInt32

        func isSame(as other: Application) -> Bool { creator == other.creator && folder == other.folder && name.isEqualIgnoringCase(other.name) }
    }

    private struct Icon {
        var creator: UInt32, type: UInt32, kind: UInt8
        var bytes: [UInt8]

        func isSame(as other: Icon) -> Bool { creator == other.creator && type == other.type && kind == other.kind }
    }

    private struct State {
        var exists = false, isOpen = false
        var applications: [Application] = []
        var icons: [Icon] = []
        /// By the number of the item, which stays when it is renamed.
        var comments: [UInt32: [UInt8]] = [:]
    }

    private let classic: ClassicFiles
    private let state = Mutex(State())

    init(_ classic: ClassicFiles) { self.classic = classic }

    /// Does something with the database that a block has the number of.
    private func with(_ block: FileBlock, _ body: (inout State) -> Int16) -> Int16 {
        state.withLock { state in state.isOpen && block[.reference] == Self.reference ? body(&state) : Self.badReference }
    }

    // MARK: The database

    /// Opens the volume's database, and makes it first if there is none.
    ///
    /// QUIRK: for a volume that isn't there the number in the block stays, where the reference has 0. Observed on Mac OS 9.2.2, recorded in Graphite's
    /// ReferenceTests/Retro68/DesktopManager; pinned by DesktopDatabaseTests.
    public func open(_ block: FileBlock) -> Int16 {
        guard classic.isVolume(block[.volume], or: block[.volume] == 0 ? block.string(.name) : PascalString()) else { return -35 }
        block[.reference] = Self.reference
        state.withLock {
            $0.exists = true
            $0.isOpen = true
        }
        return 0
    }

    /// The same, and answers in the lowest bit whether there was one.
    public func openTelling(_ block: FileBlock) -> Int16 {
        let existed = state.withLock { $0.exists }, result = open(block)
        if result == 0 { block[DesktopField.information] = existed ? 1 : 0 }
        return result
    }

    public func close(_ block: FileBlock) -> Int16 {
        with(block) { state in
            state.isOpen = false
            return 0
        }
    }

    /// Empties the database.
    public func reset(_ block: FileBlock) -> Int16 {
        with(block) { state in
            state = State(exists: true, isOpen: true)
            return 0
        }
    }

    /// Removes the volume's database, which can't be open then.
    public func remove(_ block: FileBlock) -> Int16 {
        guard classic.isVolume(block[.volume], or: PascalString()) else { return -35 }
        return state.withLock { state in
            guard !state.isOpen else { return -47 }
            state = State()
            return 0
        }
    }

    /// There is no file to write it to.
    public func flush(_ block: FileBlock) -> Int16 { with(block) { _ in 0 } }

    /// Where the database is and how large: no files, and the size of what is in it.
    public func information(_ block: FileBlock) -> Int16 {
        with(block) { state in
            let size = Int32(clamping: state.icons.reduce(0) { $0 + $1.bytes.count } + state.comments.values.reduce(0) { $0 + $1.count })
            block[.volume] = classic.files.volume.reference
            block[DesktopField.index] = 0
            block[.folder] = Int32(bitPattern: DirectoryID.root.rawValue)
            block[DesktopField.size] = size
            block[DesktopField.physicalSize] = size
            return 0
        }
    }

    // MARK: Applications

    private func application(_ block: FileBlock) -> Application {
        var application = Application(creator: block[DesktopField.creator], folder: block[.folder], name: block.string(.name), created: 0)
        _ = classic.named(volume: 0, folder: application.folder, name: application.name) { spec in
            if let found = try? classic.information(spec) { application.created = found.info.created.classicSeconds }
            return 0
        }
        return application
    }

    public func addApplication(_ block: FileBlock) -> Int16 {
        let new = application(block)
        return with(block) { state in
            state.applications.removeAll { $0.isSame(as: new) }
            state.applications.append(new)
            return 0
        }
    }

    public func removeApplication(_ block: FileBlock) -> Int16 {
        let old = application(block)
        return with(block) { state in
            let count = state.applications.count
            state.applications.removeAll { $0.isSame(as: old) }
            return state.applications.count < count ? 0 : Self.notFound
        }
    }

    /// The application of a creator with a place from 1, or for 0 the one that was made last.
    public func findApplication(_ block: FileBlock) -> Int16 {
        with(block) { state in
            let index = Int(block[DesktopField.index]), all = state.applications.filter { $0.creator == block[DesktopField.creator] }
            guard index > 0 ? index <= all.count : !all.isEmpty else { return Self.notFound }
            let found = index > 0 ? all[index - 1] : all.max { $0.created < $1.created }!
            block.store(found.name, atMost: FileNames.specLength)
            block[DesktopField.information] = found.created
            block[DesktopField.application] = found.folder
            return 0
        }
    }

    // MARK: Icons

    private func bytes(_ block: FileBlock, atMost limit: Int = .max) -> [UInt8] {
        guard let buffer = block.pointer(.buffer) else { return [] }
        return Array(UnsafeRawBufferPointer(start: buffer, count: min(max(0, Int(block[.requestCount])), limit)))
    }

    /// Answers as many bytes as the program has room for, and how many there are.
    private func answer(_ bytes: [UInt8], _ block: FileBlock) {
        block[.actualCount] = Int32(clamping: bytes.count)
        guard let buffer = block.pointer(.buffer) else { return }
        for (index, byte) in bytes.prefix(max(0, Int(block[.requestCount]))).enumerated() { buffer.storeBytes(of: byte, toByteOffset: index, as: UInt8.self) }
    }

    public func addIcon(_ block: FileBlock) -> Int16 {
        let new = Icon(creator: block[DesktopField.creator], type: block[DesktopField.type], kind: block[DesktopField.iconKind], bytes: bytes(block))
        return with(block) { state in
            if let index = state.icons.firstIndex(where: { $0.isSame(as: new) }) { state.icons[index] = new } else { state.icons.append(new) }
            return 0
        }
    }

    public func icon(_ block: FileBlock) -> Int16 {
        with(block) { state in
            let wanted = Icon(creator: block[DesktopField.creator], type: block[DesktopField.type], kind: block[DesktopField.iconKind], bytes: [])
            guard let found = state.icons.first(where: { $0.isSame(as: wanted) }) else {
                block[.actualCount] = 0
                return Self.notFound
            }
            answer(found.bytes, block)
            return 0
        }
    }

    /// The type, kind and size of the icon of a creator with a place from 1.
    public func iconInformation(_ block: FileBlock) -> Int16 {
        with(block) { state in
            let index = Int(block[DesktopField.index]), all = state.icons.filter { $0.creator == block[DesktopField.creator] }
            guard index > 0, index <= all.count else { return Self.notFound }
            block[DesktopField.type] = all[index - 1].type
            block[DesktopField.iconKind] = all[index - 1].kind
            block[.actualCount] = Int32(clamping: all[index - 1].bytes.count)
            return 0
        }
    }

    // MARK: Comments

    /// Does something with the number of the item that a block names in the database's volume.
    private func commented(_ block: FileBlock, _ body: (inout State, UInt32) -> Int16) -> Int16 {
        var node: UInt32?
        _ = classic.named(volume: 0, folder: block[.folder], name: block.string(.name)) { spec in
            node = (try? classic.information(spec))?.info.nodeID
            return 0
        }
        return with(block) { state in node.map { body(&state, $0) } ?? Self.notFound }
    }

    public func setComment(_ block: FileBlock) -> Int16 {
        let comment = bytes(block, atMost: Self.commentLimit)
        return commented(block) { state, node in
            state.comments[node] = comment
            return 0
        }
    }

    public func comment(_ block: FileBlock) -> Int16 {
        block[.actualCount] = 0
        return commented(block) { state, node in
            guard let comment = state.comments[node] else { return Self.notFound }
            answer(Array(comment.prefix(max(0, Int(block[.requestCount])))), block)
            return 0
        }
    }

    public func removeComment(_ block: FileBlock) -> Int16 {
        commented(block) { state, node in state.comments.removeValue(forKey: node) == nil ? Self.notFound : 0 }
    }
}
