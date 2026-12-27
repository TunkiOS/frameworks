// The File Manager's operations on whole items, files and folders with all in
// them: copies, moves, the trash, and putting one item in another's place.
import Foundation
import GraphiteCore
import GraphiteFiles

public enum ItemAction: Sendable { case copy, move, trash }

/// What putting an item in another's place may leave alone or keep.
public struct ReplacementOptions: OptionSet, Sendable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    /// The new item keeps its own Finder information.
    public static let keepsNewInformation = ReplacementOptions(rawValue: 1)
    /// The old item stays, under another name.
    public static let keepsBackup = ReplacementOptions(rawValue: 2)
    /// The new item keeps its own permissions.
    public static let keepsNewPermissions = ReplacementOptions(rawValue: 4)
}

public final class ItemOperations: Sendable {

    public static let shared = ItemOperations(files: .shared, folders: .shared)

    public let files: ReferencedFiles
    private let folders: FolderManager

    private static let trash: UInt32 = 0x7472_7368, temporary: UInt32 = 0x7465_6D70
    private static let userDomain: Int16 = -32763

    public init(files: ReferencedFiles, folders: FolderManager) {
        self.files = files
        self.folders = folders
    }

    /// The whole path of a path that a program gives.
    public func path(_ path: String) throws(MacError) -> String {
        guard !path.isEmpty, let real = ReferencedFiles.realPath(path) else { throw .fileNotFound }
        return real
    }

    /// The name on disk for the characters a program gives; nothing for none.
    private func name(_ units: [UInt16]?) throws(MacError) -> String? {
        guard let units else { return nil }
        return try files.diskName(units)
    }

    /// Copies or moves an item to a folder, or moves it to the trash, and
    /// tells where it is then. The item's FSRefs follow a move.
    public func perform(
        _ action: ItemAction, _ path: String, into folder: String? = nil, named units: [UInt16]? = nil, options: TransferOptions = [],
        progress: FileSystem.TransferProgress = { _ in true }
    ) throws(MacError) -> String {
        let name = try name(units), system = files.files, target: String
        if action == .trash {
            let trash = try folders.folder(Self.trash, in: Self.userDomain, creating: true)
            target = try system.trashItem(at: path, folder: trash, options: options)
        } else {
            guard let folder else { throw .parameter }
            if action == .copy { return try system.copyItem(at: path, into: folder, named: name, options: options, progress: progress) }
            target = try system.moveItem(at: path, into: folder, named: name, options: options, progress: progress)
        }
        if target != path { files.moved(path, to: target) }
        return target
    }

    /// The folder to make what is to replace an item in.
    public func temporaryFolder() throws(MacError) -> String {
        try folders.folder(Self.temporary, in: Self.userDomain, creating: true)
    }

    /// Puts an item where another is, with a new name if there is one, and
    /// tells its path.
    ///
    /// QUIRK: the new item gets the old one's Finder information, where it has none, and permissions, unless the options
    /// say that its own are to stay. Observed on macOS 27.0; pinned by replacing in ItemOperationsTests.
    public func replace(
        _ original: String, with replacement: String, named units: [UInt16]? = nil, backup backupUnits: [UInt16]? = nil, options: ReplacementOptions = []
    ) throws(MacError) -> String {
        let system = files.files, old = try Alias(target: original), new = try Alias(target: replacement)
        // errFSNotAFile, as macOS answers for a folder that a file is to replace.
        guard !old.isDirectory || new.isDirectory else { throw .forkNotFound }
        guard old.device == new.device else { throw .differentVolume }
        let folder = ReferencedFiles.parent(of: original), oldName = ReferencedFiles.name(of: original)
        let name = try name(units) ?? oldName, backup = try self.name(backupUnits), target = ReferencedFiles.join(folder, name)
        if target != original, (try? Alias(target: target)) != nil { throw .duplicateFileName }
        let isKept = options.contains(.keepsBackup)
        // Two items can't have one name.
        guard !isKept || backup != nil || name != oldName, !isKept || backup != name else { throw .parameter }
        if !options.contains(.keepsNewInformation) {
            let info = try system.catalogInfo(at: original).finderInfo
            if !info.isEmpty, try system.catalogInfo(at: replacement).finderInfo.isEmpty { try system.setFinderInfo(info, at: replacement) }
        }
        if !options.contains(.keepsNewPermissions) {
            do {
                let mode = try FileManager.default.attributesOfItem(atPath: original)[.posixPermissions]
                if let mode { try FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: replacement) }
            } catch {
                throw .permission
            }
        }
        if isKept, let backup, backup != oldName {
            files.moved(original, to: try system.moveItem(at: original, into: folder, named: backup, options: .overwrite))
        }
        // An old item that is to go goes only when the new one is there.
        _ = try system.moveItem(at: replacement, into: folder, named: name, options: .overwrite)
        files.moved(replacement, to: target)
        if !isKept, target != original { try system.deleteItem(at: original) }
        return target
    }
}
