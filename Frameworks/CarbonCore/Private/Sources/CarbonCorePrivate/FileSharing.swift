// Who may do what with an item, and the names of users and groups, in the
// File Manager's blocks for shared folders.
import Foundation
#if canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif
import GraphiteCore
import GraphiteFiles

extension FileBlockCalls {

    /// The rights in the order of a block, the lowest byte first, each with the place of its bits in a mode.
    private static let ownerPlace: (byte: UInt32, mode: UInt16) = (0, 6), groupPlace: (byte: UInt32, mode: UInt16) = (8, 3), everyonePlace: (byte: UInt32, mode: UInt16) = (16, 0)

    /// Looking for items, seeing files and making changes, from the bits of a mode for running, reading and writing.
    private static func rights(_ mode: UInt16) -> UInt32 { UInt32(mode & 1) | UInt32(mode >> 2 & 1) << 1 | UInt32(mode >> 1 & 1) << 2 }
    private static func mode(_ rights: UInt32) -> UInt16 { UInt16(rights & 1) | UInt16(rights >> 1 & 1) << 2 | UInt16(rights >> 2 & 1) << 1 }

    private static let places = [ownerPlace, groupPlace, everyonePlace]

    /// An item's owner, group and rights, those of this user in the highest byte.
    public func access(_ block: FileBlock) -> Int16 {
        item(block) { path, info in
            let manager = FileManager.default
            var rights = Self.places.reduce(0 as UInt32) { $0 | Self.rights(info.mode >> $1.mode) << $1.byte }
            if manager.isExecutableFile(atPath: path) { rights |= 0x0100_0000 }
            if manager.isReadableFile(atPath: path) { rights |= 0x0200_0000 }
            if manager.isWritableFile(atPath: path) { rights |= 0x0400_0000 }
            if info.ownerID == getuid() { rights |= 0x8000_0000 }
            block[AccessField.owner] = info.ownerID
            block[AccessField.group] = info.groupID
            block[AccessField.rights] = rights
            return 0
        }
    }

    /// Sets an item's rights, and its owner and group where they are others. This user's own rights follow from them and can't be set.
    public func setAccess(_ block: FileBlock) -> Int16 {
        let rights = block[AccessField.rights]
        guard rights & 0x8700_0000 == 0 else { return -50 }
        return item(block) { path, info in
            let mode = Self.places.reduce(0 as UInt16) { $0 | Self.mode(rights >> $1.byte) << $1.mode }
            var attributes: [FileAttributeKey: Any] = [.posixPermissions: NSNumber(value: info.mode & 0o7000 | mode)]
            if block[AccessField.owner] != info.ownerID { attributes[.ownerAccountID] = NSNumber(value: block[AccessField.owner]) }
            if block[AccessField.group] != info.groupID { attributes[.groupOwnerAccountID] = NSNumber(value: block[AccessField.group]) }
            // afpAccessDenied
            do { try FileManager.default.setAttributes(attributes, ofItemAtPath: path) } catch { return -5000 }
            return 0
        }
    }

    /// The name of the user (1) or the group (2) with a number.
    public func accountName(_ block: FileBlock) -> Int16 {
        let id = block[AccountField.id], name: String?
        switch block[AccountField.kind] {
        case 1: name = getpwuid(id).flatMap { $0.pointee.pw_name }.map { String(cString: $0) }
        case 2: name = getgrgid(id).flatMap { $0.pointee.gr_name }.map { String(cString: $0) }
        default: return -50
        }
        // afpItemNotFound
        guard let name else { return -5012 }
        block.store(PascalString(name) ?? PascalString(), atMost: 31, at: AccountField.name)
        return 0
    }

    /// The number of the user (3) or the group (4) with a name; 0 for no name.
    public func accountNumber(_ block: FileBlock) -> Int16 {
        let kind = block[AccountField.kind], name = block.string(AccountField.name).string
        guard kind == 3 || kind == 4 else { return -50 }
        guard !name.isEmpty else {
            block[AccountField.id] = 0
            return 0
        }
        guard let id = kind == 3 ? getpwnam(name)?.pointee.pw_uid : getgrnam(name)?.pointee.gr_gid else { return -5012 }
        block[AccountField.id] = id
        return 0
    }
}
