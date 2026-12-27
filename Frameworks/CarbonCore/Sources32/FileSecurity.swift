// File security objects in the 32-bit CarbonCore off Apple platforms: an owner, a group and permissions, each there or not.
// Access control lists are the Mac's own, and there are none here: an object can only say that a list is to be removed.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import CoreFoundation
import Foundation

private let parameterError: Int32 = -50, noProperty: Int32 = -1428

/// What an FSFileSecurityRef stands for.
private struct FileSecurity {
    var owner: UInt32?, group: UInt32?, mode: UInt16?
    var ownerID: [UInt8]?, groupID: [UInt8]?
    var removesList: Bool?
}

private let securities = Locked<[UInt: FileSecurity]>([:])

@_silgen_name("CarbonCoreCreateFileSecurity")
private func createObject(_ allocator: UnsafeRawPointer?) -> UnsafeRawPointer?

private func made(_ allocator: UnsafeRawPointer?, _ security: FileSecurity) -> UnsafeRawPointer? {
    guard let object = createObject(allocator) else { return nil }
    securities.with { $0[UInt(bitPattern: object)] = security }
    return object
}

private func security(_ pointer: UnsafeRawPointer?) -> FileSecurity? { securities.with { $0[UInt(bitPattern: pointer)] } }

/// Called as the last reference to an object goes.
@c(CarbonCoreFileSecurityEnded)
public func fileSecurityEnded(_ pointer: UnsafeRawPointer?) { securities.with { _ = $0.removeValue(forKey: UInt(bitPattern: pointer)) } }

private func get<Value>(_ pointer: UnsafeRawPointer?, _ property: KeyPath<FileSecurity, Value?>, _ store: (Value) -> Void) -> Int32 {
    guard let security = security(pointer) else { return parameterError }
    guard let value = security[keyPath: property] else { return noProperty }
    store(value)
    return 0
}

private func set<Value>(_ pointer: UnsafeRawPointer?, _ property: WritableKeyPath<FileSecurity, Value?>, _ value: Value?) -> Int32 {
    securities.with { all in
        guard all[UInt(bitPattern: pointer)] != nil else { return parameterError }
        all[UInt(bitPattern: pointer)]![keyPath: property] = value
        return 0
    }
}

private let identifierSize = 16
private func identifier(_ bytes: UnsafeRawPointer?) -> [UInt8]? { bytes.map { Array(UnsafeRawBufferPointer(start: $0, count: identifierSize)) } }
private func store(_ identifier: [UInt8], in bytes: UnsafeMutableRawPointer?) { bytes?.copyMemory(from: identifier, byteCount: identifierSize) }

/// A file security object with nothing in it.
@c(FSFileSecurityCreate)
public func fsFileSecurityCreate(_ allocator: UnsafeRawPointer?) -> UnsafeRawPointer? { made(allocator, FileSecurity()) }

/// One with the owner, the group and the mode of an FSPermissionInfo, and what its own security object has.
@c(FSFileSecurityCreateWithFSPermissionInfo)
public func fsFileSecurityCreateWithFSPermissionInfo(_ allocator: UnsafeRawPointer?, _ permissions: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let permissions else { return nil }
    var result = security(permissions.loadUnaligned(fromByteOffset: 12, as: UnsafeRawPointer?.self)) ?? FileSecurity()
    result.owner = permissions.loadUnaligned(as: UInt32.self)
    result.group = permissions.loadUnaligned(fromByteOffset: 4, as: UInt32.self)
    result.mode = permissions.loadUnaligned(fromByteOffset: 10, as: UInt16.self)
    return made(allocator, result)
}

/// A copy of a file security object.
@c(FSFileSecurityRefCreateCopy)
public func fsFileSecurityRefCreateCopy(_ allocator: UnsafeRawPointer?, _ pointer: UnsafeRawPointer?) -> UnsafeRawPointer? { security(pointer).flatMap { made(allocator, $0) } }

@c(FSFileSecurityGetOwner)
public func fsFileSecurityGetOwner(_ pointer: UnsafeRawPointer?, _ owner: UnsafeMutablePointer<UInt32>?) -> Int32 { get(pointer, \.owner) { owner?.pointee = $0 } }

@c(FSFileSecuritySetOwner)
public func fsFileSecuritySetOwner(_ pointer: UnsafeRawPointer?, _ owner: UInt32) -> Int32 { set(pointer, \.owner, owner) }

@c(FSFileSecurityGetGroup)
public func fsFileSecurityGetGroup(_ pointer: UnsafeRawPointer?, _ group: UnsafeMutablePointer<UInt32>?) -> Int32 { get(pointer, \.group) { group?.pointee = $0 } }

@c(FSFileSecuritySetGroup)
public func fsFileSecuritySetGroup(_ pointer: UnsafeRawPointer?, _ group: UInt32) -> Int32 { set(pointer, \.group, group) }

@c(FSFileSecurityGetMode)
public func fsFileSecurityGetMode(_ pointer: UnsafeRawPointer?, _ mode: UnsafeMutablePointer<UInt16>?) -> Int32 { get(pointer, \.mode) { mode?.pointee = $0 } }

@c(FSFileSecuritySetMode)
public func fsFileSecuritySetMode(_ pointer: UnsafeRawPointer?, _ mode: UInt16) -> Int32 { set(pointer, \.mode, mode) }

/// The owner's UUID, if one was set.
@c(FSFileSecurityGetOwnerUUID)
public func fsFileSecurityGetOwnerUUID(_ pointer: UnsafeRawPointer?, _ owner: UnsafeMutableRawPointer?) -> Int32 { get(pointer, \.ownerID) { store($0, in: owner) } }

@c(FSFileSecuritySetOwnerUUID)
public func fsFileSecuritySetOwnerUUID(_ pointer: UnsafeRawPointer?, _ owner: UnsafeRawPointer?) -> Int32 { set(pointer, \.ownerID, identifier(owner)) }

/// The group's UUID, if one was set.
@c(FSFileSecurityGetGroupUUID)
public func fsFileSecurityGetGroupUUID(_ pointer: UnsafeRawPointer?, _ group: UnsafeMutableRawPointer?) -> Int32 { get(pointer, \.groupID) { store($0, in: group) } }

@c(FSFileSecuritySetGroupUUID)
public func fsFileSecuritySetGroupUUID(_ pointer: UnsafeRawPointer?, _ group: UnsafeRawPointer?) -> Int32 { set(pointer, \.groupID, identifier(group)) }

/// _FILESEC_REMOVE_ACL, which stands for a list to be removed.
private let removal = UnsafeRawPointer(bitPattern: 1)

/// The list to remove, where one is.
@c(FSFileSecurityCopyAccessControlList)
public func fsFileSecurityCopyAccessControlList(_ pointer: UnsafeRawPointer?, _ list: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 { get(pointer, \.removesList) { _ in list?.pointee = removal } }

/// Says that the list is to be removed, or nothing of it for NULL. A list of a program's own gives paramErr.
@c(FSFileSecuritySetAccessControlList)
public func fsFileSecuritySetAccessControlList(_ pointer: UnsafeRawPointer?, _ list: UnsafeRawPointer?) -> Int32 {
    guard list == nil || list == removal else { return parameterError }
    return set(pointer, \.removesList, list == nil ? nil : true)
}
#endif
