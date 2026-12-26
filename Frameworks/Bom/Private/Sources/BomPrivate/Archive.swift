#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// What an item is. The numbers are those that a copier's functions get.
public enum ItemKind: Int32, Sendable { case file = 1, directory, link }

/// An item of an archive.
public struct ArchiveItem: Sendable, Equatable {
    public var name: String
    public var kind: ItemKind
    /// The permissions, if the archive has them.
    public var mode: UInt16?
    /// Seconds since 1970.
    public var modified: Int?
    public var size: Int
    /// Where the data is, and whether it is compressed.
    var place: Range<Int>, isCompressed = false
}

public struct ArchiveError: Error, Equatable {
    /// What macOS 27.0 says of it.
    public var message: String
}

/// An archive's items, one after another as they are in the file.
public struct ArchiveReader {
    public enum Format: Sendable { case zip, cpio, newCPIO }

    private let data: UnsafeRawBufferPointer
    public let format: Format
    private var at = 0
    private var central: [Int: Central] = [:]

    private static let headerError = ArchiveError(message: "Couldn't read pkzip local header")
    private static let cpioError = ArchiveError(message: "cpio read error: bad file format")

    public static func format(of data: UnsafeRawBufferPointer) -> Format? {
        let start = data.prefix(6)
        return start.starts(with: [0x50, 0x4B, 3, 4]) || start.starts(with: [0x50, 0x4B, 5, 6]) ? .zip : start.elementsEqual("070707".utf8) ? .cpio
            : start.elementsEqual("070701".utf8) || start.elementsEqual("070702".utf8) ? .newCPIO : nil
    }

    public init(_ data: UnsafeRawBufferPointer, _ format: Format) throws(ArchiveError) {
        (self.data, self.format) = (data, format)
        guard Self.format(of: data) == format else {
            throw format == .zip ? ArchiveError(message: "Couldn't read PKZip signature") : Self.cpioError
        }
        if format == .zip { central = Self.directory(data) }
    }

    /// The next item, or nil after the last one.
    public mutating func next() throws(ArchiveError) -> ArchiveItem? {
        switch format {
        case .zip: try nextZip()
        case .cpio: try nextCPIO()
        case .newCPIO: try nextNewCPIO()
        }
    }

    /// An item's data.
    public func contents(_ item: ArchiveItem) throws(ArchiveError) -> [UInt8] {
        let part = UnsafeRawBufferPointer(rebasing: data[item.place])
        guard item.isCompressed else { return [UInt8](part) }
        guard let (bytes, _) = try? Inflate.expanded(part, limit: item.size), bytes.count == item.size else { throw ArchiveError(message: "Couldn't read pkzip data") }
        return bytes
    }

    // MARK: PKZIP (APPNOTE.TXT)

    /// What only the directory at the end says of an item.
    private struct Central { var packed: Int, size: Int, mode: UInt16? = nil }

    private static func number(_ data: UnsafeRawBufferPointer, _ at: Int, _ size: Int) -> Int {
        (0..<size).reduce(0) { $0 | Int(data[at + $1]) << ($1 * 8) }
    }

    private static func directory(_ data: UnsafeRawBufferPointer) -> [Int: Central] {
        var all: [Int: Central] = [:]
        guard data.count >= 22 else { return all }
        guard let end = stride(from: data.count - 22, through: max(0, data.count - 22 - 65535), by: -1).first(where: { number(data, $0, 4) == 0x0605_4B50 }) else { return all }
        var at = number(data, end + 16, 4)
        if at == 0xFFFF_FFFF, end >= 20, number(data, end - 20, 4) == 0x0706_4B50 {
            let wide = number(data, end - 12, 8)
            guard wide >= 0, wide <= data.count - 56, number(data, wide, 4) == 0x0606_4B50 else { return all }
            at = number(data, wide + 48, 8)
        }
        while at >= 0, at <= data.count - 46, number(data, at, 4) == 0x0201_4B50 {
            let nameSize = number(data, at + 28, 2), extraSize = number(data, at + 30, 2), next = at + 46 + nameSize + extraSize + number(data, at + 32, 2)
            guard next <= data.count else { break }
            var one = Central(packed: number(data, at + 20, 4), size: number(data, at + 24, 4))
            var place = number(data, at + 42, 4)
            // Numbers that don't fit are in a field of their own, in this order.
            var fields = [one.size, one.packed, place]
            if fields.contains(0xFFFF_FFFF), var wide = extra(data, at + 46 + nameSize, extraSize, 1) {
                for index in fields.indices where fields[index] == 0xFFFF_FFFF && wide.count >= 8 {
                    fields[index] = number(UnsafeRawBufferPointer(rebasing: wide.prefix(8)), 0, 8)
                    wide = wide.dropFirst(8)
                }
                (one.size, one.packed, place) = (fields[0], fields[1], fields[2])
            }
            // A mode without a type is one that a program made up, which macOS leaves out too.
            let mode = UInt16(truncatingIfNeeded: number(data, at + 40, 2))
            if data[at + 5] == 3, mode & 0o170000 != 0 { one.mode = mode }
            all[place] = one
            at = next
        }
        return all
    }

    /// One of the fields after a name.
    private static func extra(_ data: UnsafeRawBufferPointer, _ start: Int, _ size: Int, _ wanted: Int) -> UnsafeRawBufferPointer.SubSequence? {
        var at = start
        while at + 4 <= start + size {
            let length = number(data, at + 2, 2)
            guard at + 4 + length <= start + size else { return nil }
            if number(data, at, 2) == wanted { return data[at + 4..<at + 4 + length] }
            at += 4 + length
        }
        return nil
    }

    private mutating func nextZip() throws(ArchiveError) -> ArchiveItem? {
        guard at <= data.count - 4 else { throw ArchiveError(message: "Couldn't read pkzip signature.") }
        let signature = Self.number(data, at, 4)
        if [0x0201_4B50, 0x0605_4B50, 0x0606_4B50, 0x0806_4B50].contains(signature) { return nil }
        guard signature == 0x0403_4B50, at <= data.count - 30 else { throw Self.headerError }
        let flags = Self.number(data, at + 6, 2), method = Self.number(data, at + 8, 2)
        let nameSize = Self.number(data, at + 26, 2), extraSize = Self.number(data, at + 28, 2), body = at + 30 + nameSize + extraSize
        guard body <= data.count else { throw Self.headerError }
        guard flags & 1 == 0, method == 0 || method == 8 else { throw ArchiveError(message: "Unsupported pkzip item") }
        var packed = Self.number(data, at + 18, 4), size = Self.number(data, at + 22, 4)
        let more = central[at]
        if let more {
            (packed, size) = (more.packed, more.size)
        } else if flags & 8 != 0 {
            // The sizes follow the data, whose end is only known by reading it.
            guard method == 8, let (bytes, used) = try? Inflate.expanded(UnsafeRawBufferPointer(rebasing: data[body...]), limit: 1 << 32) else { throw Self.headerError }
            (packed, size) = (used, bytes.count)
        }
        guard packed >= 0, size >= 0, packed <= data.count - body, method == 8 || packed == size else { throw Self.headerError }
        var name = String(decoding: data[at + 30..<at + 30 + nameSize], as: UTF8.self)
        let isDirectory = name.hasSuffix("/")
        if isDirectory { name.removeLast() }
        var modified = Self.date(Self.number(data, at + 10, 2), Self.number(data, at + 12, 2))
        if let times = Self.extra(data, at + 30 + nameSize, extraSize, 0x5455), times.count >= 5, times.first! & 1 != 0 {
            modified = Int(Int32(truncatingIfNeeded: Self.number(UnsafeRawBufferPointer(rebasing: times), 1, 4)))
        }
        let isLink = more?.mode.map { $0 & 0o170000 == 0o120000 } ?? false
        let item = ArchiveItem(name: name, kind: isDirectory ? .directory : isLink ? .link : .file, mode: more?.mode.map { $0 & 0o777 }, modified: modified,
                               size: size, place: body..<body + packed, isCompressed: method == 8)
        at = body + packed
        if flags & 8 != 0 {
            if at <= data.count - 4, Self.number(data, at, 4) == 0x0807_4B50 { at += 4 }
            // The sizes there are wide or not. What follows them tells.
            let signatures = [0x0403_4B50, 0x0201_4B50, 0x0605_4B50]
            at += at <= data.count - 16 && signatures.contains(Self.number(data, at + 12, 4)) ? 12 : 20
        }
        return item
    }

    /// The date and time of MS-DOS, which are local.
    private static func date(_ time: Int, _ day: Int) -> Int? {
        guard day != 0 else { return nil }
        var parts = tm()
        (parts.tm_year, parts.tm_mon, parts.tm_mday) = (Int32(day >> 9) + 80, Int32(day >> 5 & 15) - 1, Int32(day & 31))
        (parts.tm_hour, parts.tm_min, parts.tm_sec, parts.tm_isdst) = (Int32(time >> 11), Int32(time >> 5 & 63), Int32(time & 31) * 2, -1)
        return Int(mktime(&parts))
    }

    // MARK: cpio (POSIX.1-1988, and the newer format of System V)

    private func digits(_ at: Int, _ count: Int, _ radix: Int) throws(ArchiveError) -> Int {
        guard at + count <= data.count, let number = Int(String(decoding: data[at..<at + count], as: UTF8.self), radix: radix), number >= 0 else { throw Self.cpioError }
        return number
    }

    private func item(mode: Int, modified: Int, name: Range<Int>, body: Int, size: Int) throws(ArchiveError) -> ArchiveItem? {
        guard name.upperBound <= data.count, size <= data.count - body else { throw Self.cpioError }
        let name = String(decoding: data[name].prefix { $0 != 0 }, as: UTF8.self)
        if name == "TRAILER!!!" { return nil }
        let kind: ItemKind = mode & 0o170000 == 0o040000 ? .directory : mode & 0o170000 == 0o120000 ? .link : .file
        return ArchiveItem(name: name, kind: kind, mode: UInt16(mode & 0o777), modified: modified, size: size, place: body..<body + size)
    }

    private mutating func nextCPIO() throws(ArchiveError) -> ArchiveItem? {
        guard at + 76 <= data.count, data[at..<at + 6].elementsEqual("070707".utf8) else { throw Self.cpioError }
        let nameSize = try digits(at + 59, 6, 8), size = try digits(at + 65, 11, 8), body = at + 76 + nameSize
        guard let item = try item(mode: digits(at + 18, 6, 8), modified: digits(at + 48, 11, 8), name: at + 76..<body, body: body, size: size) else { return nil }
        at = body + size
        return item
    }

    private mutating func nextNewCPIO() throws(ArchiveError) -> ArchiveItem? {
        guard at + 110 <= data.count, data[at..<at + 5].elementsEqual("07070".utf8) else { throw Self.cpioError }
        let nameSize = try digits(at + 94, 8, 16), size = try digits(at + 54, 8, 16), body = (at + 110 + nameSize + 3) & ~3
        guard let item = try item(mode: digits(at + 14, 8, 16), modified: digits(at + 46, 8, 16), name: at + 110..<at + 110 + nameSize, body: body, size: size) else { return nil }
        at = (body + size + 3) & ~3
        return item
    }
}
