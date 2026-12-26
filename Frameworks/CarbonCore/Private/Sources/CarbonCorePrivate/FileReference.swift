// What an FSRef holds, and the parts of catalog information that don't depend on a file system.

/// An FSRef: 80 bytes that name a file by its number on its volume, so that it is found after it is renamed or moved.
///
/// QUIRK: programs treat the bytes as opaque, but frameworks hand FSRefs to each other. The fields that are used here are where the bytes of
/// a system FSRef for a file with known numbers have them, observed on macOS 27.0 and pinned by TestFileReferences.
public struct FileReference: Equatable, Sendable {

    public static let size = 80

    public var volume: Int16
    public var isDirectory: Bool
    public var node: UInt64
    public var parent: UInt64
    /// Which of a file's hard links it is; the node for a file with one.
    public var link: UInt64

    public init(volume: Int16, isDirectory: Bool, node: UInt64, parent: UInt64, link: UInt64) {
        self.volume = volume
        self.isDirectory = isDirectory
        self.node = node
        self.parent = parent
        self.link = link
    }

    /// From an FSRef's bytes; nothing for bytes that no FSRef has.
    public init?(_ bytes: UnsafeRawPointer) {
        let volume = bytes.loadUnaligned(as: Int16.self), kind = bytes.load(fromByteOffset: 3, as: UInt8.self)
        guard volume != 0, kind == 0xD0 || kind == 0x90 else { return nil }
        self.init(volume: volume, isDirectory: kind == 0xD0, node: bytes.loadUnaligned(fromByteOffset: 16, as: UInt64.self),
                  parent: bytes.loadUnaligned(fromByteOffset: 24, as: UInt64.self), link: bytes.loadUnaligned(fromByteOffset: 32, as: UInt64.self))
        if link == 0 { link = node }
    }

    public func store(in bytes: UnsafeMutableRawPointer) {
        bytes.initializeMemory(as: UInt8.self, repeating: 0, count: Self.size)
        bytes.storeBytes(of: volume, as: Int16.self)
        bytes.storeBytes(of: isDirectory ? 0xD0 : 0x90, toByteOffset: 3, as: UInt8.self)
        // The system's CFURL takes no reference that has 0 here, where the system's own have numbers of the process that made them.
        bytes.storeBytes(of: 1, toByteOffset: 4, as: UInt32.self)
        bytes.storeBytes(of: node, toByteOffset: 16, as: UInt64.self)
        bytes.storeBytes(of: parent, toByteOffset: 24, as: UInt64.self)
        bytes.storeBytes(of: link, toByteOffset: 32, as: UInt64.self)
    }
}

/// Finder information: 32 bytes that a disk has with the high byte of each number first.
public enum FinderInformation {

    /// Turns the numbers of one form into the other's; the bytes that are reserved stay.
    public static func swapped(_ bytes: [UInt8], isDirectory: Bool) -> [UInt8] {
        guard bytes.count == 32 else { return bytes }
        var result = bytes
        func swap(_ start: Int, _ count: Int) { result.replaceSubrange(start..<start + count, with: bytes[start..<start + count].reversed()) }
        // A folder has a window's rectangle where a file has its type and creator.
        if isDirectory { for start in stride(from: 0, to: 8, by: 2) { swap(start, 2) } } else { swap(0, 4); swap(4, 4) }
        for start in stride(from: 8, to: 16, by: 2) { swap(start, 2) }
        if isDirectory { swap(16, 2); swap(18, 2); swap(20, 4) } else { for start in stride(from: 16, to: 24, by: 2) { swap(start, 2) } }
        swap(24, 2)
        swap(26, 2)
        swap(28, 4)
        return result
    }
}

/// A time of a file system in the units of a UTCDateTime.
extension UTCSeconds {

    private static let from1904To1970: Int64 = 2_082_844_800

    /// From seconds and nanoseconds since 1970; what is before 1904 is 0.
    public init(seconds: Int64, nanoseconds: Int64) {
        let whole = seconds + Self.from1904To1970
        guard whole >= 0 else { self.init(high: 0, low: 0, fraction: 0); return }
        self.init(high: UInt16(truncatingIfNeeded: whole >> 32), low: UInt32(truncatingIfNeeded: whole), fraction: UInt16(truncatingIfNeeded: nanoseconds * 65536 / 1_000_000_000))
    }

    /// Seconds and nanoseconds since 1970.
    public var sinceEpoch: (seconds: Int64, nanoseconds: Int64) {
        (Int64(high) << 32 + Int64(low) - Self.from1904To1970, Int64(fraction) * 1_000_000_000 / 65536)
    }
}

/// Where a call on an open fork is to start.
public enum ForkPositioning {

    /// The place a position mode and an offset name in a fork; nothing for one before the start.
    public static func place(mode: UInt16, offset: Int64, mark: Int64, end: Int64) -> Int64? {
        let result: (partialValue: Int64, overflow: Bool)
        switch mode & 3 {
        case 0: return mark
        case 1: result = (offset, false)
        case 2: result = end.addingReportingOverflow(offset)
        default: result = mark.addingReportingOverflow(offset)
        }
        return result.overflow || result.partialValue < 0 ? nil : result.partialValue
    }

    /// The character a read stops after, which the high byte of the mode has where its newline bit is set.
    public static func newLine(mode: UInt16) -> UInt8? { mode & 0x80 != 0 ? UInt8(mode >> 8) : nil }
}
