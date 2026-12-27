// The FSCatalogInfo and FSForkInfo of a 32-bit program: 144 and 48 bytes,
// their numbers in the machine's order and two bytes apart at the least.
import GraphiteCore
import GraphiteFiles

/// Which of the fields of an FSCatalogInfo a call is for.
public struct CatalogFields: OptionSet, Sendable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static let textEncoding = CatalogFields(rawValue: 0x1), nodeFlags = CatalogFields(rawValue: 0x2)
    public static let volume = CatalogFields(rawValue: 0x4), parent = CatalogFields(rawValue: 0x8), node = CatalogFields(rawValue: 0x10)
    public static let created = CatalogFields(rawValue: 0x20), modified = CatalogFields(rawValue: 0x40)
    public static let attributesModified = CatalogFields(rawValue: 0x80), accessed = CatalogFields(rawValue: 0x100), backedUp = CatalogFields(rawValue: 0x200)
    public static let permissions = CatalogFields(rawValue: 0x400)
    public static let finderInfo = CatalogFields(rawValue: 0x800), extendedFinderInfo = CatalogFields(rawValue: 0x1000)
    public static let valence = CatalogFields(rawValue: 0x2000), dataSizes = CatalogFields(rawValue: 0x4000), resourceSizes = CatalogFields(rawValue: 0x8000)
    public static let sharing = CatalogFields(rawValue: 0x1_0000), privileges = CatalogFields(rawValue: 0x2_0000), userAccess = CatalogFields(rawValue: 0x8_0000)

    /// Those that can be set.
    public static let settable = CatalogFields(rawValue: 0x1FE3)
}

public enum CatalogRecord {

    public static let size = 144

    private enum Offset {
        static let nodeFlags = 0, volume = 2, parent = 4, node = 8, sharing = 12, privileges = 13
        static let created = 16, modified = 24, attributesModified = 32, accessed = 40, backedUp = 48
        static let user = 56, group = 60, userAccess = 65, mode = 66, reserved = 68
        static let finderInfo = 72, extendedFinderInfo = 88, dataSize = 104, resourceSize = 120, valence = 136, textEncoding = 140
    }

    /// Stores the fields asked for, and leaves the others.
    static func store(_ info: CatalogInfo, access: (userAccess: UInt8, userPrivileges: UInt8), volume: Int16, _ which: CatalogFields, in record: UnsafeMutableRawPointer) {
        func set<T: BitwiseCopyable>(_ field: CatalogFields, _ offset: Int, _ value: T) {
            if !which.isDisjoint(with: field) { record.storeBytes(of: value, toByteOffset: offset, as: T.self) }
        }
        // A UTCDateTime: 48 bits of seconds since 1904, then a fraction.
        func set(_ field: CatalogFields, _ offset: Int, _ date: MacDate) {
            let seconds = max(date.utcSeconds, 0)
            set(field, offset, UInt16(truncatingIfNeeded: seconds >> 32))
            set(field, offset + 2, UInt32(truncatingIfNeeded: seconds))
            set(field, offset + 6, UInt16(0))
        }
        set(.nodeFlags, Offset.nodeFlags, UInt16(info.isDirectory ? 0x10 : info.isLocked ? 0x01 : 0))
        set(.volume, Offset.volume, volume)
        set(.parent, Offset.parent, info.parentID.rawValue)
        set(.node, Offset.node, info.nodeID)
        set(.sharing, Offset.sharing, UInt8(0))
        set(.privileges, Offset.privileges, access.userPrivileges)
        set(.created, Offset.created, info.created)
        set(.modified, Offset.modified, info.contentModified)
        set(.attributesModified, Offset.attributesModified, info.attributeModified)
        set(.accessed, Offset.accessed, info.accessed)
        // Nothing keeps when a file was last backed up.
        set(.backedUp, Offset.backedUp, UInt64(0))
        set(.permissions, Offset.user, info.ownerID)
        set(.permissions, Offset.group, info.groupID)
        set(.permissions, Offset.userAccess - 1, UInt8(0))
        set([.permissions, .userAccess], Offset.userAccess, access.userAccess)
        set(.permissions, Offset.mode, info.mode)
        set(.permissions, Offset.reserved, UInt32(0))
        if !which.isDisjoint(with: [.finderInfo, .extendedFinderInfo]) {
            let bytes = machineOrder(info.finderInfo.bytes, isDirectory: info.isDirectory)
            for index in 0..<16 {
                set(.finderInfo, Offset.finderInfo + index, bytes[index])
                set(.extendedFinderInfo, Offset.extendedFinderInfo + index, bytes[16 + index])
            }
        }
        set(.dataSizes, Offset.dataSize, UInt64(clamping: info.dataLogicalSize))
        set(.dataSizes, Offset.dataSize + 8, UInt64(clamping: info.dataPhysicalSize))
        set(.resourceSizes, Offset.resourceSize, UInt64(clamping: info.resourceLogicalSize))
        set(.resourceSizes, Offset.resourceSize + 8, UInt64(clamping: info.resourcePhysicalSize))
        set(.valence, Offset.valence, info.valence)
        // kTextEncodingMacUnicode: a name can be any Unicode text.
        set(.textEncoding, Offset.textEncoding, UInt32(0x7E))
    }

    /// Finder information between a disk's order and the machine's.
    static func machineOrder(_ bytes: [UInt8], isDirectory: Bool) -> [UInt8] {
        #if _endian(big)
        return bytes
        #else
        return FinderInformation.swapped(bytes, isDirectory: isDirectory)
        #endif
    }

    /// What a search compares, from a record. Its dates are in UTC.
    static func values(_ record: UnsafeRawPointer) -> CatalogValues {
        func number<T: BitwiseCopyable>(_ offset: Int, _ type: T.Type) -> T { record.loadUnaligned(fromByteOffset: offset, as: T.self) }
        func date(_ offset: Int) -> Int64 {
            MacDate(utcSeconds: Int64(number(offset, UInt16.self)) << 32 | Int64(number(offset + 2, UInt32.self))).seconds
        }
        var values = CatalogValues()
        values.attributes = UInt8(truncatingIfNeeded: number(Offset.nodeFlags, UInt16.self))
        values.finderInfo = Array(UnsafeRawBufferPointer(start: record + Offset.finderInfo, count: 32))
        values.sizes = [Offset.dataSize, Offset.dataSize + 8, Offset.resourceSize, Offset.resourceSize + 8].map { Int64(clamping: number($0, UInt64.self)) }
        values.dates = [Offset.created, Offset.modified, Offset.backedUp, Offset.attributesModified, Offset.accessed].map(date)
        values.parent = number(Offset.parent, UInt32.self)
        values.node = number(Offset.node, UInt32.self)
        values.valence = number(Offset.valence, UInt32.self)
        values.owner = number(Offset.user, UInt32.self)
        values.group = number(Offset.group, UInt32.self)
        values.mode = number(Offset.mode, UInt16.self)
        return values
    }

    static func isLocked(_ record: UnsafeRawPointer) -> Bool { record.loadUnaligned(fromByteOffset: Offset.nodeFlags, as: UInt16.self) & 1 != 0 }

    static func mode(_ record: UnsafeRawPointer) -> UInt16 { record.loadUnaligned(fromByteOffset: Offset.mode, as: UInt16.self) }

    /// Seconds since 1904.
    static func modified(_ record: UnsafeRawPointer) -> Int64 {
        Int64(record.loadUnaligned(fromByteOffset: Offset.modified, as: UInt16.self)) << 32 | Int64(record.loadUnaligned(fromByteOffset: Offset.modified + 2, as: UInt32.self))
    }

    /// An item's Finder information with the halves that a record gives.
    static func finderInfo(_ record: UnsafeRawPointer, _ which: CatalogFields, over info: FinderInfo, isDirectory: Bool) -> FinderInfo {
        var bytes = machineOrder(info.bytes, isDirectory: isDirectory)
        if which.contains(.finderInfo) { bytes.replaceSubrange(0..<16, with: UnsafeRawBufferPointer(start: record + Offset.finderInfo, count: 16)) }
        if which.contains(.extendedFinderInfo) { bytes.replaceSubrange(16..<32, with: UnsafeRawBufferPointer(start: record + Offset.extendedFinderInfo, count: 16)) }
        return FinderInfo(bytes: machineOrder(bytes, isDirectory: isDirectory))
    }
}

/// What a program is told of an open fork.
public enum ForkRecord {

    public static let size = 48

    public static func store(_ fork: Fork, node: UInt32, volume: Int16, in record: UnsafeMutableRawPointer) {
        record.initializeMemory(as: UInt8.self, repeating: 0, count: size)
        // Whether it can be written, and which of the two forks it is.
        record.storeBytes(of: (fork.canWrite ? 0x01 : 0) | (fork.kind == .resource ? 0x02 : 0), as: UInt8.self)
        record.storeBytes(of: fork.canWrite ? (fork.canRead ? 3 : 2) : 1, toByteOffset: 1, as: Int8.self)
        record.storeBytes(of: volume, toByteOffset: 2, as: Int16.self)
        record.storeBytes(of: node, toByteOffset: 8, as: UInt32.self)
        record.storeBytes(of: fork.kind == .resource ? 1 : 0, toByteOffset: 12, as: UInt32.self)
        record.storeBytes(of: UInt64(fork.position), toByteOffset: 16, as: UInt64.self)
        record.storeBytes(of: UInt64(fork.size), toByteOffset: 24, as: UInt64.self)
        record.storeBytes(of: UInt64((fork.size + 511) / 512 * 512), toByteOffset: 32, as: UInt64.self)
    }
}
