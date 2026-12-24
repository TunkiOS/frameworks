// Slices of columns: contiguous (ColumnSlice), discontiguous
// (DiscontiguousColumnSlice), and columns with missing elements filled
// with a default (FilledColumn).

import Foundation

/// A contiguous part of a column.
public struct ColumnSlice<WrappedElement>: OptionalColumnProtocol {
    /// The type of the elements the slice yields.
    public typealias Element = WrappedElement?
    /// The type of a position in the slice.
    public typealias Index = Int
    /// The type of the slice's range of positions.
    public typealias Indices = Range<ColumnSlice<WrappedElement>.Index>
    /// The iterator that walks the slice.
    public typealias Iterator = IndexingIterator<ColumnSlice<WrappedElement>>
    /// The type of a contiguous piece of the slice.
    public typealias SubSequence = ColumnSlice<WrappedElement>

    @usableFromInline
    internal var slice: Slice<Column<WrappedElement>>

    /// The name of the slice.
    public var name: String {
        get {
            slice.base.name
        }
        set {
            var base = slice.base
            base.name = newValue
            slice = Slice(base: base, bounds: slice.startIndex ..< slice.endIndex)
        }
    }

    /// The type of the values the slice holds, ignoring that any may be missing.
    public var wrappedElementType: any Any.Type {
        WrappedElement.self
    }

    /// An empty column of the same element type, used to build further columns of that type.
    public var prototype: any AnyColumnPrototype {
        _ColumnPrototype<WrappedElement>(name: name)
    }

    @usableFromInline
    internal init(_ slice: Slice<Column<WrappedElement>>) {
        self.slice = slice
    }

    @usableFromInline
    internal init(base: Column<WrappedElement>, bounds: Range<Int>) {
        slice = Slice(base: base, bounds: bounds)
    }

    /// Creates a slice covering the whole column.
    public init(_ column: Column<WrappedElement>) {
        self.init(base: column, bounds: 0 ..< column.count)
    }

    /// Transforms every element into a new column; the closure may return nil for a missing result.
    public func map<T>(_ transform: (Element) throws -> T?) rethrows -> Column<T> {
        try Column<T>(name: name, contents: slice.map(transform))
    }

    /// The elements for which the closure returns true, as a discontiguous slice.
    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> DiscontiguousColumnSlice<WrappedElement> {
        var included: [Int] = []
        for i in slice.indices where try isIncluded(slice[i]) { included.append(i) }
        return DiscontiguousColumnSlice(column: slice.base, set: _RangeSet(sortedIndices: included))
    }

    /// This slice with its element type erased.
    public func eraseToAnyColumn() -> AnyColumnSlice {
        AnyColumnSlice(column: slice.base.eraseToAnyColumn(), set: _RangeSet(slice.startIndex ..< slice.endIndex))
    }
}

extension ColumnSlice: @unchecked Sendable where WrappedElement: Sendable {}

extension ColumnSlice: RandomAccessCollection, MutableCollection {
    /// The position of the first element.
    public var startIndex: Int {
        slice.startIndex
    }

    /// The position one past the last element.
    public var endIndex: Int {
        slice.endIndex
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(after i: Int) -> Int {
        slice.index(after: i)
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(before i: Int) -> Int {
        slice.index(before: i)
    }

    /// The number of elements, missing ones included.
    public var count: Int {
        slice.count
    }

    /// The number of elements that are missing (nil).
    public var missingCount: Int {
        indices.filter { slice.base.isNil(at: $0) }.count
    }

    /// The element at a position in the slice.
    public subscript(position: Int) -> Element {
        get {
            slice[position]
        }
        set {
            slice[position] = newValue
        }
    }

    /// Whether the element at a position is missing.
    public func isNil(at index: Int) -> Bool {
        slice.base.isNil(at: index)
    }

    /// The part of the slice covered by a range of positions.
    public subscript(range: Range<Int>) -> ColumnSlice<WrappedElement> {
        get {
            ColumnSlice(slice[range])
        }
        set {
            slice[range] = newValue.slice
        }
    }
}

extension ColumnSlice: Equatable where WrappedElement: Equatable {
    /// Whether two values are equal.
    public static func == (lhs: ColumnSlice<WrappedElement>, rhs: ColumnSlice<WrappedElement>) -> Bool {
        lhs.name == rhs.name && lhs.elementsEqual(rhs)
    }
}

extension ColumnSlice: Hashable where WrappedElement: Hashable {
    /// Mixes the name and every element into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(count)
        for element in self { hasher.combine(element) }
    }

    /// The first occurrence of each different element, as a slice.
    public func distinct() -> DiscontiguousColumnSlice<WrappedElement> {
        DiscontiguousColumnSlice(column: slice.base, set: _RangeSet(sortedIndices: _distinctIndices(slice.base, indices: indices)))
    }
}

/// Parts of a column that are not next to each other.
public struct DiscontiguousColumnSlice<WrappedElement>: OptionalColumnProtocol {
    /// The type of the elements the slice yields.
    public typealias Element = WrappedElement?
    /// The type of a position in the slice.
    public typealias Index = Int
    /// The type of the slice's range of positions.
    public typealias Indices = DefaultIndices<DiscontiguousColumnSlice<WrappedElement>>
    /// The iterator that walks the slice.
    public typealias Iterator = IndexingIterator<DiscontiguousColumnSlice<WrappedElement>>
    /// The type of a contiguous piece of the slice.
    public typealias SubSequence = DiscontiguousColumnSlice<WrappedElement>

    internal var _column: Column<WrappedElement>
    internal var _set: _RangeSet

    internal init(column: Column<WrappedElement>, set: _RangeSet) {
        _column = column
        _set = set
    }

    /// The name of the slice.
    public var name: String {
        get { _column.name }
        set { _column.name = newValue }
    }

    /// The type of the values the slice holds, ignoring that any may be missing.
    public var wrappedElementType: any Any.Type {
        WrappedElement.self
    }

    /// An empty column of the same element type, used to build further columns of that type.
    public var prototype: any AnyColumnPrototype {
        _ColumnPrototype<WrappedElement>(name: name)
    }

    /// Creates a slice covering the whole column.
    public init(_ column: Column<WrappedElement>) {
        self.init(column: column, set: _RangeSet(0 ..< column.count))
    }

    /// Creates a slice from several ranges of a column.
    public init(column: Column<WrappedElement>, ranges: [Range<Int>]) {
        self.init(column: column, set: _RangeSet(ranges: ranges))
    }

    /// Transforms every element into a new column; the closure may return nil for a missing result.
    public func map<T>(_ transform: (Element) throws -> T?) rethrows -> Column<T> {
        var result = Column<T>(name: name, capacity: count)
        for element in self { result.append(try transform(element)) }
        return result
    }

    /// The elements for which the closure returns true, as a discontiguous slice.
    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> DiscontiguousColumnSlice<WrappedElement> {
        var included: [Int] = []
        for i in _set.indices where try isIncluded(_column[i]) { included.append(i) }
        return DiscontiguousColumnSlice(column: _column, set: _RangeSet(sortedIndices: included))
    }

    /// This slice with its element type erased.
    public func eraseToAnyColumn() -> AnyColumnSlice {
        AnyColumnSlice(column: _column.eraseToAnyColumn(), set: _set)
    }
}

extension DiscontiguousColumnSlice: @unchecked Sendable where WrappedElement: Sendable {}

extension DiscontiguousColumnSlice: BidirectionalCollection, MutableCollection {
    /// The position of the first element.
    public var startIndex: Int {
        _set.lowerBound
    }

    /// The position one past the last element.
    public var endIndex: Int {
        _set.upperBound
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(after i: Int) -> Int {
        _set.index(after: i)
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(before i: Int) -> Int {
        _set.index(before: i)
    }

    /// The number of elements, missing ones included.
    public var count: Int {
        _set.count
    }

    /// The number of elements that are missing (nil).
    public var missingCount: Int {
        _set.indices.filter { _column.isNil(at: $0) }.count
    }

    /// The element at a position in the slice.
    public subscript(position: Int) -> Element {
        get {
            _column[position]
        }
        set {
            _column[position] = newValue
        }
    }

    /// Whether the element at a position is missing.
    public func isNil(at index: Int) -> Bool {
        _column.isNil(at: index)
    }

    /// The part of the slice covered by a range of positions.
    public subscript(range: Range<Int>) -> DiscontiguousColumnSlice<WrappedElement> {
        get {
            DiscontiguousColumnSlice(column: _column, set: _set.intersection(range))
        }
        set {
            let destination = _set.intersection(range).indices
            precondition(destination.count == newValue.count, "Replacement must have the same count")
            for (i, element) in zip(destination, newValue) { _column[i] = element }
        }
    }

    /// The part of the slice covered by any kind of range expression.
    public subscript<R>(range: R) -> DiscontiguousColumnSlice<WrappedElement> where R: RangeExpression, R.Bound == Int {
        get {
            self[range.relative(to: self)]
        }
        set {
            self[range.relative(to: self)] = newValue
        }
    }

    /// The whole slice.
    public subscript(range: UnboundedRange) -> DiscontiguousColumnSlice<WrappedElement> {
        get {
            self[startIndex...]
        }
        set {
            self[startIndex...] = newValue
        }
    }
}

extension DiscontiguousColumnSlice: Equatable where WrappedElement: Equatable {
    /// Whether two values are equal.
    public static func == (lhs: DiscontiguousColumnSlice<WrappedElement>, rhs: DiscontiguousColumnSlice<WrappedElement>) -> Bool {
        lhs.name == rhs.name && lhs.elementsEqual(rhs)
    }
}

extension DiscontiguousColumnSlice: Hashable where WrappedElement: Hashable {
    /// Mixes the name and every element into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(count)
        for element in self { hasher.combine(element) }
    }

    /// The first occurrence of each different element, as a slice.
    public func distinct() -> DiscontiguousColumnSlice<WrappedElement> {
        DiscontiguousColumnSlice(column: _column, set: _RangeSet(sortedIndices: _distinctIndices(_column, indices: _set.indices)))
    }
}

extension OptionalColumnProtocol {
    /// The column with every missing element read as a default value.
    public func filled(with value: WrappedElement) -> FilledColumn<Self> {
        FilledColumn(base: self, defaultValue: value)
    }
}

/// A column whose missing elements read as a default value.
public struct FilledColumn<Base>: ColumnProtocol where Base: OptionalColumnProtocol {
    /// The type of the elements the filled column yields.
    public typealias Element = Base.WrappedElement
    /// The type of the values the base column holds.
    public typealias WrappedElement = Base.WrappedElement
    /// The type of a position in the filled column.
    public typealias Index = Base.Index
    /// The type of the filled column's range of positions.
    public typealias Indices = DefaultIndices<FilledColumn<Base>>
    /// The iterator that walks the filled column.
    public typealias Iterator = IndexingIterator<FilledColumn<Base>>
    /// The type of a contiguous piece of the filled column.
    public typealias SubSequence = Slice<FilledColumn<Base>>

    @usableFromInline
    internal var base: Base
    @usableFromInline
    internal let defaultValue: Base.WrappedElement

    internal init(base: Base, defaultValue: Base.WrappedElement) {
        self.base = base
        self.defaultValue = defaultValue
    }

    /// The name of the filled column.
    public var name: String {
        get { base.name }
        set { base.name = newValue }
    }

    /// The position of the first element.
    public var startIndex: Base.Index {
        base.startIndex
    }

    /// The position one past the last element.
    public var endIndex: Base.Index {
        base.endIndex
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(after i: Base.Index) -> Base.Index {
        base.index(after: i)
    }

    /// Gives the position next to, or a given distance from, another.
    public func index(before i: Base.Index) -> Base.Index {
        base.index(before: i)
    }

    /// The element at a position in the filled column.
    public subscript(position: Base.Index) -> Base.WrappedElement {
        base[position] ?? defaultValue
    }
}

extension FilledColumn: @unchecked Sendable where Base: Sendable, Base.WrappedElement: Sendable {}
