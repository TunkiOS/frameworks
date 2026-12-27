// The FSVolumeInfo of a 32-bit program: 126 bytes, their numbers in the
// machine's order and two bytes apart at the least.
import GraphiteCore
import GraphiteFiles

/// Which of the fields of an FSVolumeInfo a call is for.
public struct VolumeFields: OptionSet, Sendable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static let created = VolumeFields(rawValue: 0x1), modified = VolumeFields(rawValue: 0x2)
    public static let backedUp = VolumeFields(rawValue: 0x4), checked = VolumeFields(rawValue: 0x8)
    public static let fileCount = VolumeFields(rawValue: 0x10), folderCount = VolumeFields(rawValue: 0x20)
    public static let sizes = VolumeFields(rawValue: 0x40), blocks = VolumeFields(rawValue: 0x80), nextAllocation = VolumeFields(rawValue: 0x100)
    public static let resourceClump = VolumeFields(rawValue: 0x200), dataClump = VolumeFields(rawValue: 0x400), nextNode = VolumeFields(rawValue: 0x800)
    public static let finderInfo = VolumeFields(rawValue: 0x1000), flags = VolumeFields(rawValue: 0x2000)
    public static let fileSystem = VolumeFields(rawValue: 0x4000), drive = VolumeFields(rawValue: 0x8000)

    /// Those that can be set.
    public static let settable: VolumeFields = [.backedUp, .finderInfo, .flags]
}

public enum VolumeRecord {

    public static let size = 126

    /// Stores the fields asked for, and leaves the others. A field that the
    /// file system knows nothing for is 0.
    static func store(_ volume: HVolumeParam, space: Volume.Space?, _ which: VolumeFields, in record: UnsafeMutableRawPointer) {
        func set<T: BitwiseCopyable>(_ field: VolumeFields, _ offset: Int, _ value: T) {
            if !which.isDisjoint(with: field) { record.storeBytes(of: value, toByteOffset: offset, as: T.self) }
        }
        // A UTCDateTime: 48 bits of seconds since 1904, then a fraction.
        func setDate(_ field: VolumeFields, _ offset: Int, _ date: UInt32) {
            let seconds = date == 0 ? 0 : max(MacDate(classicSeconds: date).utcSeconds, 0)
            set(field, offset, UInt16(truncatingIfNeeded: seconds >> 32))
            set(field, offset + 2, UInt32(truncatingIfNeeded: seconds))
            set(field, offset + 6, UInt16(0))
        }
        setDate(.created, 0, volume.creationDate)
        setDate(.modified, 8, volume.modificationDate)
        setDate(.backedUp, 16, 0)
        setDate(.checked, 24, 0)
        set(.fileCount, 32, volume.fileCount)
        set(.folderCount, 36, volume.folderCount)
        set(.sizes, 40, space?.total ?? 0)
        set(.sizes, 48, space?.free ?? 0)
        let blocks = space?.blocks
        set(.blocks, 56, blocks?.blockSize ?? 0)
        set(.blocks, 60, blocks?.blocks ?? 0)
        set(.blocks, 64, blocks?.freeBlocks ?? 0)
        set(.nextAllocation, 68, UInt32(0))
        set(.resourceClump, 72, blocks?.blockSize ?? 0)
        set(.dataClump, 76, blocks?.blockSize ?? 0)
        set(.nextNode, 80, volume.nextCatalogID)
        if which.contains(.finderInfo) { (record + 84).initializeMemory(as: UInt8.self, repeating: 0, count: 32) }
        // It is the default volume, being the only one.
        set(.flags, 116, volume.attributes | 0x20)
        set(.fileSystem, 118, volume.fileSystemID)
        set(.fileSystem, 120, volume.signature)
        set(.drive, 122, volume.driveNumber)
        set(.drive, 124, volume.driverReference)
    }
}

extension ReferencedFiles {

    /// The volume with a number, or with a place from 1 where that isn't 0:
    /// its number, its name and its top folder.
    public func volume(_ number: Int16, index: UInt32) throws(MacError) -> (number: Int16, name: [UInt16], top: FileReference) {
        guard index == 0 ? number == files.volume.reference : index == 1 else { throw .noSuchVolume }
        return (files.volume.reference, Array(files.volume.name.utf16), try reference(to: "/"))
    }

    /// Stores what there is to know of the volume.
    public func volumeInformation(_ which: VolumeFields, in record: UnsafeMutableRawPointer) throws(MacError) {
        let found = files.volumeInformation(HVolumeParam(), name: nil)
        guard found.param.result == 0 else { throw MacError(Int32(found.param.result)) }
        VolumeRecord.store(found.param, space: files.volume.space, which, in: record)
    }

    /// Would set a volume's Finder information or flags, which the file
    /// systems here don't keep.
    public func setVolumeInformation(_ number: Int16, _ which: VolumeFields) throws(MacError) {
        guard number == files.volume.reference else { throw .noSuchVolume }
        guard which.subtracting(.settable).isEmpty else { throw .badInformation }
    }
}
