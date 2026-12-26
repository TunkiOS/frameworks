// File security objects: an owner, a group, permissions and an access control list, each there or not.
import CoreFoundation
import Darwin
import Foundation

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name, for objects that are Objective-C objects.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and functions,
/// none of which is called for an Objective-C object. The runtime keeps it for good.
func makeCoreFoundationType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

/// What an FSFileSecurityRef points to.
final class FileSecurity: NSObject {

    static let type = makeCoreFoundationType("FSFileSecurity")

    var owner: UInt32?, group: UInt32?, mode: UInt16?
    var ownerID: CFUUIDBytes?, groupID: CFUUIDBytes?
    var list: AccessList?

    enum AccessList {
        /// The list in the form that can be stored.
        case entries([UInt8])
        case removed
    }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { Self.type }

    override init() { super.init() }

    /// What a file has.
    init(_ path: String, _ status: stat) {
        super.init()
        owner = status.st_uid
        group = status.st_gid
        mode = status.st_mode
        if let list = acl_get_link_np(path, ACL_TYPE_EXTENDED) {
            self.list = Self.stored(list)
            acl_free(UnsafeMutableRawPointer(list))
        }
    }

    init(copying other: FileSecurity) {
        super.init()
        (owner, group, mode) = (other.owner, other.group, other.mode)
        (ownerID, groupID, list) = (other.ownerID, other.groupID, other.list)
    }

    static func at(_ pointer: UnsafeRawPointer?) -> FileSecurity? {
        pointer.flatMap { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() as? FileSecurity }
    }

    /// The number that stands for a list to remove.
    static let removal = OpaquePointer(bitPattern: 1)

    static func stored(_ list: acl_t) -> AccessList? {
        let size = acl_size(list)
        guard size >= 0 else { return nil }
        var bytes = [UInt8](repeating: 0, count: size)
        return acl_copy_ext_native(&bytes, list, size) >= 0 ? .entries(bytes) : nil
    }

    /// Gives a file what is there.
    func apply(to path: String) -> Int16 {
        if owner != nil || group != nil, lchown(path, owner ?? .max, group ?? .max) != 0 { return FileCode.current }
        if let mode, lchmod(path, mode & 0o7777) != 0 { return FileCode.current }
        switch list {
        case nil: return 0
        case .entries(let bytes):
            guard let list = bytes.withUnsafeBytes({ acl_copy_int_native($0.baseAddress!) }) else { return FileCode.parameter }
            defer { acl_free(UnsafeMutableRawPointer(list)) }
            return acl_set_link_np(path, ACL_TYPE_EXTENDED, list) == 0 ? 0 : FileCode.current
        case .removed:
            guard let empty = acl_init(1) else { return FileCode.io }
            defer { acl_free(UnsafeMutableRawPointer(empty)) }
            return acl_set_link_np(path, ACL_TYPE_EXTENDED, empty) == 0 ? 0 : FileCode.current
        }
    }
}

private func get<Value>(_ fileSec: UnsafeRawPointer?, _ property: KeyPath<FileSecurity, Value?>, _ result: UnsafeMutablePointer<Value>?) -> Int32 {
    guard let security = FileSecurity.at(fileSec) else { return Int32(FileCode.parameter) }
    guard let value = security[keyPath: property] else { return Int32(FileCode.noProperty) }
    result?.pointee = value
    return 0
}

private func set<Value>(_ fileSec: UnsafeRawPointer?, _ property: ReferenceWritableKeyPath<FileSecurity, Value?>, _ value: Value?) -> Int32 {
    guard let security = FileSecurity.at(fileSec) else { return Int32(FileCode.parameter) }
    security[keyPath: property] = value
    return 0
}

/// The type of file security objects.
@_cdecl("FSFileSecurityGetTypeID")
public func FSFileSecurityGetTypeID() -> CFTypeID { FileSecurity.type }

/// A file security object with nothing in it.
@_cdecl("FSFileSecurityCreate")
public func FSFileSecurityCreate(_ alloc: CFAllocator?) -> UnsafeMutableRawPointer? { Unmanaged.passRetained(FileSecurity()).toOpaque() }

/// A file security object with the owner, the group and the mode of an FSPermissionInfo, and what its own security object has.
@_cdecl("FSFileSecurityCreateWithFSPermissionInfo")
public func FSFileSecurityCreateWithFSPermissionInfo(_ alloc: CFAllocator?, _ permissions: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard let permissions else { return nil }
    let result = FileSecurity.at(permissions.loadUnaligned(fromByteOffset: 12, as: UnsafeRawPointer?.self)).map(FileSecurity.init(copying:)) ?? FileSecurity()
    result.owner = permissions.loadUnaligned(as: UInt32.self)
    result.group = permissions.loadUnaligned(fromByteOffset: 4, as: UInt32.self)
    result.mode = permissions.loadUnaligned(fromByteOffset: 10, as: UInt16.self)
    return Unmanaged.passRetained(result).toOpaque()
}

/// A copy of a file security object.
@_cdecl("FSFileSecurityRefCreateCopy")
public func FSFileSecurityRefCreateCopy(_ alloc: CFAllocator?, _ fileSec: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    FileSecurity.at(fileSec).map { Unmanaged.passRetained(FileSecurity(copying: $0)).toOpaque() }
}

/// The owner's user ID, if there is one.
@_cdecl("FSFileSecurityGetOwner")
public func FSFileSecurityGetOwner(_ fileSec: UnsafeRawPointer?, _ owner: UnsafeMutablePointer<UInt32>?) -> Int32 { get(fileSec, \.owner, owner) }

/// Sets the owner's user ID.
@_cdecl("FSFileSecuritySetOwner")
public func FSFileSecuritySetOwner(_ fileSec: UnsafeRawPointer?, _ owner: UInt32) -> Int32 { set(fileSec, \.owner, owner) }

/// The group's ID, if there is one.
@_cdecl("FSFileSecurityGetGroup")
public func FSFileSecurityGetGroup(_ fileSec: UnsafeRawPointer?, _ group: UnsafeMutablePointer<UInt32>?) -> Int32 { get(fileSec, \.group, group) }

/// Sets the group's ID.
@_cdecl("FSFileSecuritySetGroup")
public func FSFileSecuritySetGroup(_ fileSec: UnsafeRawPointer?, _ group: UInt32) -> Int32 { set(fileSec, \.group, group) }

/// The permission bits, if there are any.
@_cdecl("FSFileSecurityGetMode")
public func FSFileSecurityGetMode(_ fileSec: UnsafeRawPointer?, _ mode: UnsafeMutablePointer<UInt16>?) -> Int32 { get(fileSec, \.mode, mode) }

/// Sets the permission bits.
@_cdecl("FSFileSecuritySetMode")
public func FSFileSecuritySetMode(_ fileSec: UnsafeRawPointer?, _ mode: UInt16) -> Int32 { set(fileSec, \.mode, mode) }

/// The owner's UUID, if one was set.
@_cdecl("FSFileSecurityGetOwnerUUID")
public func FSFileSecurityGetOwnerUUID(_ fileSec: UnsafeRawPointer?, _ owner: UnsafeMutablePointer<CFUUIDBytes>?) -> Int32 { get(fileSec, \.ownerID, owner) }

/// Sets the owner's UUID.
@_cdecl("FSFileSecuritySetOwnerUUID")
public func FSFileSecuritySetOwnerUUID(_ fileSec: UnsafeRawPointer?, _ owner: UnsafePointer<CFUUIDBytes>?) -> Int32 { set(fileSec, \.ownerID, owner?.pointee) }

/// The group's UUID, if one was set.
@_cdecl("FSFileSecurityGetGroupUUID")
public func FSFileSecurityGetGroupUUID(_ fileSec: UnsafeRawPointer?, _ group: UnsafeMutablePointer<CFUUIDBytes>?) -> Int32 { get(fileSec, \.groupID, group) }

/// Sets the group's UUID.
@_cdecl("FSFileSecuritySetGroupUUID")
public func FSFileSecuritySetGroupUUID(_ fileSec: UnsafeRawPointer?, _ group: UnsafePointer<CFUUIDBytes>?) -> Int32 { set(fileSec, \.groupID, group?.pointee) }

/// A copy of the access control list, for the caller to free; _FILESEC_REMOVE_ACL where the list is to be removed.
@_cdecl("FSFileSecurityCopyAccessControlList")
public func FSFileSecurityCopyAccessControlList(_ fileSec: UnsafeRawPointer?, _ accessControlList: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let security = FileSecurity.at(fileSec) else { return Int32(FileCode.parameter) }
    switch security.list {
    case nil: return Int32(FileCode.noProperty)
    case .removed: accessControlList?.pointee = FileSecurity.removal
    case .entries(let bytes): accessControlList?.pointee = bytes.withUnsafeBytes { acl_copy_int_native($0.baseAddress!) }
    }
    return 0
}

/// Sets the access control list to a copy; none for nothing, and one to remove for _FILESEC_REMOVE_ACL.
@_cdecl("FSFileSecuritySetAccessControlList")
public func FSFileSecuritySetAccessControlList(_ fileSec: UnsafeRawPointer?, _ accessControlList: OpaquePointer?) -> Int32 {
    guard let accessControlList else { return set(fileSec, \.list, nil) }
    if accessControlList == FileSecurity.removal { return set(fileSec, \.list, .removed) }
    guard let list = FileSecurity.stored(accessControlList) else { return Int32(FileCode.parameter) }
    return set(fileSec, \.list, list)
}
