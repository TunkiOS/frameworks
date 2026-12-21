import Foundation

// Nibs: Interface Builder's compiled interfaces. A current nib is a
// NIBArchive file; Xcode before macOS 10.13's wrote NSKeyedArchiver
// archives (binary or XML property lists), and Interface Builder before
// keyed archives wrote NSArchiver typedstreams. All three are read here
// into one model: a list of objects, each a class name and its keyed
// values, the values referring to other objects by index. The first
// object is the root, whose "IB.objectdata" is the nib's NSIBObjectData.

/// A compiled nib's objects, whichever of the archive formats it is in.
public struct NibArchive {
    /// One value an object keeps under a key.
    public enum Value: Equatable {
        /// A whole number.
        case integer(Int64)
        /// A Boolean.
        case bool(Bool)
        /// A floating-point number.
        case double(Double)
        /// Raw bytes.
        case data([UInt8])
        /// A string, as a keyed archive can keep one in place.
        case string(String)
        /// No value.
        case null
        /// Another object of the archive, by index.
        case object(Int)

        /// The value as a whole number, if it is a number or a Boolean.
        public var integer: Int64? {
            switch self {
            case .integer(let value): value
            case .bool(let value): value ? 1 : 0
            case .double(let value): NibArchive.saturating(value)
            default: nil
            }
        }

        /// The value as a floating-point number, if it is a number or a Boolean.
        public var double: Double? {
            switch self {
            case .integer(let value): Double(value)
            case .bool(let value): value ? 1 : 0
            case .double(let value): value
            default: nil
            }
        }

        /// The index of the object the value refers to, if it refers to one.
        public var reference: Int? {
            if case .object(let index) = self { return index }
            return nil
        }
    }

    /// One archived object: its class, the classes to fall back on when
    /// the first is missing, and its values in order.
    public struct Object {
        /// The name of the object's class.
        public let className: String
        /// The superclasses a NIBArchive lists for a class a program may not have.
        public let fallbacks: [String]
        /// The object's keyed values, in archive order.
        public let values: ArraySlice<(key: String, value: Value)>

        /// Makes an object from its class, fallback classes and values.
        public init(className: String, fallbacks: [String] = [], values: ArraySlice<(key: String, value: Value)>) {
            (self.className, self.fallbacks, self.values) = (className, fallbacks, values)
        }

        /// The first value under `key`.
        public func value(_ key: String) -> Value? { values.first { $0.key == key }?.value }

        /// The index of the object `key` refers to.
        public func reference(_ key: String) -> Int? { value(key)?.reference }

        /// The unkeyed values a collection lists, in order.
        public var elementValues: [Value] {
            values.filter { $0.key == NibArchive.elementKey }.map(\.value)
        }

        /// The objects a collection lists, by index.
        public var elements: [Int] { elementValues.compactMap(\.reference) }
    }

    /// The key a NIBArchive stores the elements of a collection under.
    public static let elementKey = "UINibEncoderEmptyKey"
    /// The key a window template read from a typedstream carries, since such
    /// a template can leave out its content view's autoresizing flag.
    public static let legacyWindowViewKey = "_LegacyWindowView"

    /// The objects, the root first.
    public let objects: [Object]
    /// The nib directory the archive was read from, where resources the
    /// nib names can be too.
    public var wrapper: String?
    /// Whether the nib was a keyed archive or typedstream rather than a NIBArchive.
    public var keyed = false

    /// Makes an archive of objects already read.
    public init(objects: [Object], keyed: Bool = true) {
        self.objects = objects
        self.keyed = keyed
    }

    /// Reads a nib file's bytes; nil if they are none of the formats or are damaged.
    public init?(_ bytes: [UInt8]) {
        if bytes.starts(with: Array("bplist00".utf8)) || KeyedNib.isXML(bytes) {
            guard let objects = KeyedNib.objects(bytes) else { return nil }
            self.init(objects: objects)
            return
        }
        if TypedStream.matches(bytes) {
            guard let objects = LegacyNib.objects(bytes) else { return nil }
            self.init(objects: objects)
            return
        }
        guard let objects = NibArchive.parseNIBArchive(bytes) else { return nil }
        self.init(objects: objects, keyed: false)
    }

    /// Whether the bytes start as a NIBArchive does.
    public static func isNIBArchive(_ bytes: [UInt8]) -> Bool {
        bytes.count >= 50 && Array(bytes[0..<10]) == Array("NIBArchive".utf8)
    }

    /// A double as a whole number, saturating: a nib stores some limits as
    /// the largest float, which a plain conversion traps on.
    static func saturating(_ value: Double) -> Int64 {
        if value.isNaN { return 0 }
        if value >= 0x1p63 { return .max }
        if value < -0x1p63 { return .min }
        return Int64(value)
    }

    /// A NIBArchive: a header of four tables (objects, keys, values and
    /// classes), each an offset and a count, then the tables. Integers in
    /// the tables are seven bits a byte, the last byte with its high bit set.
    private static func parseNIBArchive(_ bytes: [UInt8]) -> [Object]? {
        guard isNIBArchive(bytes) else { return nil }
        func u32(_ at: Int) -> Int {
            Int(bytes[at]) | Int(bytes[at + 1]) << 8 | Int(bytes[at + 2]) << 16 | Int(bytes[at + 3]) << 24
        }
        var failed = false
        func varint(_ position: inout Int) -> Int {
            var result = 0, shift = 0
            while position < bytes.count, shift < 63 {
                let byte = bytes[position]
                position += 1
                result |= Int(byte & 0x7f) << shift
                if byte & 0x80 != 0 { return result }
                shift += 7
            }
            failed = true
            return result
        }
        let (objectCount, objectsAt, keyCount, keysAt) = (u32(18), u32(22), u32(26), u32(30))
        let (valueCount, valuesAt, classCount, classesAt) = (u32(34), u32(38), u32(42), u32(46))
        guard [objectsAt, keysAt, valuesAt, classesAt].allSatisfy({ $0 <= bytes.count }) else { return nil }

        var classes: [(name: String, fallbacks: [Int])] = []
        var position = classesAt
        for _ in 0..<classCount {
            let length = varint(&position), extra = varint(&position)
            guard !failed else { return nil }
            var fallbacks: [Int] = []
            for _ in 0..<extra {
                guard position + 4 <= bytes.count else { return nil }
                fallbacks.append(u32(position))
                position += 4
            }
            guard length >= 0, position + length <= bytes.count else { return nil }
            classes.append((String(decoding: bytes[position..<position + length].prefix { $0 != 0 }, as: UTF8.self), fallbacks))
            position += length
        }
        var keys: [String] = []
        position = keysAt
        for _ in 0..<keyCount {
            let length = varint(&position)
            guard !failed, length >= 0, position + length <= bytes.count else { return nil }
            keys.append(String(decoding: bytes[position..<position + length], as: UTF8.self))
            position += length
        }
        var values: [(key: String, value: Value)] = []
        values.reserveCapacity(valueCount)
        position = valuesAt
        func load<T: FixedWidthInteger>(_ type: T.Type) -> T {
            guard position + MemoryLayout<T>.size <= bytes.count else {
                failed = true
                return 0
            }
            var value: T = 0
            for index in 0..<MemoryLayout<T>.size { value |= T(truncatingIfNeeded: bytes[position + index]) << (8 * index) }
            position += MemoryLayout<T>.size
            return value
        }
        for _ in 0..<valueCount {
            let keyIndex = varint(&position)
            guard !failed, keys.indices.contains(keyIndex), position < bytes.count else { return nil }
            let kind = bytes[position]
            position += 1
            let value: Value
            switch kind {
            case 0: value = .integer(Int64(Int8(bitPattern: load(UInt8.self))))
            case 1: value = .integer(Int64(load(Int16.self)))
            case 2: value = .integer(Int64(load(Int32.self)))
            case 3: value = .integer(load(Int64.self))
            case 4: value = .bool(false)
            case 5: value = .bool(true)
            case 6: value = .double(Double(Float(bitPattern: load(UInt32.self))))
            case 7: value = .double(Double(bitPattern: load(UInt64.self)))
            case 8:
                let length = varint(&position)
                guard !failed, length >= 0, position + length <= bytes.count else { return nil }
                value = .data(Array(bytes[position..<position + length]))
                position += length
            case 9: value = .null
            case 10: value = .object(Int(load(UInt32.self)))
            default: return nil
            }
            values.append((keys[keyIndex], value))
        }
        var objects: [Object] = []
        position = objectsAt
        for _ in 0..<objectCount {
            let cls = varint(&position), first = varint(&position), count = varint(&position)
            guard !failed, classes.indices.contains(cls), first >= 0, count >= 0, first + count <= values.count else { return nil }
            let entry = classes[cls]
            objects.append(Object(className: entry.name,
                                  fallbacks: entry.fallbacks.compactMap { classes.indices.contains($0) ? classes[$0].name : nil },
                                  values: values[first..<first + count]))
        }
        guard !failed else { return nil }
        return objects
    }

    // MARK: Reading values

    /// The string a value is or refers to: an NSString's bytes.
    public func string(_ value: Value?) -> String? {
        switch value {
        case .string(let text)?: return text
        case .object(let index)?: return string(at: index)
        default: return nil
        }
    }

    /// The string of the object at `index`, if it is a string.
    public func string(at index: Int) -> String? {
        guard objects.indices.contains(index) else { return nil }
        let entry = objects[index]
        guard entry.className.hasSuffix("String"), case .data(let bytes)? = entry.value("NS.bytes") else { return nil }
        return String(decoding: bytes, as: UTF8.self)
    }

    /// The string `key` of an object gives.
    public func string(_ key: String, of entry: Object) -> String? { string(entry.value(key)) }

    /// A number a value is, or an archived NSNumber it refers to, as a
    /// whole number and as a floating-point one.
    public func number(_ value: Value?) -> (integer: Int64, real: Double)? {
        switch value {
        case .integer(let number)?: return (number, Double(number))
        case .double(let number)?: return (NibArchive.saturating(number), number)
        case .bool(let flag)?: return (flag ? 1 : 0, flag ? 1 : 0)
        case .object(let index)?:
            guard objects.indices.contains(index), objects[index].className == "NSNumber" else { return nil }
            let entry = objects[index]
            return number(entry.value("NS.intval") ?? entry.value("NS.dblval") ?? entry.value("NS.boolval"))
        default: return nil
        }
    }

    /// The numbers of a point, size or rectangle: a string such as
    /// "{{0, 0}, {320, 480}}", or bytes whose first gives the element type
    /// (6 for floats, 7 for doubles) followed by the elements, least
    /// significant byte first.
    public func doubles(_ value: Value?) -> [Double] {
        if let text = string(value) { return NibArchive.doubles(text) }
        guard case .data(let bytes)? = value, let kind = bytes.first else { return [] }
        let size = kind == 6 ? 4 : 8
        return stride(from: 1, to: bytes.count - size + 1, by: size).map { offset in
            var raw: UInt64 = 0
            for index in 0..<size { raw |= UInt64(bytes[offset + index]) << (8 * index) }
            return size == 4 ? Double(Float(bitPattern: UInt32(raw))) : Double(bitPattern: raw)
        }
    }

    /// The numbers in a geometry string such as "{{0, 0}, {320, 480}}".
    public static func doubles(_ text: String) -> [Double] {
        let separators: Set<Character> = ["{", "}", ",", " "]
        return text.split(whereSeparator: { separators.contains($0) }).compactMap { Double(String($0)) }
    }

    /// The bytes of geometry as a NIBArchive keeps it: doubles after the type byte 7.
    public static func geometry(_ values: [Double]) -> Value {
        var bytes: [UInt8] = [7]
        for value in values { withUnsafeBytes(of: value.bitPattern.littleEndian) { bytes += $0 } }
        return .data(bytes)
    }
}

/// Nibs as Xcode made them before NIBArchive: an NSKeyedArchiver archive,
/// a property list whose "$objects" are the objects, each a dictionary of
/// its keys with its class under "$class", referring to one another by
/// index, and whose "$top" has the nib's own keys. They are read into the
/// objects a NIBArchive gives: the first is the root, in place of "$null";
/// strings, numbers and data are NSString, NSNumber and NSData with a
/// NIBArchive's keys; a collection's "NS.objects" (and "NS.keys") are its
/// unkeyed elements.
enum KeyedNib {
    indirect enum Plist {
        case null, bool(Bool), integer(Int64), real(Double), data([UInt8]), string(String), uid(Int)
        case array([Plist]), dictionary([String: Plist])
    }

    /// A binary property list's top object.
    static func parse(_ bytes: [UInt8]) -> Plist? {
        guard bytes.count >= 40 else { return nil }
        func big(_ at: Int, _ size: Int) -> Int? {
            guard at >= 0, size > 0, size <= 8, at + size <= bytes.count else { return nil }
            let value = bytes[at..<at + size].reduce(UInt64(0)) { $0 << 8 | UInt64($1) }
            return value <= UInt64(Int.max) ? Int(value) : nil
        }
        /// An integer's, real number's or date's bytes: as many as 64 bits.
        func wide(_ at: Int, _ size: Int) -> UInt64? {
            guard at >= 0, size > 0, at + size <= bytes.count else { return nil }
            // A 16-byte integer's low 8 bytes are its value.
            return bytes[at + max(size - 8, 0)..<at + size].reduce(0) { $0 << 8 | UInt64($1) }
        }
        let trailer = bytes.count - 32
        let offsetSize = Int(bytes[trailer + 6]), referenceSize = Int(bytes[trailer + 7])
        guard let count = big(trailer + 8, 8), let top = big(trailer + 16, 8), let table = big(trailer + 24, 8),
              offsetSize > 0, referenceSize > 0 else { return nil }
        var parsed: [Int: Plist] = [:]
        func object(_ index: Int, depth: Int) -> Plist? {
            if let known = parsed[index] { return known }
            guard depth < 64, index < count, let offset = big(table + index * offsetSize, offsetSize), offset < trailer else { return nil }
            let marker = bytes[offset], kind = marker >> 4, low = Int(marker & 0xf)
            var position = offset + 1
            func length() -> Int? {
                guard low == 0xf else { return low }
                guard position < trailer else { return nil }
                let size = 1 << Int(bytes[position] & 0xf)
                defer { position += 1 + size }
                return big(position + 1, size)
            }
            func references(_ number: Int) -> [Plist]? {
                var items: [Plist] = []
                for _ in 0..<number {
                    guard let reference = big(position, referenceSize), let item = object(reference, depth: depth + 1) else { return nil }
                    items.append(item)
                    position += referenceSize
                }
                return items
            }
            let value: Plist
            switch kind {
            case 0x0: value = marker == 0x08 ? .bool(false) : marker == 0x09 ? .bool(true) : .null
            case 0x1:
                guard let raw = wide(position, 1 << low) else { return nil }
                // Integers of fewer than 8 bytes are unsigned.
                value = .integer(low >= 3 ? Int64(bitPattern: raw) : Int64(raw))
            case 0x2, 0x3:
                guard let raw = wide(position, 1 << low) else { return nil }
                value = .real(low == 2 ? Double(Float(bitPattern: UInt32(truncatingIfNeeded: raw))) : Double(bitPattern: raw))
            case 0x4:
                guard let size = length(), position + size <= trailer else { return nil }
                value = .data(Array(bytes[position..<position + size]))
            case 0x5:
                guard let size = length(), position + size <= trailer else { return nil }
                value = .string(String(decoding: bytes[position..<position + size], as: UTF8.self))
            case 0x6:
                guard let size = length(), position + size * 2 <= trailer else { return nil }
                let units = (0..<size).map { UInt16(bytes[position + $0 * 2]) << 8 | UInt16(bytes[position + $0 * 2 + 1]) }
                value = .string(String(decoding: units, as: UTF16.self))
            case 0x8:
                guard let raw = big(position, low + 1) else { return nil }
                value = .uid(raw)
            case 0xa, 0xc:
                guard let size = length(), let items = references(size) else { return nil }
                value = .array(items)
            case 0xd:
                guard let size = length(), let keys = references(size), let values = references(size) else { return nil }
                var dictionary: [String: Plist] = [:]
                for (key, item) in zip(keys, values) {
                    if case .string(let name) = key { dictionary[name] = item }
                }
                value = .dictionary(dictionary)
            default: return nil
            }
            parsed[index] = value
            return value
        }
        return object(top, depth: 0)
    }

    /// Whether the bytes are an XML property list.
    static func isXML(_ bytes: [UInt8]) -> Bool {
        let start = bytes.prefix(64).drop { $0 == 0x20 || $0 == 0x09 || $0 == 0x0a || $0 == 0x0d || $0 == 0xef || $0 == 0xbb || $0 == 0xbf }
        return start.starts(with: Array("<?xml".utf8)) || start.starts(with: Array("<plist".utf8))
            || start.starts(with: Array("<!DOCTYPE plist".utf8))
    }

    /// An XML property list's top object. A dictionary of only CF$UID is
    /// the keyed archive's reference, a UID in the binary form.
    static func parseXML(_ bytes: [UInt8]) -> Plist? {
        var position = 0
        func isSpace(_ byte: UInt8) -> Bool { byte == 0x20 || byte == 0x09 || byte == 0x0a || byte == 0x0d }
        func starts(_ text: String) -> Bool { bytes[position...].starts(with: Array(text.utf8)) }
        func skip(past text: String) -> Bool {
            let needle = Array(text.utf8)
            while position + needle.count <= bytes.count {
                if bytes[position..<position + needle.count].elementsEqual(needle) {
                    position += needle.count
                    return true
                }
                position += 1
            }
            return false
        }
        /// The next element's tag, past declarations and comments: its name,
        /// "/name" for an end tag, and whether it is empty (<true/>).
        func tag() -> (name: String, empty: Bool)? {
            while true {
                while position < bytes.count, isSpace(bytes[position]) { position += 1 }
                guard position < bytes.count, bytes[position] == UInt8(ascii: "<") else { return nil }
                if starts("<?") { guard skip(past: "?>") else { return nil }; continue }
                if starts("<!--") { guard skip(past: "-->") else { return nil }; continue }
                if starts("<!") { guard skip(past: ">") else { return nil }; continue }
                guard let end = bytes[position...].firstIndex(of: UInt8(ascii: ">")) else { return nil }
                var inner = bytes[(position + 1)..<end]
                position = end + 1
                let empty = inner.last == UInt8(ascii: "/")
                if empty { inner = inner.dropLast() }
                return (String(decoding: inner.prefix { !isSpace($0) }, as: UTF8.self), empty)
            }
        }
        /// An element's text, its entities replaced, and its end tag.
        func text(_ open: (name: String, empty: Bool)) -> String? {
            if open.empty { return "" }
            let start = position
            while position < bytes.count, bytes[position] != UInt8(ascii: "<") { position += 1 }
            let raw = String(decoding: bytes[start..<position], as: UTF8.self)
            guard tag()?.name == "/" + open.name else { return nil }
            guard raw.contains("&") else { return raw }
            var result = "", rest = Substring(raw)
            while let amp = rest.firstIndex(of: "&") {
                result += rest[..<amp]
                guard let semicolon = rest[amp...].firstIndex(of: ";") else { break }
                let entity = rest[rest.index(after: amp)..<semicolon]
                switch entity {
                case "lt": result += "<"
                case "gt": result += ">"
                case "amp": result += "&"
                case "quot": result += "\""
                case "apos": result += "'"
                default:
                    let code = entity.hasPrefix("#x") ? UInt32(entity.dropFirst(2), radix: 16)
                        : entity.hasPrefix("#") ? UInt32(entity.dropFirst()) : nil
                    if let code, let scalar = Unicode.Scalar(code) { result.unicodeScalars.append(scalar) }
                }
                rest = rest[rest.index(after: semicolon)...]
            }
            return result + rest
        }
        func base64(_ text: String) -> [UInt8] {
            var bits = 0, count = 0, out: [UInt8] = []
            for byte in text.utf8 {
                let sextet: Int
                switch byte {
                case UInt8(ascii: "A")...UInt8(ascii: "Z"): sextet = Int(byte) - 65
                case UInt8(ascii: "a")...UInt8(ascii: "z"): sextet = Int(byte) - 71
                case UInt8(ascii: "0")...UInt8(ascii: "9"): sextet = Int(byte) + 4
                case UInt8(ascii: "+"): sextet = 62
                case UInt8(ascii: "/"): sextet = 63
                default: continue
                }
                bits = (bits << 6 | sextet) & 0xffff
                count += 6
                if count >= 8 {
                    count -= 8
                    out.append(UInt8(truncatingIfNeeded: bits >> count))
                }
            }
            return out
        }
        func value(_ open: (name: String, empty: Bool), depth: Int) -> Plist? {
            guard depth < 256 else { return nil }
            switch open.name {
            case "true", "false":
                if !open.empty { guard tag()?.name == "/" + open.name else { return nil } }
                return .bool(open.name == "true")
            case "string": return text(open).map { .string($0) }
            case "integer":
                guard let digits = text(open)?.filter({ !$0.isWhitespace }) else { return nil }
                return Int64(digits).map { .integer($0) } ?? UInt64(digits).map { .integer(Int64(bitPattern: $0)) }
            case "real": return text(open).flatMap { Double($0.filter { !$0.isWhitespace }) }.map { .real($0) }
            case "data": return text(open).map { .data(base64($0)) }
            case "date": return text(open).map { .string($0) }
            case "array":
                var items: [Plist] = []
                if open.empty { return .array(items) }
                while let next = tag(), next.name != "/array" {
                    guard let item = value(next, depth: depth + 1) else { return nil }
                    items.append(item)
                }
                return .array(items)
            case "dict":
                var dictionary: [String: Plist] = [:]
                if open.empty { return .dictionary(dictionary) }
                while let next = tag(), next.name != "/dict" {
                    guard next.name == "key", let key = text(next), let valueTag = tag(),
                          let item = value(valueTag, depth: depth + 1) else { return nil }
                    dictionary[key] = item
                }
                if dictionary.count == 1, case .integer(let uid)? = dictionary["CF$UID"] { return .uid(Int(uid)) }
                return .dictionary(dictionary)
            default: return nil
            }
        }
        guard let plist = tag(), plist.name == "plist", let top = tag() else { return nil }
        return value(top, depth: 0)
    }

    /// The archive's objects as a nib's; nil if it is not a keyed archive.
    static func objects(_ bytes: [UInt8]) -> [NibArchive.Object]? {
        guard case .dictionary(let root)? = isXML(bytes) ? parseXML(bytes) : parse(bytes), case .array(let archived)? = root["$objects"],
              case .dictionary(let top)? = root["$top"] else { return nil }
        typealias Entry = (key: String, value: NibArchive.Value)
        var values: [Entry] = []
        var described: [(className: String, fallbacks: [String], range: Range<Int>)] = []
        func value(_ plist: Plist) -> NibArchive.Value? {
            switch plist {
            case .uid(let index): return index == 0 ? .null : .object(index)
            case .integer(let number): return .integer(number)
            case .real(let number): return .double(number)
            case .bool(let flag): return .bool(flag)
            case .data(let data): return .data(data)
            case .string(let text): return .string(text)
            case .null: return .null
            case .array, .dictionary: return nil
            }
        }
        func add(_ className: String, _ fallbacks: [String] = [], _ entries: [Entry]) {
            described.append((className, fallbacks, values.count..<values.count + entries.count))
            values += entries
        }
        func text(_ plist: Plist?) -> String? {
            switch plist {
            case .string(let text)?: return text
            case .uid(let index)? where archived.indices.contains(index): if case .string(let text) = archived[index] { return text }
            default: break
            }
            return nil
        }
        add("NSObject", [], top.sorted { $0.key < $1.key }.compactMap { key, item in value(item).map { (key, $0) } })
        for object in archived.dropFirst() {
            switch object {
            case .string(let string): add("NSString", [], [("NS.bytes", .data(Array(string.utf8)))])
            case .integer(let number): add("NSNumber", [], [("NS.intval", .integer(number))])
            case .real(let number): add("NSNumber", [], [("NS.dblval", .double(number))])
            case .bool(let flag): add("NSNumber", [], [("NS.boolval", .bool(flag))])
            case .data(let data): add("NSData", [], [("NS.bytes", .data(data))])
            case .dictionary(let fields):
                guard case .uid(let classIndex)? = fields["$class"], archived.indices.contains(classIndex),
                      case .dictionary(let cls) = archived[classIndex], case .string(let className)? = cls["$classname"] else {
                    add("$class", [], [])
                    continue
                }
                var fallbacks: [String] = []
                if case .array(let names)? = cls["$classes"] {
                    fallbacks = names.dropFirst().compactMap { if case .string(let name) = $0 { return name } else { return nil } }
                }
                var entries: [Entry] = []
                var elements: [Plist] = [], keys: [Plist]?
                for (key, item) in fields.sorted(by: { $0.key < $1.key }) where key != "$class" {
                    switch (key, item) {
                    case ("NS.objects", .array(let items)): elements = items
                    case ("NS.keys", .array(let items)): keys = items
                    case ("NS.string", _):
                        if let string = text(item) { entries.append(("NS.bytes", .data(Array(string.utf8)))) }
                    default:
                        if let converted = value(item) { entries.append((key, converted)) }
                    }
                }
                if let keys {
                    for (key, item) in zip(keys, elements) {
                        guard let first = value(key), let second = value(item) else { continue }
                        entries.append((NibArchive.elementKey, first))
                        entries.append((NibArchive.elementKey, second))
                    }
                } else {
                    entries += elements.compactMap { value($0).map { (NibArchive.elementKey, $0) } }
                }
                add(className, fallbacks, entries)
            default: add("NSNull", [], [])
            }
        }
        return described.map { NibArchive.Object(className: $0.className, fallbacks: $0.fallbacks, values: values[$0.range]) }
    }
}
