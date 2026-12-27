// Alias records: what finds a file again by where it was. The form is the classic Alias Manager's, version 2: 150 bytes at places that don't
// change, then pieces that each start with a number for what they are and a length. Numbers have their high byte first.

import Foundation

public struct AliasContents: Equatable, Sendable {

    public var isDirectory: Bool
    public var volumeName: String
    /// The volume's date, in seconds since 1904.
    public var volumeDate: UInt32
    /// The target's date, in the same seconds.
    public var targetDate: UInt32
    public var targetName: String
    /// The target's path below its volume, with slashes.
    public var path: String
    public var mountPoint: String
    /// How many folders up from the file that the alias is relative to, counting from 1, and how many down from there to the target.
    public var levels: (up: Int16, down: Int16)?
    public var isMinimal: Bool
    /// The numbers of the target and of the folder it is in, where they are known and fit the record.
    public var targetNumber: UInt32?
    public var folderNumber: UInt32?

    public init(isDirectory: Bool, volumeName: String, volumeDate: UInt32, targetDate: UInt32 = 0, targetName: String, path: String, mountPoint: String, levels: (up: Int16, down: Int16)? = nil,
                isMinimal: Bool = false) {
        self.isDirectory = isDirectory
        self.volumeName = volumeName
        self.volumeDate = volumeDate
        self.targetDate = targetDate
        self.targetName = targetName
        self.path = path
        self.mountPoint = mountPoint
        self.levels = levels
        self.isMinimal = isMinimal
    }

    public static func == (a: AliasContents, b: AliasContents) -> Bool { a.bytes == b.bytes }

    static let fixedSize = 150

    private enum Tag {
        static let parentName: UInt16 = 0, colonPath: UInt16 = 2, targetName: UInt16 = 14, volumeName: UInt16 = 15, path: UInt16 = 18, mountPoint: UInt16 = 19
        static let end: UInt16 = 0xFFFF
    }

    /// The full path the target had.
    public var fullPath: String {
        let below = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return mountPoint == "/" || mountPoint.isEmpty ? "/" + below : below.isEmpty ? mountPoint : mountPoint + "/" + below
    }

    /// The path that the target has from a file the alias is relative to, by the folders between them; nothing where they aren't known.
    public func path(from file: String) -> String? {
        guard let levels, levels.up > 0, levels.down > 0 else { return nil }
        let from = file.split(separator: "/"), names = path.split(separator: "/")
        guard from.count >= Int(levels.up), names.count >= Int(levels.down) else { return nil }
        return "/" + (from.dropLast(Int(levels.up)) + names.suffix(Int(levels.down))).joined(separator: "/")
    }

    /// The folders between two paths of a volume, as `levels` counts them.
    public static func levels(from file: String, to target: String) -> (up: Int16, down: Int16) {
        let a = file.split(separator: "/"), b = target.split(separator: "/")
        let shared = zip(a, b).prefix { $0 == $1 }.count
        return (Int16(clamping: a.count - shared), Int16(clamping: b.count - shared))
    }

    // MARK: Writing

    /// The whole record, its user type 0.
    public var bytes: [UInt8] {
        var result: [UInt8] = []
        func number<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.bigEndian) { result += Array($0) } }
        func name(_ text: String, room: Int) {
            let bytes = Array(Array(text.precomposed.utf8).prefix(room - 1))
            result.append(UInt8(bytes.count))
            result += bytes + [UInt8](repeating: 0, count: room - 1 - bytes.count)
        }
        func piece(_ tag: UInt16, _ bytes: [UInt8]) {
            number(tag)
            number(UInt16(clamping: bytes.count))
            result += bytes.prefix(Int(UInt16.max))
            if bytes.count % 2 == 1 { result.append(0) }
        }
        func units(_ text: String) -> [UInt8] {
            let units = Array(text.precomposed.utf16)
            return ([UInt16(units.count)] + units).flatMap { [UInt8($0 >> 8), UInt8(truncatingIfNeeded: $0)] }
        }
        number(UInt32(0))
        number(UInt16(0))
        number(UInt16(2))
        number(UInt16(isDirectory ? 1 : 0))
        name(volumeName, room: 28)
        number(volumeDate)
        result += Array("BD".utf8)
        number(UInt16(1))
        // File numbers have more bits than there is room for: all ones is none.
        number(folderNumber ?? .max)
        name(targetName, room: 64)
        number(targetNumber ?? .max)
        number(targetDate)
        number(UInt64(0))
        number(levels?.up ?? -1)
        number(levels?.down ?? -1)
        number(UInt32(isMinimal ? 0x4A00 : 0x0A00))
        result += Array("cu".utf8) + [UInt8](repeating: 0, count: Self.fixedSize - result.count - 2)
        let folders = fullPath.split(separator: "/").map { $0.map { $0 == ":" ? "/" : String($0) }.joined() }
        if !isMinimal, folders.count > 1 { piece(Tag.parentName, Array(folders[folders.count - 2].utf8)) }
        piece(Tag.colonPath, Array(("/:" + folders.joined(separator: ":")).utf8))
        piece(Tag.targetName, units(targetName))
        piece(Tag.volumeName, units(volumeName))
        piece(Tag.path, Array(path.utf8))
        piece(Tag.mountPoint, Array(mountPoint.utf8))
        number(Tag.end)
        number(UInt16(0))
        result.replaceSubrange(4..<6, with: [UInt8(truncatingIfNeeded: result.count >> 8), UInt8(truncatingIfNeeded: result.count)])
        return result
    }

    // MARK: Reading

    /// From a whole record; nothing for bytes that aren't one.
    public init?(_ bytes: [UInt8]) {
        guard bytes.count >= Self.fixedSize else { return nil }
        func word(_ offset: Int) -> UInt16 { UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1]) }
        func name(_ offset: Int, room: Int) -> String { String(decoding: bytes[offset + 1..<offset + 1 + min(Int(bytes[offset]), room - 1)], as: UTF8.self) }
        func units(_ piece: [UInt8]) -> String {
            String(decoding: stride(from: 2, to: piece.count - 1, by: 2).map { UInt16(piece[$0]) << 8 | UInt16(piece[$0 + 1]) }, as: UTF16.self)
        }
        guard word(6) == 2 else { return nil }
        self.init(isDirectory: word(8) == 1, volumeName: name(10, room: 28), volumeDate: UInt32(word(38)) << 16 | UInt32(word(40)), targetDate: UInt32(word(118)) << 16 | UInt32(word(120)), targetName: name(50, room: 64), path: "", mountPoint: "")
        let up = Int16(bitPattern: word(130)), down = Int16(bitPattern: word(132))
        if up > 0, down > 0 { levels = (up, down) }
        isMinimal = word(136) & 0x4000 != 0
        func fileNumber(_ offset: Int) -> UInt32? {
            let number = UInt32(word(offset)) << 16 | UInt32(word(offset + 2))
            return number == .max || number == 0 ? nil : number
        }
        folderNumber = fileNumber(46)
        targetNumber = fileNumber(114)
        var colonPath = "", offset = Self.fixedSize
        while offset + 4 <= bytes.count, word(offset) != Tag.end {
            let tag = word(offset), end = offset + 4 + Int(word(offset + 2))
            guard end <= bytes.count else { break }
            let piece = Array(bytes[offset + 4..<end])
            switch tag {
            case Tag.colonPath: colonPath = String(decoding: piece, as: UTF8.self)
            case Tag.targetName: targetName = units(piece)
            case Tag.volumeName: volumeName = units(piece)
            case Tag.path: path = String(decoding: piece, as: UTF8.self)
            case Tag.mountPoint: mountPoint = String(decoding: piece, as: UTF8.self)
            default: break
            }
            offset = end + end % 2
        }
        // An older record has only the path with colons, whose first name is the volume's.
        if path.isEmpty, !colonPath.isEmpty {
            path = colonPath.split(separator: ":").dropFirst().map { $0.map { $0 == "/" ? ":" : String($0) }.joined() }.joined(separator: "/")
        }
        guard !path.isEmpty || !mountPoint.isEmpty else { return nil }
    }
}

extension String {
    /// The text as records have it, an accent and its letter in one character where there is one.
    fileprivate var precomposed: String { precomposedStringWithCanonicalMapping }
}
