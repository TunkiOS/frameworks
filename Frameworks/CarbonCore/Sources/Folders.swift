// The Folder Manager: the system's folders by their types, in CarbonCorePrivate's table.
import CarbonCorePrivate
import CoreFoundation
import Darwin

enum FolderFinder {

    static let userDomain: Int16 = -32763

    /// A folder type a program added: a name in the folder of another type.
    struct Descriptor {
        var parent: UInt32
        var name: String
    }

    static let added = Locked<[UInt32: Descriptor]>([:])

    /// The home folder of the program's user.
    static let home: String = {
        let record = getpwuid(getuid())
        return getenv("CFFIXED_USER_HOME").map { String(cString: $0) } ?? record.map { String(cString: $0.pointee.pw_dir) } ?? "/"
    }()

    private static let temporary: String = {
        var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN))
        guard confstr(_CS_DARWIN_USER_TEMP_DIR, &buffer, buffer.count) > 0, let real = realpath(buffer, nil) else { return "/private/tmp/" }
        defer { free(real) }
        return String(cString: real) + "/"
    }()

    static func expanded(_ path: String) -> String {
        if path.hasPrefix("~") { return home + path.dropFirst() }
        if path.hasPrefix("%") { return temporary + path.dropFirst() }
        return path
    }

    private static func domain(_ number: Int16) -> FolderDomain? {
        switch number {
        case 0, -32768, -32767: .any
        case -32766: .system
        case -32765: .local
        case -32764: .network
        case -32763: .user
        default: number == Volumes.startup ? .volume : nil
        }
    }

    /// Where the folder of a type is to be, there or not.
    static func place(_ type: UInt32, _ number: Int16) -> String? {
        if let descriptor = added.with({ $0[type] }) { return place(descriptor.parent, number).map { join($0, descriptor.name) } }
        if let domain = domain(number) { return FolderPlaces.path(of: type, in: domain).map(expanded) }
        // Another volume has a trash and a temporary folder for each user, and its own top folder.
        guard let volume = Volumes.volume(number) else { return nil }
        switch type {
        case 0x7472_7368, 0x656D_7074: return join(volume.mountPoint, ".Trashes/\(getuid())")
        case 0x7465_6D70: return join(volume.mountPoint, ".TemporaryItems/folders.\(getuid())/TemporaryItems")
        case 0x726F_6F74, 0x6474_6F70, 0x726F_7466: return volume.mountPoint
        default: return nil
        }
    }

    /// The folder of a type, which is made first if it isn't there and is to be.
    static func path(_ type: UInt32, _ number: Int16, creates: Bool) -> String? {
        guard let path = place(type, number) else { return nil }
        if access(path, F_OK) == 0 { return path }
        guard creates else { return nil }
        return mkpath_np(path, 0o700) == 0 || errno == EEXIST ? path : nil
    }
}

/// The code for the shared desktop, which there isn't.
private let systemDesktop: UInt32 = 0x7364_736B

private func find(_ vRefNum: Int16, _ type: UInt32, _ creates: UInt8, _ body: (String) -> Int16) -> Int16 {
    // QUIRK: the system's desktop gives an error of its own. Observed on macOS 27.0; pinned by TestFolders.
    guard type != systemDesktop else { return -4270 }
    guard let path = FolderFinder.path(type, vRefNum, creates: creates != 0) else { return FileCode.notFound }
    return body(path)
}

/// The FSRef of the folder of a type, in a domain or on a volume.
@_cdecl("FSFindFolder")
public func FSFindFolder(_ vRefNum: Int16, _ folderType: UInt32, _ createFolder: UInt8, _ foundRef: UnsafeMutableRawPointer?) -> Int16 {
    find(vRefNum, folderType, createFolder) { store($0, in: foundRef) }
}

/// The volume and the number of the folder of a type, in a domain or on a volume.
@_cdecl("FindFolder")
public func FindFolder(_ vRefNum: Int16, _ folderType: UInt32, _ createFolder: UInt8, _ foundVRefNum: UnsafeMutablePointer<Int16>?, _ foundDirID: UnsafeMutablePointer<Int32>?) -> Int16 {
    find(vRefNum, folderType, createFolder) { path in
        guard let folder = reference(to: path) else { return FileCode.notFound }
        foundVRefNum?.pointee = folder.volume
        foundDirID?.pointee = Int32(bitPattern: nodeID(folder.node, on: folder.volume))
        return 0
    }
}

/// Would release a folder that a volume or domain was asked for; none is kept.
@_cdecl("ReleaseFolder")
public func ReleaseFolder(_ vRefNum: Int16, _ folderType: UInt32) -> Int16 { 0 }

/// The types of folder there are: how many, and as many of them as there is room for.
@_cdecl("GetFolderTypes")
public func GetFolderTypes(_ requestedTypeCount: UInt32, _ totalTypeCount: UnsafeMutablePointer<UInt32>?, _ theTypes: UnsafeMutablePointer<UInt32>?) -> Int16 {
    let types = FolderPlaces.types
    totalTypeCount?.pointee = UInt32(types.count)
    if let theTypes { for (index, type) in types.prefix(Int(requestedTypeCount)).enumerated() { theTypes[index] = type } }
    return 0
}

/// The type of a folder, by its volume and number.
@_cdecl("IdentifyFolder")
public func IdentifyFolder(_ vRefNum: Int16, _ dirID: Int32, _ foldType: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let path = Volumes.path(ofFile: fileNumber(UInt32(bitPattern: dirID), on: vRefNum), on: vRefNum), let type = FolderPlaces.type(of: path, expanded: FolderFinder.expanded) else { return FileCode.notFound }
    foldType?.pointee = type
    return 0
}

/// Would give the name of the folder of a type.
///
/// QUIRK: it isn't implemented on macOS, and says so. Observed on macOS 27.0; pinned by TestFolders.
@_cdecl("GetFolderNameUnicode")
public func GetFolderNameUnicode(_ vRefNum: Int16, _ foldType: UInt32, _ foundVRefNum: UnsafeMutablePointer<Int16>?, _ name: UnsafeMutableRawPointer?) -> Int32 { -4 }

/// Adds a type of folder: a name in the folder of another type.
@_cdecl("AddFolderDescriptor")
public func AddFolderDescriptor(_ foldType: UInt32, _ flags: UInt32, _ foldClass: UInt32, _ foldLocation: UInt32, _ badgeSignature: UInt32, _ badgeType: UInt32, _ name: UnsafePointer<UInt8>?,
                                _ replaceFlag: UInt8) -> Int16 {
    guard let name else { return FileCode.parameter }
    let bytes = UnsafeBufferPointer(start: name + 1, count: Int(name.pointee))
    guard let text = CFStringCreateWithBytes(nil, bytes.baseAddress, bytes.count, CFStringBuiltInEncodings.macRoman.rawValue, false), let leaf = fileName(text) else { return FileCode.badName }
    return FolderFinder.added.with { added in
        // duplicateFolderDescErr
        guard replaceFlag != 0 || added[foldType] == nil && !FolderPlaces.types.contains(foldType) else { return -4271 }
        added[foldType] = FolderFinder.Descriptor(parent: foldLocation, name: leaf)
        return 0
    }
}

/// Takes away a type of folder that AddFolderDescriptor added.
@_cdecl("RemoveFolderDescriptor")
public func RemoveFolderDescriptor(_ foldType: UInt32) -> Int16 {
    FolderFinder.added.with { $0[foldType] = nil }
    return 0
}

/// Would forget where folders were found; that isn't kept.
@_cdecl("InvalidateFolderDescriptorCache")
public func InvalidateFolderDescriptorCache(_ vRefNum: Int16, _ dirID: Int32) -> Int16 { 0 }

// MARK: - What is in a folder

private func isEnclosed(_ path: String, _ number: Int16, _ type: UInt32) -> Bool? {
    // With no domain, the folder of the type in any of them.
    let domains = number == 0 ? [-32763, -32765, -32766, 0] : [number]
    let folders = domains.compactMap { FolderFinder.path(type, $0, creates: false) }
    return folders.isEmpty ? nil : folders.contains { path.hasPrefix($0 == "/" ? "/" : $0 + "/") }
}

/// Whether a path is somewhere in the folder of a type. The folder itself isn't.
@_cdecl("DetermineIfPathIsEnclosedByFolder")
public func DetermineIfPathIsEnclosedByFolder(_ domainOrVRefNum: Int16, _ folderType: UInt32, _ utf8Path: UnsafePointer<UInt8>?, _ pathIsRealPath: UInt8, _ outResult: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let utf8Path else { return FileCode.parameter }
    outResult?.pointee = 0
    let text = String(cString: utf8Path)
    guard let path = pathIsRealPath != 0 ? text : realPath(text), access(path, F_OK) == 0, let result = isEnclosed(path, domainOrVRefNum, folderType) else { return FileCode.notFound }
    outResult?.pointee = result ? 1 : 0
    return 0
}

/// Whether a file is somewhere in the folder of a type.
@_cdecl("FSDetermineIfRefIsEnclosedByFolder")
public func FSDetermineIfRefIsEnclosedByFolder(_ domainOrVRefNum: Int16, _ folderType: UInt32, _ inRef: UnsafeRawPointer?, _ outResult: UnsafeMutablePointer<UInt8>?) -> Int16 {
    outResult?.pointee = 0
    return withPath(inRef) { path in
        guard let result = isEnclosed(path, domainOrVRefNum, folderType) else { return FileCode.notFound }
        outResult?.pointee = result ? 1 : 0
        return 0
    }
}
