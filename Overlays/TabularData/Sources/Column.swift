// Column: a named, copy-on-write collection of optional elements.

import Foundation

/// A named, ordered collection of optional values of one type.
public struct Column<WrappedElement>: OptionalColumnProtocol {
    /// The type of the elements the column yields.
    public typealias Element = WrappedElement?
    /// The type of a position in the column.
    public typealias Index = Int
    /// The type of the column's range of positions.
    public typealias Indices = Range<Int>
    /// The iterator that walks the column.
    public typealias Iterator = IndexingIterator<Column<WrappedElement>>
    /// The type of a contiguous piece of the column.
    public typealias SubSequence = ColumnSlice<WrappedElement>

    /// The name of the column.
    public var name: String
    internal var _storage: PackedOptionalsStorage<WrappedElement>

    /// The number of elements, missing ones included.
    public var count: Int {
        _storage.count
    }

    /// The number of elements that are missing (nil).
    public var missingCount: Int {
        _storage.nilCount
    }

    /// The type of the values the column holds, ignoring that any may be missing.
    public var wrappedElementType: any Any.Type {
        WrappedElement.self
    }

    /// An empty column of the same element type, used to build further columns of that type.
    public var prototype: any AnyColumnPrototype {
        _ColumnPrototype<WrappedElement>(name: name)
    }

    /// Creates an empty column with room reserved for a number of elements.
    public init(name: String, capacity: Int) {
        self.name = name
        _storage = PackedOptionalsStorage(capacity: Swift.max(capacity, 0))
    }

    /// Creates an empty column named by an identifier, with room reserved for a number of elements.
    public init(_ id: ColumnID<WrappedElement>, capacity: Int) {
        self.init(name: id.name, capacity: capacity)
    }

    /// Creates a column from a name and a sequence of elements.
    public init<S>(name: String, contents: S) where S: Sequence, S.Element == WrappedElement? {
        self.init(name: name, capacity: contents.underestimatedCount)
        append(contentsOf: contents)
    }

    /// Creates a column from a name and a sequence of elements.
    public init<S>(name: String, contents: S) where WrappedElement == S.Element, S: Sequence {
        self.init(name: name, capacity: contents.underestimatedCount)
        append(contentsOf: contents)
    }

    /// Creates a column from an identifier and a sequence of elements.
    public init<S>(_ id: ColumnID<S.Element>, contents: S) where S: Sequence, S.Element == WrappedElement? {
        self.init(name: id.name, contents: contents)
    }

    /// Creates a column from an identifier and a sequence of elements.
    public init<S>(_ id: ColumnID<S.Element>, contents: S) where WrappedElement == S.Element, S: Sequence {
        self.init(name: id.name, contents: contents)
    }

    /// Creates a column holding a copy of the elements of a slice.
    public init(_ slice: ColumnSlice<WrappedElement>) {
        self.init(name: slice.name, contents: slice.slice)
    }

    /// Makes the storage unique with room for extra more elements.
    internal mutating func _reserve(_ extra: Int) {
        let needed = _storage.count + extra
        if !isKnownUniquelyReferenced(&_storage) {
            _storage = _storage.createNew(minimumCapacity: needed, growForAppend: extra > 0)
        } else if needed > _storage.capacity {
            _storage.grow(minimumCapacity: needed, growForAppend: true)
        }
    }

    /// Adds to the end of the column.
    public mutating func append(_ element: Element) {
        _reserve(1)
        _storage.append(element)
    }

    /// Adds to the end of the column.
    public mutating func append(_ element: WrappedElement) {
        _reserve(1)
        _storage.append(element)
    }

    /// Adds to the end of the column.
    public mutating func append<S>(contentsOf sequence: S) where S: Sequence, S.Element == WrappedElement? {
        _reserve(sequence.underestimatedCount)
        for element in sequence {
            if _storage.count == _storage.capacity { _reserve(1) }
            _storage.append(element)
        }
    }

    /// Adds to the end of the column.
    public mutating func append<S>(contentsOf sequence: S) where WrappedElement == S.Element, S: Sequence {
        _reserve(sequence.underestimatedCount)
        for element in sequence {
            if _storage.count == _storage.capacity { _reserve(1) }
            _storage.append(element)
        }
    }

    internal mutating func _insert(_ element: Element, at index: Int) {
        precondition(index >= 0 && index <= count, "Index out of range")
        _reserve(1)
        _storage.buffer.replaceSubrange(index ..< index, with: CollectionOfOne(element))
    }

    /// Removes the element at a position.
    public mutating func remove(at index: Int) {
        precondition(index >= 0 && index < count, "Index out of range")
        _reserve(0)
        _storage.buffer.replaceSubrange(index ..< index + 1, with: EmptyCollection())
    }

    /// Transforms every element into a new column; the closure may return nil for a missing result.
    public func map<T>(_ transform: (Element) throws -> T?) rethrows -> Column<T> {
        let result = Column<T>(name: name, capacity: count)
        for element in self { result._storage.append(try transform(element)) }
        return result
    }

    /// The transformed present elements; missing ones are left out.
    public func mapNonNil<T>(_ transform: (WrappedElement) throws -> T?) rethrows -> Column<T> {
        let result = Column<T>(name: name, capacity: count - missingCount)
        for case let element? in self { result._storage.append(try transform(element)) }
        return result
    }

    /// Replaces each element, in place, with the result of the closure.
    public mutating func transform(_ transform: (Element) throws -> Element) rethrows {
        _reserve(0)
        let buffer = _storage.buffer
        for i in 0 ..< buffer.count { buffer[i] = try transform(buffer[i]) }
    }

    /// Replaces each element, in place, with the result of the closure.
    public mutating func transform(_ transform: (WrappedElement) throws -> WrappedElement) rethrows {
        _reserve(0)
        let buffer = _storage.buffer
        for i in 0 ..< buffer.count where !buffer.isNil(at: i) {
            buffer[i] = try transform(buffer.firstElementAddress[i])
        }
    }

    /// The elements for which the closure returns true, as a discontiguous slice.
    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> DiscontiguousColumnSlice<WrappedElement> {
        var included: [Int] = []
        for i in 0 ..< count where try isIncluded(self[i]) { included.append(i) }
        return DiscontiguousColumnSlice(column: self, set: _RangeSet(sortedIndices: included))
    }

    /// This column with its element type erased.
    public func eraseToAnyColumn() -> AnyColumn {
        AnyColumn(_ColumnBox(column: self))
    }

    /// The elements at the indices given, nil where an index is.
    internal func _gathering<S: Sequence>(_ indices: S) -> Column<WrappedElement> where S.Element == Int? {
        var result = Column(name: name, capacity: indices.underestimatedCount)
        for index in indices {
            if result._storage.count == result._storage.capacity { result._reserve(1) }
            result._storage.append(index.flatMap { self[$0] })
        }
        return result
    }
}

extension Column: RandomAccessCollection, MutableCollection {
    /// The position of the first element.
    public var startIndex: Int {
        0
    }

    /// The position one past the last element.
    public var endIndex: Int {
        count
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(after i: Int) -> Int {
        i + 1
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(before i: Int) -> Int {
        i - 1
    }

    /// The element at a position in the column.
    public subscript(position: Int) -> Element {
        get {
            precondition(position >= 0 && position < count, "Index out of range")
            return _storage.buffer[position]
        }
        set {
            precondition(position >= 0 && position < count, "Index out of range")
            _reserve(0)
            _storage.buffer[position] = newValue
        }
    }

    @usableFromInline
    internal func isNil(at index: Int) -> Bool {
        _storage.buffer.isNil(at: index)
    }

    /// The part of the column covered by a range of positions.
    public subscript(bounds: Range<Int>) -> ColumnSlice<WrappedElement> {
        get {
            precondition(bounds.lowerBound >= 0 && bounds.upperBound <= count, "Range out of bounds")
            return ColumnSlice(base: self, bounds: bounds)
        }
        set {
            precondition(newValue.count == bounds.count, "Replacement must have the same count")
            var position = bounds.lowerBound
            for element in newValue {
                self[position] = element
                position += 1
            }
        }
    }

    /// The part of the column covered by any kind of range expression.
    public subscript<R>(range: R) -> ColumnSlice<WrappedElement> where R: RangeExpression, R.Bound == Int {
        get {
            self[range.relative(to: self)]
        }
        set {
            self[range.relative(to: self)] = newValue
        }
    }

    /// The elements whose flag in the mask is true, as a discontiguous slice.
    public subscript<C>(mask: C) -> DiscontiguousColumnSlice<WrappedElement> where C: Collection, C.Element == Bool {
        precondition(mask.count == count, "Length mismatch. mask: \(mask.count)    column: \(count)")
        var included: [Int] = []
        for (i, isIncluded) in mask.enumerated() where isIncluded && i < count { included.append(i) }
        return DiscontiguousColumnSlice(column: self, set: _RangeSet(sortedIndices: included))
    }

    /// Elements are packed, not stored as optionals: there is no contiguous storage of optionals.
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<WrappedElement?>) throws -> R) rethrows -> R? {
        nil
    }

    /// Gives the closure direct, mutable access to the elements when they are stored contiguously.
    public mutating func withContiguousMutableStorageIfAvailable<R>(_ body: (inout UnsafeMutableBufferPointer<WrappedElement?>) throws -> R) rethrows -> R? {
        nil
    }

    /// The packed elements, when none is missing.
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<WrappedElement>) throws -> R) rethrows -> R? {
        guard missingCount == 0 else { return nil }
        return try body(UnsafeBufferPointer(start: _storage.buffer.firstElementAddress, count: count))
    }

    /// Gives the closure direct, mutable access to the elements when they are stored contiguously.
    public mutating func withContiguousMutableStorageIfAvailable<R>(_ body: (inout UnsafeMutableBufferPointer<WrappedElement>) throws -> R) rethrows -> R? {
        guard missingCount == 0 else { return nil }
        _reserve(0)
        var buffer = UnsafeMutableBufferPointer(start: _storage.buffer.firstElementAddress, count: count)
        let start = buffer.baseAddress, length = buffer.count
        defer { precondition(buffer.baseAddress == start && buffer.count == length, "The buffer can't be replaced") }
        return try body(&buffer)
    }
}

extension Column: Equatable where WrappedElement: Equatable {
    /// Whether two values are equal.
    public static func == (a: Column<WrappedElement>, b: Column<WrappedElement>) -> Bool {
        a.name == b.name && a.elementsEqual(b)
    }
}

extension Column: Hashable where WrappedElement: Hashable {
    /// The first occurrence of each different element, as a slice.
    public func distinct() -> DiscontiguousColumnSlice<WrappedElement> {
        DiscontiguousColumnSlice(column: self, set: _RangeSet(sortedIndices: _distinctIndices(self, indices: 0 ..< count)))
    }

    /// Mixes the name and every element into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(count)
        for element in self { hasher.combine(element) }
    }
}

/// The indices of the first occurrence of each value (nil included).
internal func _distinctIndices<C: Collection, I: Sequence>(_ collection: C, indices: I) -> [Int]
where C.Index == Int, I.Element == Int, C.Element: Hashable {
    var seen = Set<C.Element>()
    var result: [Int] = []
    for i in indices where seen.insert(collection[i]).inserted { result.append(i) }
    return result
}

private enum _ColumnCodingKeys: String, CodingKey {
    /// The keys a column is encoded under.
    case name, elements
}

extension Column: Encodable where WrappedElement: Encodable {
    /// Encodes the column into a keyed container, writing its name and elements.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: _ColumnCodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(Array(self), forKey: .elements)
    }
}

extension Column: Decodable where WrappedElement: Decodable {
    /// Decodes a column from its name and elements.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: _ColumnCodingKeys.self)
        let name = try container.decode(String.self, forKey: .name)
        let elements = try container.decode([WrappedElement?].self, forKey: .elements)
        self.init(name: name, contents: elements)
    }
}

extension Column: @unchecked Sendable where WrappedElement: Sendable {}

/// A column's identifier: its name and element type.
public struct ColumnID<T>: Sendable {
    /// The name of the column the identifier refers to.
    public var name: String

    /// The element type of the column this identifier names.
    public var type: any Any.Type {
        T.self
    }

    /// Creates an identifier from a column name and its element type.
    public init(_ name: String, _ type: T.Type) {
        self.name = name
    }
}

extension ColumnID: CustomStringConvertible {
    /// A textual description.
    public var description: String {
        "ColumnID(\(name), \(T.self))"
    }
}
