// The Folder Manager off Apple platforms: the folders that programs ask for
// by a type, those that a program adds, and which folder a file's type is
// kept in instead of another.
import Foundation
import GraphiteCore
import GraphiteFiles
import Synchronization

extension MacError {
    static var badFolderDescriptor: MacError { MacError(-4270) }
    static var duplicateFolderDescriptor: MacError { MacError(-4271) }
    static var duplicateRouting: MacError { MacError(-4274) }
    static var routingNotFound: MacError { MacError(-4275) }
    public static var badRoutingSize: MacError { MacError(-4276) }
}

/// What the Folder Manager knows of a type of folder.
public struct FolderDescriptor: Hashable, Sendable {

    /// The bytes of a FolderDesc.
    public static let recordSize = 96
    /// 'relf', a folder in the one of another type.
    static let relative: UInt32 = 0x7265_6C66
    /// 'rrel', one in the user's folder of another type.
    static let redirected: UInt32 = 0x7272_656C
    /// 'spcf', one of the places that have no other.
    static let special: UInt32 = 0x7370_6366
    /// kFolderNeverMatchedInIdentifyFolder.
    static let neverIdentified: UInt32 = 0x100

    public var flags: UInt32
    public var kind: UInt32
    /// The type of the folder it is in, or a special place.
    public var location: UInt32
    public var badge: (signature: UInt32, type: UInt32) { (badgeSignature, badgeType) }
    var badgeSignature, badgeType: UInt32
    public var name: PascalString

    public init(flags: UInt32 = 0, kind: UInt32, location: UInt32, badge: (signature: UInt32, type: UInt32) = (0, 0), name: PascalString) {
        self.flags = flags
        self.kind = kind
        self.location = location
        (badgeSignature, badgeType) = badge
        self.name = name
    }

    /// The FolderDesc of a type in the 32-bit layout, in the machine's order.
    public func record(of type: UInt32) -> [UInt8] {
        let name = self.name.bytes.prefix(FileNames.specLength)
        var bytes: [UInt8] = []
        for value in [UInt32(Self.recordSize), type, flags, kind, location, badgeSignature, badgeType, 0] { withUnsafeBytes(of: value) { bytes += Array($0) } }
        bytes += [UInt8(name.count)] + name
        return bytes + [UInt8](repeating: 0, count: Self.recordSize - bytes.count)
    }
}

/// Files of a type that are kept in one folder instead of another.
public struct FolderRouting: Hashable, Sendable {
    public var fileType, from, to, flags: UInt32

    /// The bytes of a FolderRouting in the 32-bit layout.
    public static let recordSize = 20

    public init(fileType: UInt32, from: UInt32, to: UInt32, flags: UInt32) {
        self.fileType = fileType
        self.from = from
        self.to = to
        self.flags = flags
    }

    public var record: [UInt8] {
        var bytes: [UInt8] = []
        for value in [UInt32(Self.recordSize), fileType, from, to, flags] { withUnsafeBytes(of: value) { bytes += Array($0) } }
        return bytes
    }
}

public final class FolderManager: Sendable {

    /// The program's, in the same file system as its FSSpecs.
    public static let shared = FolderManager(files: ClassicFiles.shared.files)

    public let files: FileSystem

    /// A function told of what happens to folders, and what it is told with.
    public struct Listener: Hashable, Sendable {
        public var function, data: UInt
        public init(function: UInt, data: UInt) {
            self.function = function
            self.data = data
        }
    }

    private struct State {
        var added: [UInt32: FolderDescriptor] = [:]
        /// The added types, in the order they were.
        var order: [UInt32] = []
        var removed: Set<UInt32> = []
        var routings: [FolderRouting] = []
        var listeners: [Listener] = []
    }

    private let state = Mutex(State())

    public init(files: FileSystem) { self.files = files }

    // MARK: Places

    private func domain(_ number: Int16) throws(MacError) -> FolderDomain {
        switch number {
        // No number, kOnSystemDisk, kOnAppropriateDisk and the volume.
        case 0, -32768, -32767, files.volume.reference: return .any
        case -32766: return .system
        case -32765: return .local
        case -32764: return .network
        case -32763: return .user
        default: throw .noSuchVolume
        }
    }

    private static let library: UInt32 = 0x646C_6962, currentUser: UInt32 = 0x6375_7372, temporary: UInt32 = 0x7465_6D70
    /// 'root', 'dtop' and 'rotf', a volume's top folder.
    private static let top: Set<UInt32> = [0x726F_6F74, 0x6474_6F70, 0x726F_7466]
    /// 'blsf', the system's folder.
    private static let blessed: UInt32 = 0x626C_7366

    private func known(_ type: UInt32) -> String? { files.folderLocations.path(FourCharCode(type)) }

    /// A place of the table in this file system: what is in the user's
    /// library is where the user's library is here.
    private func expanded(_ path: String) -> String? {
        func inside(_ folder: UInt32, _ rest: Substring) -> String? {
            let rest = rest.drop { $0 == "/" }
            return known(folder).map { rest.isEmpty ? $0 : ReferencedFiles.join($0, String(rest)) }
        }
        if path == "~/Library" || path.hasPrefix("~/Library/") { return inside(Self.library, path.dropFirst("~/Library".count)) }
        if path.hasPrefix("~") { return inside(Self.currentUser, path.dropFirst()) }
        if path.hasPrefix("%") { return inside(Self.temporary, path.dropFirst()) }
        return path
    }

    /// Where the folder of a type is to be, whether or not it is there.
    ///
    /// With no domain, it is the user's where the user has one, since a
    /// program can't write in the system's.
    public func place(of type: UInt32, in number: Int16) throws(MacError) -> String { try place(of: type, in: number, depth: 0) }

    private func place(of type: UInt32, in number: Int16, depth: Int) throws(MacError) -> String {
        let domain = try domain(number)
        let (descriptor, isRemoved) = state.withLock { ($0.added[type], $0.removed.contains(type)) }
        if let descriptor {
            // Folders can be said to be in each other.
            guard depth < 32 else { throw .badFolderDescriptor }
            return ReferencedFiles.join(try parent(descriptor, in: number, depth: depth), FileNames.posix(descriptor.name.description))
        }
        guard !isRemoved else { throw .fileNotFound }
        let found: String?
        switch domain {
        case .any where Self.top.contains(type): found = "/"
        case .any, .user:
            let places = [FolderPlaces.path(of: type, in: .user), domain == .user ? nil : FolderPlaces.path(of: type, in: .any)]
            found = known(type) ?? places.compactMap { $0 }.first.flatMap(expanded)
        default: found = FolderPlaces.path(of: type, in: domain).flatMap(expanded)
        }
        guard let found else { throw .fileNotFound }
        return found
    }

    private func parent(_ descriptor: FolderDescriptor, in number: Int16, depth: Int) throws(MacError) -> String {
        switch descriptor.kind {
        case FolderDescriptor.relative: return try place(of: descriptor.location, in: number, depth: depth + 1)
        case FolderDescriptor.redirected: return try place(of: descriptor.location, in: -32763, depth: depth + 1)
        case FolderDescriptor.special where Self.top.contains(descriptor.location): return "/"
        case FolderDescriptor.special where descriptor.location == Self.blessed: return "/System"
        default: throw .badFolderDescriptor
        }
    }

    private func isFolder(_ path: String) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
    }

    /// The folder of a type, made first where it isn't there and is to be.
    public func folder(_ type: UInt32, in number: Int16, creating: Bool = false) throws(MacError) -> String {
        let path = try place(of: type, in: number)
        if isFolder(path) { return path }
        guard creating else { throw .fileNotFound }
        do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw .directoryNotFound }
        return path
    }

    /// The folder's number, which a program uses in an FSSpec.
    public func folderID(_ type: UInt32, in number: Int16, creating: Bool) throws(MacError) -> (volume: Int16, folder: Int32) {
        guard let id = files.directoryID(ofFolder: try folder(type, in: number, creating: creating)) else { throw .directoryNotFound }
        return (files.volume.reference, Int32(bitPattern: id.rawValue))
    }

    /// The name of the folder of a type, whether or not it is there.
    public func name(of type: UInt32, in number: Int16) throws(MacError) -> String {
        let path = try place(of: type, in: number)
        return path == "/" ? files.volume.name : FileNames.hfs(ReferencedFiles.name(of: path))
    }

    /// The first type whose folder has a number.
    public func type(ofFolder folder: Int32, in number: Int16) throws(MacError) -> UInt32 {
        _ = try domain(number)
        guard let path = files.folder(volume: files.volume.reference, directory: folder), let wanted = files.directoryID(ofFolder: path) else { throw .directoryNotFound }
        let hidden = state.withLock { $0.added.filter { $0.value.flags & FolderDescriptor.neverIdentified != 0 } }
        for type in types where hidden[type] == nil {
            guard let place = try? place(of: type, in: number), isFolder(place), files.directoryID(ofFolder: place) == wanted else { continue }
            return type
        }
        throw .fileNotFound
    }

    /// Whether an item is somewhere in the folder of a type. The folder
    /// itself isn't. With no domain, any of them will do.
    public func isEnclosed(_ path: String, in type: UInt32, _ number: Int16) throws(MacError) -> Bool {
        func real(_ path: String) -> String { URL(fileURLWithPath: path).resolvingSymlinksInPath().path }
        let domains: [Int16] = number == 0 ? [-32763, -32765, -32766, 0] : [number]
        let folders = domains.compactMap { try? folder(type, in: $0) }.map(real)
        guard !folders.isEmpty, FileManager.default.fileExists(atPath: path) else { throw .fileNotFound }
        let path = real(path)
        return folders.contains { path != $0 && path.hasPrefix($0 == "/" ? "/" : $0 + "/") }
    }

    // MARK: Descriptors

    /// The types there are: the program's own first.
    public var types: [UInt32] {
        let (order, removed) = state.withLock { ($0.order, $0.removed) }
        let own = Set(order)
        return order + FolderPlaces.types.filter { !removed.contains($0) && !own.contains($0) }
    }

    /// Adds a type of folder, or changes one where that is meant.
    public func add(_ type: UInt32, _ descriptor: FolderDescriptor, replacing: Bool) throws(MacError) {
        guard [FolderDescriptor.relative, FolderDescriptor.redirected, FolderDescriptor.special].contains(descriptor.kind), !descriptor.name.isEmpty else { throw .badFolderDescriptor }
        guard replacing || !types.contains(type) else { throw .duplicateFolderDescriptor }
        state.withLock { state in
            if state.added.updateValue(descriptor, forKey: type) == nil { state.order.append(type) }
            state.removed.remove(type)
        }
    }

    /// Takes a type away. One there isn't is no error.
    public func remove(_ type: UInt32) {
        state.withLock { state in
            state.added[type] = nil
            state.order.removeAll { $0 == type }
            state.removed.insert(type)
        }
    }

    /// A type's descriptor. That of a folder that was always there is made
    /// from where it is: its name, and the type of the folder it is in.
    public func descriptor(of type: UInt32) throws(MacError) -> FolderDescriptor {
        if let own = state.withLock({ $0.added[type] }) { return own }
        guard types.contains(type), let path = try? place(of: type, in: 0) else { throw .badFolderDescriptor }
        let parent = ReferencedFiles.parent(of: path), root: UInt32 = 0x726F_6F74
        let location = parent == "/" ? root : FolderPlaces.types.first { $0 != type && (try? place(of: $0, in: 0)) == parent }
        guard let location, let name = PascalString(try name(of: type, in: 0)) else { throw .badFolderDescriptor }
        return FolderDescriptor(kind: FolderDescriptor.relative, location: location, name: name)
    }

    // MARK: Routings

    public var routings: [FolderRouting] { state.withLock { $0.routings } }

    public func add(_ routing: FolderRouting, replacing: Bool) throws(MacError) {
        let isDuplicate = state.withLock { state in
            guard let index = state.routings.firstIndex(where: { $0.fileType == routing.fileType && $0.from == routing.from }) else {
                state.routings.append(routing)
                return false
            }
            if replacing { state.routings[index] = routing }
            return !replacing
        }
        if isDuplicate { throw .duplicateRouting }
    }

    public func routing(of fileType: UInt32, from folder: UInt32) throws(MacError) -> FolderRouting {
        guard let found = routings.first(where: { $0.fileType == fileType && $0.from == folder }) else { throw .routingNotFound }
        return found
    }

    public func removeRouting(of fileType: UInt32, from folder: UInt32) throws(MacError) {
        let found = try routing(of: fileType, from: folder)
        state.withLock { $0.routings.removeAll { $0 == found } }
    }

    // MARK: Listeners

    public var listeners: [Listener] { state.withLock { $0.listeners } }

    public func add(_ listener: Listener) { state.withLock { $0.listeners.append(listener) } }

    public func remove(_ listener: Listener) throws(MacError) {
        let isThere = state.withLock { state in
            guard let index = state.listeners.firstIndex(of: listener) else { return false }
            state.listeners.remove(at: index)
            return true
        }
        if !isThere { throw .parameter }
    }
}
