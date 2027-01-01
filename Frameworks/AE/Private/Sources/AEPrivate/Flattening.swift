/// The form of a descriptor that can leave the process: bytes with the high byte of every number first.
///
/// It starts with `dle2` and four zero bytes, then the type, the size of what follows, and the data. The data of
/// a list or record is the number of items and a zero, then each item as its type, size and data, filled up to an
/// even size; a record's items have their keyword first. When the outermost descriptor is a list or a plain
/// record, 16 bytes more come before the number of items: two zeros, the number 24, and the type.
// QUIRK: the layout is the one AEFlattenDesc and AEGetDescData give on macOS 27.0 for data, lists and records,
// byte for byte, including which types have their bytes turned around: an unsigned number of 64 bits is left as
// it is. A record of a type of its own has nothing to tell it from data: it is read as a record when its bytes
// are exactly one or more items after their number, so that an empty one comes back as data. Bytes given for a
// new descriptor that are the flattened form of its very type become what the form stands for. Pinned by
// FlatteningTests. The system's form of an Apple event holds values of its own that mean nothing elsewhere, so an
// event's form here is this implementation's: the zero after the number of parameters is the number of
// attributes, which come first.
public enum Flattening {
    private static let marker = fourCharCode("dle2")

    /// The sizes of the units whose bytes are turned around where memory has the lowest byte first, by type.
    private static let unitSizes: [UInt32: Int] = [
        Code.int16: 2, Code.uint16: 2, Code.unicodeText: 2, fourCharCode("QDpt"): 2,
        Code.int32: 4, Code.uint32: 4, Code.float: 4, Code.type: 4, Code.enumerated: 4, Code.keyword: 4,
        Code.property: 4, Code.processID: 4, fourCharCode("abso"): 4, fourCharCode("fixd"): 4,
        Code.processSerialNumber: 4, Code.int64: 8, Code.double: 8, fourCharCode("ldt "): 8,
    ]

    private static func turned(_ bytes: [UInt8], type: UInt32) -> [UInt8] {
        guard !highByteFirst, let unit = unitSizes[type], bytes.count % unit == 0 else { return bytes }
        return stride(from: 0, to: bytes.count, by: unit).flatMap { bytes[$0..<$0 + unit].reversed() }
    }

    private static func word(_ value: UInt32) -> [UInt8] { readingBytes(ofCode: value) }

    private static func fieldBytes(_ fields: [Field]) -> [UInt8] {
        fields.flatMap { word($0.key) + item($0.value) }
    }

    /// The bytes of data, or the number of items and the items.
    private static func contents(_ descriptor: Descriptor) -> [UInt8] {
        switch descriptor.content {
        case .data(let bytes): turned(bytes, type: descriptor.type)
        case .list(let items): word(UInt32(items.count)) + word(0) + items.flatMap(item)
        case .record(let fields): word(UInt32(fields.count)) + word(0) + fieldBytes(fields)
        case .event(let attributes, let parameters):
            word(UInt32(parameters.count)) + word(UInt32(attributes.count)) + fieldBytes(attributes) + fieldBytes(parameters)
        }
    }

    /// A descriptor inside another: type, size, data, and a zero byte where the size is odd.
    private static func item(_ descriptor: Descriptor) -> [UInt8] {
        let content = contents(descriptor)
        return word(descriptor.type) + word(UInt32(content.count)) + content + (content.count % 2 == 1 ? [0] : [])
    }

    /// What follows the type and size of the outermost descriptor.
    private static func body(_ descriptor: Descriptor) -> [UInt8] {
        let inner = contents(descriptor)
        guard hasLongHeader(descriptor.type), descriptor.fields != nil || descriptor.isList else { return inner }
        return word(0) + word(0) + word(24) + word(descriptor.type) + inner
    }

    private static func hasLongHeader(_ type: UInt32) -> Bool {
        type == Code.list || type == Code.record || type == Code.appleEvent
    }

    /// The flattened form of a descriptor.
    public static func flatten(_ descriptor: Descriptor) -> [UInt8] {
        let body = body(descriptor)
        return word(marker) + word(0) + word(descriptor.type) + word(UInt32(body.count)) + body
    }

    /// What a descriptor's data is when it is asked for: the bytes of data as the machine has them, and the
    /// flattened form of anything with items.
    public static func data(of descriptor: Descriptor) -> [UInt8] {
        if case .data(let bytes) = descriptor.content { return bytes }
        return flatten(descriptor)
    }

    /// The descriptor of a type that some bytes make: what they stand for when they are the flattened form of a
    /// descriptor of that type, as asking for the data of a list gives, and data otherwise.
    public static func descriptor(type: UInt32, bytes: [UInt8]) throws(Failure) -> Descriptor {
        guard bytes.count >= 16, Array(bytes[0..<12]) == word(marker) + word(0) + word(type),
              Array(bytes[12..<16]) == word(UInt32(truncatingIfNeeded: bytes.count - 16)) else {
            return Descriptor(type: type, bytes: bytes)
        }
        return try unflatten(bytes)
    }

    /// Reads a stretch of bytes from its start to its end.
    private struct Reader {
        let bytes: ArraySlice<UInt8>
        var at: Int

        init(_ bytes: ArraySlice<UInt8>) {
            self.bytes = bytes
            at = bytes.startIndex
        }

        var isAtEnd: Bool { at == bytes.endIndex }

        mutating func take(_ count: Int) throws(Failure) -> ArraySlice<UInt8> {
            guard count <= bytes.endIndex - at else { throw .corruptData }
            defer { at += count }
            return bytes[at..<at + count]
        }

        mutating func word() throws(Failure) -> UInt32 {
            try take(4).reduce(0) { $0 << 8 | UInt32($1) }
        }

        /// An item, whose filling to an even size may be missing at the very end.
        mutating func item() throws(Failure) -> Descriptor {
            guard !isAtEnd else { throw .notFound }
            let type = try word()
            let size = Int(try word())
            let content = try take(size)
            if size % 2 == 1, !isAtEnd { at += 1 }
            return try Flattening.read(content, type: type)
        }

        mutating func fields(_ count: UInt32) throws(Failure) -> [Field] {
            var fields: [Field] = []
            for _ in 0..<count {
                guard !isAtEnd else { throw .notFound }
                let key = try word()
                fields.append(Field(key: key, value: try item()))
            }
            return fields
        }
    }

    /// What the bytes of a descriptor of a type hold, starting with the number of items where it has any.
    private static func read(_ content: ArraySlice<UInt8>, type: UInt32) throws(Failure) -> Descriptor {
        var reader = Reader(content)
        switch type {
        case Code.list:
            let count = try reader.word()
            _ = try reader.word()
            var items: [Descriptor] = []
            for _ in 0..<count { items.append(try reader.item()) }
            return Descriptor(type: type, content: .list(items))
        case Code.record:
            let count = try reader.word()
            _ = try reader.word()
            return Descriptor(type: type, content: .record(try reader.fields(count)))
        case Code.appleEvent:
            let count = try reader.word()
            let attributes = try reader.fields(try reader.word())
            return Descriptor(type: type, content: .event(attributes: attributes, parameters: try reader.fields(count)))
        default:
            if let count = try? reader.word(), count > 0, let zero = try? reader.word(), zero == 0,
               let fields = try? reader.fields(count), reader.isAtEnd {
                return Descriptor(type: type, content: .record(fields))
            }
            return Descriptor(type: type, bytes: turned(Array(content), type: type))
        }
    }

    /// The descriptor a flattened form stands for. Bytes after the form are not looked at.
    public static func unflatten(_ bytes: [UInt8]) throws(Failure) -> Descriptor {
        guard bytes.count >= 16 else { throw .truncated }
        var reader = Reader(bytes[...])
        guard try reader.word() == marker, try reader.word() == 0 else { throw .parameter }
        let type = try reader.word()
        let size = Int(try reader.word())
        guard size <= bytes.count - 16 else { throw .truncated }
        var content = try reader.take(size)
        if hasLongHeader(type) {
            guard size >= 24 else { throw .corruptData }
            content = content.dropFirst(16)
        }
        return try read(content, type: type)
    }
}
