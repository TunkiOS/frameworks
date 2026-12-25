/// A descriptor with the keyword it is found by.
public struct Field: Sendable, Equatable {
    /// The keyword.
    public var key: UInt32
    /// The descriptor.
    public var value: Descriptor

    /// A descriptor under a keyword.
    public init(key: UInt32, value: Descriptor) {
        self.key = key
        self.value = value
    }
}

/// A value with its type: bytes, a list, a record, or an Apple event.
public struct Descriptor: Sendable, Equatable {
    /// What a descriptor holds.
    @frozen public enum Content: Sendable, Equatable {
        /// Bytes, laid out as the machine has them.
        case data([UInt8])
        /// Descriptors in order.
        case list([Descriptor])
        /// Descriptors by keyword, in the order they were put.
        case record([Field])
        /// A record of parameters, and attributes beside them.
        case event(attributes: [Field], parameters: [Field])
    }

    /// The type.
    public var type: UInt32
    /// What it holds.
    public var content: Content

    /// A descriptor from its parts.
    public init(type: UInt32, content: Content) {
        self.type = type
        self.content = content
    }

    /// A descriptor of bytes.
    public init(type: UInt32, bytes: [UInt8]) {
        self.init(type: type, content: .data(bytes))
    }

    /// The descriptor with no value.
    public static let null = Descriptor(type: Code.null, bytes: [])
    /// A list with nothing in it.
    public static let emptyList = Descriptor(type: Code.list, content: .list([]))
    /// A record with nothing in it.
    public static let emptyRecord = Descriptor(type: Code.record, content: .record([]))

    /// A number of 32 bits.
    public static func int32(_ value: Int32) -> Descriptor {
        Descriptor(type: Code.int32, bytes: withUnsafeBytes(of: value.littleEndian, Array.init))
    }

    /// A number of 16 bits.
    public static func int16(_ value: Int16) -> Descriptor {
        Descriptor(type: Code.int16, bytes: withUnsafeBytes(of: value.littleEndian, Array.init))
    }

    /// A four-character code of a type, which is `type`, `enum` or another type of four bytes.
    public static func code(_ value: UInt32, as type: UInt32 = Code.type) -> Descriptor {
        Descriptor(type: type, bytes: memoryBytes(ofCode: value))
    }

    /// Text in bytes.
    public static func text(_ value: String) -> Descriptor {
        Descriptor(type: Code.text, bytes: Array(value.utf8))
    }

    /// The four-character code in a descriptor of four bytes.
    public var codeValue: UInt32? {
        guard case .data(let bytes) = content, bytes.count == 4 else { return nil }
        return bytes.reversed().reduce(0) { $0 << 8 | UInt32($1) }
    }

    /// Whether it is a list.
    var isList: Bool {
        if case .list = content { return true }
        return false
    }

    /// Whether it has keywords: a record, whatever its type, or an Apple event.
    public var isRecord: Bool {
        switch content {
        case .record, .event: true
        case .data, .list: false
        }
    }

    /// The fields that keywords find: a record's own, or an event's parameters.
    public var fields: [Field]? {
        switch content {
        case .record(let fields): fields
        case .event(_, let parameters): parameters
        case .data, .list: nil
        }
    }

    private mutating func setFields(_ fields: [Field]) {
        switch content {
        case .record: content = .record(fields)
        case .event(let attributes, _): content = .event(attributes: attributes, parameters: fields)
        case .data, .list: break
        }
    }

    // MARK: By place

    /// How many items a list, record or event has.
    public func count() throws(Failure) -> Int {
        switch content {
        case .list(let items): return items.count
        case .record(let fields), .event(_, let fields): return fields.count
        case .data: throw .wrongDataType
        }
    }

    /// The item at a place, counted from 1, and its keyword, which for a list is the wildcard.
    public func item(at index: Int) throws(Failure) -> Field {
        switch content {
        case .list(let items):
            guard index >= 1, index <= items.count else { throw .notFound }
            return Field(key: Code.wildcard, value: items[index - 1])
        case .record(let fields), .event(_, let fields):
            guard index >= 1, index <= fields.count else { throw .notFound }
            return fields[index - 1]
        case .data:
            throw .wrongDataType
        }
    }

    /// Puts an item into a list: at the end for place 0 or the place after the last, in place of the item
    /// there for a place that has one. Any other place is refused.
    // QUIRK: place 0 adds at the end, and so does the place after the last; a place with an item replaces it.
    // Observed on macOS 27.0 with AEPutPtr and AECountItems. The system stops the program for a place further
    // out or below zero, where this answers that the place is illegal. Pinned by DescriptorTests.places.
    public mutating func put(_ item: Descriptor, at index: Int) throws(Failure) {
        guard case .list(var items) = content else { throw .wrongDataType }
        if index == 0 || index == items.count + 1 {
            items.append(item)
        } else if index >= 1, index <= items.count {
            items[index - 1] = item
        } else {
            throw .illegalIndex
        }
        content = .list(items)
    }

    /// Takes the item at a place out of a list, record or event.
    public mutating func remove(at index: Int) throws(Failure) {
        guard index != 0 else { throw .parameter }
        switch content {
        case .list(var items):
            guard index >= 1, index <= items.count else { throw .notFound }
            items.remove(at: index - 1)
            content = .list(items)
        case .record(var fields), .event(_, var fields):
            guard index >= 1, index <= fields.count else { throw .notFound }
            fields.remove(at: index - 1)
            setFields(fields)
        case .data:
            throw .wrongDataType
        }
    }

    // MARK: By keyword

    /// The descriptor under a keyword.
    public func value(forKey key: UInt32) throws(Failure) -> Descriptor {
        guard let fields else { throw .notADescriptor }
        guard let field = fields.first(where: { $0.key == key }) else { throw .notFound }
        return field.value
    }

    /// Puts a descriptor under a keyword: in place of the one there, or after the last.
    public mutating func set(_ value: Descriptor, forKey key: UInt32) throws(Failure) {
        guard var fields else { throw .notADescriptor }
        if let index = fields.firstIndex(where: { $0.key == key }) {
            fields[index].value = value
        } else {
            fields.append(Field(key: key, value: value))
        }
        setFields(fields)
    }

    /// Takes the descriptor under a keyword out.
    public mutating func removeValue(forKey key: UInt32) throws(Failure) {
        guard var fields else { throw .notADescriptor }
        guard let index = fields.firstIndex(where: { $0.key == key }) else { throw .notFound }
        fields.remove(at: index)
        setFields(fields)
    }

    // MARK: Events

    /// An Apple event with the attributes every event has.
    ///
    /// - Parameters:
    ///   - eventClass: the event's class.
    ///   - eventID: the event's identifier within the class.
    ///   - target: where it goes.
    ///   - returnID: the number that pairs a reply with it.
    ///   - transactionID: the transaction it belongs to.
    ///   - sender: the number of the process that makes it.
    // QUIRK: a new event has, besides what it was made with, a timeout of 0, the interaction level 0x70, the
    // source 3, the sender as a serial number of 1 and the process's number, and no wish for a reply. Observed
    // on macOS 27.0 by reading each attribute of an event AECreateAppleEvent made. Pinned by EventTests.attributes.
    public static func event(eventClass: UInt32, eventID: UInt32, target: Descriptor, returnID: Int16, transactionID: Int32, sender: Int32) -> Descriptor {
        let serial = withUnsafeBytes(of: Int32(1).littleEndian, Array.init) + withUnsafeBytes(of: sender.littleEndian, Array.init)
        let attributes = [
            Field(key: Code.eventClass, value: .code(eventClass)),
            Field(key: Code.eventID, value: .code(eventID)),
            Field(key: Code.address, value: target),
            Field(key: Code.returnID, value: .int16(returnID)),
            Field(key: Code.transactionID, value: .int32(transactionID)),
            Field(key: Code.timeout, value: .int32(0)),
            Field(key: Code.interactionLevel, value: .int32(0x70)),
            Field(key: Code.eventSource, value: .int16(3)),
            Field(key: Code.sender, value: Descriptor(type: Code.processSerialNumber, bytes: serial)),
            Field(key: Code.replyRequested, value: .int32(0)),
        ]
        return Descriptor(type: Code.appleEvent, content: .event(attributes: attributes, parameters: []))
    }

    /// The attribute under a keyword. Only an event has attributes.
    public func attribute(forKey key: UInt32) throws(Failure) -> Descriptor {
        guard case .event(let attributes, _) = content else { throw .parameter }
        guard let field = attributes.first(where: { $0.key == key }) else { throw .notFound }
        return field.value
    }

    /// Puts an attribute under a keyword: in place of the one there, or after the last.
    public mutating func setAttribute(_ value: Descriptor, forKey key: UInt32) throws(Failure) {
        guard case .event(var attributes, let parameters) = content else { throw .parameter }
        if let index = attributes.firstIndex(where: { $0.key == key }) {
            attributes[index].value = value
        } else {
            attributes.append(Field(key: key, value: value))
        }
        content = .event(attributes: attributes, parameters: parameters)
    }

    /// The keywords of the parameters a receiver may leave unread.
    public var optionalKeywords: [UInt32] {
        guard let list = try? attribute(forKey: Code.optionalKeywords), case .list(let items) = list.content else { return [] }
        return items.compactMap(\.codeValue)
    }

    /// Marks a parameter as one a receiver may leave unread.
    public mutating func markOptional(_ key: UInt32) throws(Failure) {
        var keywords = (try? attribute(forKey: Code.optionalKeywords)) ?? .emptyList
        guard case .list(var items) = keywords.content else { throw .wrongDataType }
        guard !items.contains(where: { $0.codeValue == key }) else { return }
        items.append(.code(key, as: Code.keyword))
        keywords.content = .list(items)
        try setAttribute(keywords, forKey: Code.optionalKeywords)
    }

    /// The reply to an event: an answer addressed to the event's sender, with the event's return number.
    public func reply(sender: Int32) -> Descriptor {
        let target = (try? attribute(forKey: Code.sender)) ?? .null
        let returnID = (try? attribute(forKey: Code.returnID).coerced(to: Code.int16))?.int64Value ?? 0
        let transaction = (try? attribute(forKey: Code.transactionID).coerced(to: Code.int32))?.int64Value ?? 0
        return .event(
            eventClass: Code.coreEventClass, eventID: Code.answer, target: target,
            returnID: Int16(truncatingIfNeeded: returnID), transactionID: Int32(truncatingIfNeeded: transaction), sender: sender)
    }
}
