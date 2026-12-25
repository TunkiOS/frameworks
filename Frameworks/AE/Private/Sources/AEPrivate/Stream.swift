/// A descriptor being written piece by piece: lists and records are opened, filled and closed, and data is
/// written whole or in parts.
// QUIRK: what the system answers on macOS 27.0 for writing out of order, seen through the AEStream functions:
// closing a list while a record is open, writing data with no descriptor open and closing a stream nothing was
// written to are refused; a keyword outside a record, a second keyword in a row, a value with no keyword and a
// second value at the top are taken without an error, and the first value at the top stays the result; a stream
// closed with one list, record or descriptor open gives what was written with that closed, and one closed with
// more than one open is refused. Where the system stops the program
// (closing a list that was not opened, setting a record's type with no record open), this refuses. Pinned by
// StreamTests.
public struct DescriptorStream: Sendable {
    private enum Level: Sendable {
        case list([Descriptor])
        case record(type: UInt32, fields: [Field], optional: [UInt32])
        case event(Descriptor)
        case data(type: UInt32, bytes: [UInt8])
    }

    private var levels: [Level] = []
    /// The keyword the next value goes under, for each level that is open.
    private var pendingKeys: [UInt32?] = [nil]
    private var result: Descriptor?

    /// A stream with nothing written.
    public init() {}

    /// A stream that goes on writing the parameters of an event.
    public init(event: Descriptor) throws(Failure) {
        guard case .event = event.content else { throw .notAnAppleEvent }
        levels = [.event(event)]
        pendingKeys = [nil, nil]
    }

    private mutating func add(_ value: Descriptor) {
        let key = pendingKeys[pendingKeys.count - 1]
        pendingKeys[pendingKeys.count - 1] = nil
        guard let last = levels.popLast() else {
            if result == nil { result = value }
            return
        }
        switch last {
        case .list(var items):
            items.append(value)
            levels.append(.list(items))
        case .record(let type, var fields, let optional):
            if let key {
                if let index = fields.firstIndex(where: { $0.key == key }) {
                    fields[index].value = value
                } else {
                    fields.append(Field(key: key, value: value))
                }
            }
            levels.append(.record(type: type, fields: fields, optional: optional))
        case .event(var event):
            if let key { try? event.set(value, forKey: key) }
            levels.append(.event(event))
        case .data:
            levels.append(last)
        }
    }

    /// Writes a whole descriptor.
    public mutating func write(_ value: Descriptor) throws(Failure) {
        if case .data = levels.last { throw .streamBadNesting }
        add(value)
    }

    /// Opens a list.
    public mutating func openList() throws(Failure) {
        if case .data = levels.last { throw .streamBadNesting }
        levels.append(.list([]))
        pendingKeys.append(nil)
    }

    /// Closes the list that is open.
    public mutating func closeList() throws(Failure) {
        guard case .list(let items) = levels.last else { throw .streamBadNesting }
        levels.removeLast()
        pendingKeys.removeLast()
        add(Descriptor(type: Code.list, content: .list(items)))
    }

    /// Opens a record of a type.
    public mutating func openRecord(type: UInt32) throws(Failure) {
        if case .data = levels.last { throw .streamBadNesting }
        levels.append(.record(type: type, fields: [], optional: []))
        pendingKeys.append(nil)
    }

    /// Changes the type of the record that is open.
    public mutating func setRecordType(_ type: UInt32) throws(Failure) {
        guard case .record(_, let fields, let optional) = levels.last else { throw .streamBadNesting }
        levels[levels.count - 1] = .record(type: type, fields: fields, optional: optional)
    }

    /// Closes the record that is open.
    public mutating func closeRecord() throws(Failure) {
        guard case .record(let type, let fields, _) = levels.last else { throw .streamBadNesting }
        levels.removeLast()
        pendingKeys.removeLast()
        add(Descriptor(type: type, content: .record(fields)))
    }

    /// Names the keyword the next value goes under.
    public mutating func writeKey(_ key: UInt32) {
        pendingKeys[pendingKeys.count - 1] = key
    }

    /// Marks a parameter of the event being written as one a receiver may leave unread. Elsewhere it does nothing.
    public mutating func markOptional(_ key: UInt32) {
        guard case .event(var event) = levels.last else { return }
        try? event.markOptional(key)
        levels[levels.count - 1] = .event(event)
    }

    /// Opens a descriptor of a type whose data is written in parts.
    public mutating func openData(type: UInt32) throws(Failure) {
        if case .data = levels.last { throw .streamBadNesting }
        levels.append(.data(type: type, bytes: []))
        pendingKeys.append(nil)
    }

    /// Adds bytes to the descriptor that is open for data.
    public mutating func writeData(_ bytes: [UInt8]) throws(Failure) {
        guard case .data(let type, let written) = levels.last else { throw .streamBadNesting }
        levels[levels.count - 1] = .data(type: type, bytes: written + bytes)
    }

    /// Closes the descriptor that is open for data.
    public mutating func closeData() throws(Failure) {
        guard case .data(let type, let bytes) = levels.last else { throw .streamBadNesting }
        let value = try Flattening.descriptor(type: type, bytes: bytes)
        levels.removeLast()
        pendingKeys.removeLast()
        add(value)
    }

    /// Ends the stream and gives what was written, closing the one list, record or descriptor that may still be
    /// open. More than one of them open is an error.
    public mutating func close() throws(Failure) -> Descriptor {
        var open = levels.count
        if case .event = levels.first { open -= 1 }
        guard open <= 1 else { throw .streamBadNesting }
        while let last = levels.popLast() {
            pendingKeys.removeLast()
            switch last {
            case .list(let items): add(Descriptor(type: Code.list, content: .list(items)))
            case .record(let type, let fields, _): add(Descriptor(type: type, content: .record(fields)))
            case .data(let type, let bytes): add(try Flattening.descriptor(type: type, bytes: bytes))
            case .event(let event): if result == nil { result = event }
            }
        }
        guard let result else { throw .streamBadNesting }
        return result
    }
}
