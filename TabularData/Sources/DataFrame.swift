// DataFrame: columns of equal length, by name, with rows.

import Foundation

/// A table of named, typed columns of equal length.
@dynamicMemberLookup
public struct DataFrame: DataFrameProtocol {
    /// The type the frame's columns are viewed as.
    public typealias ColumnType = AnyColumn

    internal var _columns: [AnyColumn]
    /// Alias names of columns, each to the names it stands for.
    internal var _aliases: [String: [String]]

    /// The columns of the frame, type-erased, in order.
    public var columns: [AnyColumn] {
        _columns
    }

    internal var _rowCount: Int {
        _columns.first?.count ?? 0
    }

    /// The rows of the frame, as a collection.
    public var rows: Rows {
        get {
            Rows(base: self, subranges: _RangeSet(0 ..< _rowCount))
        }
        set {
            self = newValue.base
        }
    }

    /// The number of rows and columns, as a pair.
    public var shape: (rows: Int, columns: Int) {
        (_rowCount, _columns.count)
    }

    /// The data frame the slice looks into.
    public var base: DataFrame {
        self
    }

    /// Creates a frame with no columns.
    public init() {
        _columns = []
        _aliases = [:]
    }

    /// Creates a frame from columns; they must have equal lengths and different names.
    public init<S>(columns: S) where S: Sequence, S.Element == AnyColumn {
        self.init()
        for column in columns { append(column: column) }
    }

    /// Creates a frame holding a copy of the rows and columns of a slice.
    public init(_ other: Slice) {
        self = other._base._gathering(other._set.indices)
    }

    internal init(_columns columns: [AnyColumn]) {
        _columns = columns
        _aliases = [:]
    }

    /// A frame of the base's rows at the indices given, all rows nil where an index is.
    internal func _gathering(_ indices: [Int?]) -> DataFrame {
        DataFrame(_columns: _columns.map { $0._gathering(indices) })
    }

    internal func _gathering(_ indices: [Int]) -> DataFrame {
        DataFrame(_columns: _columns.map { $0._gathering(indices) })
    }

    /// The position of the column with a name, or nil if there is none.
    public func indexOfColumn(_ columnName: String) -> Int? {
        if let index = _columns.firstIndex(where: { $0.name == columnName }) { return index }
        if let names = _aliases[columnName] {
            for name in names {
                if let index = _columns.firstIndex(where: { $0.name == name }) { return index }
            }
        }
        return nil
    }

    internal func _requireColumn(_ name: String) -> Int {
        guard let index = indexOfColumn(name) else {
            fatalError("There is no column named '\(name)' in the DataFrame.")
        }
        return index
    }

    /// Whether the frame has a column with a name (and, when given, a type).
    public func containsColumn<T>(_ id: ColumnID<T>) -> Bool {
        guard let index = indexOfColumn(id.name) else { return false }
        return columns[index].wrappedElementType == T.self
    }

    /// Whether the frame has a column with a name (and, when given, a type).
    public func containsColumn<T>(_ name: String, _ type: T.Type) -> Bool {
        guard let index = indexOfColumn(name) else { return false }
        return columns[index].wrappedElementType == T.self
    }

    /// Whether the frame has a column with a name (and, when given, a type).
    public func containsColumn(_ name: String) -> Bool {
        indexOfColumn(name) != nil
    }

    /// The names of the columns an alias refers to.
    public func columnNames(forAlias alias: String) -> [String] {
        _aliases[alias] ?? []
    }

    /// Makes a second name refer to an existing column.
    public mutating func addAlias(_ alias: String, forColumn columnName: String) {
        precondition(indexOfColumn(columnName) != nil, "There is no column named '\(columnName)' in the DataFrame.")
        var names = _aliases[alias] ?? []
        if !names.contains(columnName) { names.append(columnName) }
        _aliases[alias] = names
    }

    /// Removes an alias, leaving the column it named.
    public mutating func removeAlias(_ alias: String) {
        _aliases[alias] = nil
    }

    /// Adds a typed column to the end of the frame.
    public mutating func append<T>(column: Column<T>) {
        append(column: column.eraseToAnyColumn())
    }

    /// Adds a column to the end of the frame.
    public mutating func append(column: AnyColumn) {
        insert(column: column, at: _columns.count)
    }

    /// Inserts a column at a position.
    public mutating func insert<T>(column: Column<T>, at index: Int) {
        insert(column: column.eraseToAnyColumn(), at: index)
    }

    /// Inserts a column at a position.
    public mutating func insert(column: AnyColumn, at index: Int) {
        precondition(!_columns.contains { $0.name == column.name }, "DataFrame already has a column named '\(column.name)'.")
        precondition(_columns.isEmpty || column.count == _rowCount,
                     "Can't add column '\(column.name)' with \(column.count) rows to a DataFrame with \(_rowCount) rows.")
        _columns.insert(column, at: index)
    }

    /// Removes a column and returns it.
    @discardableResult
    public mutating func removeColumn<T>(_ id: ColumnID<T>) -> Column<T> {
        removeColumn(id.name).assumingType(T.self)
    }

    /// Removes a column and returns it.
    @discardableResult
    public mutating func removeColumn(_ name: String) -> AnyColumn {
        let index = _requireColumn(name)
        let removed = _columns.remove(at: index)
        for (alias, names) in _aliases {
            let remaining = names.filter { $0 != removed.name }
            _aliases[alias] = remaining.isEmpty ? nil : remaining
        }
        return removed
    }

    /// Gives a column a new name.
    public mutating func renameColumn(_ name: String, to newName: String) {
        let index = _requireColumn(name)
        let oldName = _columns[index].name
        _columns[index].name = newName
        for (alias, names) in _aliases {
            _aliases[alias] = names.map { $0 == oldName ? newName : $0 }
        }
    }

    /// Replaces a column with a new one, keeping its position.
    public mutating func replaceColumn(_ name: String, with newColumn: AnyColumn) {
        let index = _requireColumn(name)
        precondition(newColumn.count == _rowCount,
                     "Can't replace column '\(name)' with a column of \(newColumn.count) rows in a DataFrame with \(_rowCount) rows.")
        _columns[index] = newColumn
    }

    /// Replaces a column with a new one, keeping its position.
    public mutating func replaceColumn<T>(_ id: ColumnID<T>, with newColumn: AnyColumn) {
        replaceColumn(id.name, with: newColumn)
    }

    /// Replaces a column with a new one, keeping its position.
    public mutating func replaceColumn<T>(_ name: String, with newColumn: Column<T>) {
        replaceColumn(name, with: newColumn.eraseToAnyColumn())
    }

    /// Replaces a column with a new one, keeping its position.
    public mutating func replaceColumn<T, U>(_ id: ColumnID<T>, with newColumn: Column<U>) {
        replaceColumn(id.name, with: newColumn.eraseToAnyColumn())
    }

    /// Replaces the elements of a column with the closure's results, in place.
    public mutating func transformColumn<From, To>(_ id: ColumnID<From>, _ transform: (From?) throws -> To?) rethrows {
        try transformColumn(id.name, transform)
    }

    /// Replaces the elements of a column with the closure's results, in place.
    public mutating func transformColumn<From, To>(_ id: ColumnID<From>, _ transform: (From) throws -> To?) rethrows {
        try transformColumn(id.name, transform)
    }

    /// Replaces the elements of a column with the closure's results, in place.
    public mutating func transformColumn<From, To>(_ name: String, _ transform: (From?) throws -> To?) rethrows {
        let index = _requireColumn(name)
        let column = _columns[index].assumingType(From.self)
        _columns[index] = try column.map(transform).eraseToAnyColumn()
    }

    /// Replaces the elements of a column with the closure's results, in place.
    public mutating func transformColumn<From, To>(_ name: String, _ transform: (From) throws -> To?) rethrows {
        let index = _requireColumn(name)
        let column = _columns[index].assumingType(From.self)
        _columns[index] = try column.map { try $0.flatMap(transform) }.eraseToAnyColumn()
    }

    /// Adds a row to the end of the frame.
    public mutating func append(row: Row) {
        precondition(row.count == _columns.count, "Can't append row of size \(row.count). Expected size to be \(_columns.count).")
        for i in _columns.indices { _columns[i].append(row[i]) }
    }

    /// Adds a row given by one value per column.
    public mutating func append(row: Any?...) {
        precondition(row.count == _columns.count, "Can't append row of size \(row.count). Expected size to be \(_columns.count).")
        for i in _columns.indices { _columns[i].append(row[i]) }
    }

    /// Adds a row given as values keyed by column name; columns not mentioned get a missing value.
    public mutating func append(valuesByColumn dictionary: [String: Any?]) {
        precondition(dictionary.count == _columns.count, "Can't append row of size \(dictionary.count). Expected size to be \(_columns.count).")
        for name in dictionary.keys {
            precondition(indexOfColumn(name) != nil, "There is no column named '\(name)' in the DataFrame.")
        }
        for i in _columns.indices {
            _columns[i].append(dictionary[_columns[i].name] ?? nil)
        }
    }

    /// Adds a row with every value missing.
    public mutating func appendEmptyRow() {
        for i in _columns.indices { _columns[i].append(nil) }
    }

    /// Inserts a row at an index.
    public mutating func insert(row: Row, at index: Int) {
        precondition(row.count == _columns.count, "Can't insert row of size \(row.count). Expected size to be \(_columns.count).")
        for i in _columns.indices { _columns[i]._insert(row[i], at: index) }
    }

    /// Removes the row at an index.
    public mutating func removeRow(at index: Int) {
        for i in _columns.indices { _columns[i].remove(at: index) }
    }

    /// The first rows, as a slice.
    public func prefix(_ maxLength: Int) -> Slice {
        Slice(base: self, ranges: _RangeSet(0 ..< Swift.min(Swift.max(maxLength, 0), _rowCount)))
    }

    /// The last rows, as a slice.
    public func suffix(_ maxLength: Int) -> Slice {
        Slice(base: self, ranges: _RangeSet(Swift.max(_rowCount - Swift.max(maxLength, 0), 0) ..< _rowCount))
    }

    /// Adds the rows of another frame to the end.
    public mutating func append(rowsOf other: DataFrame) {
        _appendRows(other, indices: nil)
    }

    /// Adds the rows of another frame to the end.
    public mutating func append(_ other: DataFrame) {
        _appendRows(other, indices: nil)
    }

    /// Adds the rows of a slice to the end.
    public mutating func append(_ other: Slice) {
        _appendRows(other._base, indices: other._set.indices)
    }

    /// Appends rows of another frame, matching columns by name; columns the
    /// other frame lacks get nils.
    private mutating func _appendRows(_ other: DataFrame, indices: [Int]?) {
        if _columns.isEmpty {
            self = indices.map { other._gathering($0) } ?? other
            return
        }
        let added = indices?.count ?? other._rowCount
        for i in _columns.indices {
            if let j = other.indexOfColumn(_columns[i].name) {
                _columns[i]._box.append(contentsOf: other._columns[j]._box, indices: indices)
            } else {
                for _ in 0 ..< added { _columns[i].append(nil) }
            }
        }
    }

    /// The rows for which the closure, given the value in one column, returns true.
    public func filter<T>(on columnName: String, _ type: T.Type, _ isIncluded: (T?) throws -> Bool) rethrows -> Slice {
        let column = self[columnName, T.self]
        var included: [Int] = []
        for i in 0 ..< column.count where try isIncluded(column[i]) { included.append(i) }
        return Slice(base: self, ranges: _RangeSet(sortedIndices: included))
    }

    /// The rows for which the closure, given the value in one column, returns true.
    public func filter<T>(on columnID: ColumnID<T>, _ isIncluded: (T?) throws -> Bool) rethrows -> Slice {
        try filter(on: columnID.name, T.self, isIncluded)
    }

    /// The rows for which the closure returns true.
    public func filter(_ isIncluded: (Row) throws -> Bool) rethrows -> Slice {
        var included: [Int] = []
        for i in 0 ..< _rowCount where try isIncluded(Row(base: self, index: i)) { included.append(i) }
        return Slice(base: self, ranges: _RangeSet(sortedIndices: included))
    }

    /// A new frame with only the named columns.
    public func selecting<S>(columnNames: S) -> DataFrame where S: Sequence, S.Element == String {
        var frame = DataFrame(_columns: columnNames.map { _columns[_requireColumn($0)] })
        frame._aliases = _aliases.compactMapValues { names in
            let kept = names.filter { name in frame._columns.contains { $0.name == name } }
            return kept.isEmpty ? nil : kept
        }
        return frame
    }

    /// A new frame with only the named columns.
    public func selecting(columnNames: String...) -> DataFrame {
        selecting(columnNames: columnNames)
    }
}

extension DataFrame {
    /// The column with a name, through member syntax.
    public subscript(dynamicMember columnName: String) -> AnyColumn {
        get { self[columnName] }
        set { self[columnName] = newValue }
    }

    /// The column with a name.
    public subscript(columnName: String) -> AnyColumn {
        get {
            _columns[_requireColumn(columnName)]
        }
        set {
            if indexOfColumn(columnName) != nil {
                replaceColumn(columnName, with: newValue)
            } else {
                var column = newValue
                column.name = columnName
                append(column: column)
            }
        }
    }

    /// The values of the column with a name, as an array of optionals of the given type.
    @_disfavoredOverload
    public subscript<T>(columnName: String, type: T.Type = T.self) -> [T?] {
        get {
            Array(self[column: _requireColumn(columnName), T.self])
        }
        set {
            if indexOfColumn(columnName) != nil {
                replaceColumn(columnName, with: Column(name: columnName, contents: newValue).eraseToAnyColumn())
            } else {
                append(column: Column(name: columnName, contents: newValue))
            }
        }
    }

    /// The column with a name, as a column of the given type.
    public subscript<T>(columnName: String, type: T.Type) -> Column<T> {
        get {
            _columns[_requireColumn(columnName)].assumingType(T.self)
        }
        set {
            if indexOfColumn(columnName) != nil {
                replaceColumn(columnName, with: newValue.eraseToAnyColumn())
            } else {
                var column = newValue
                column.name = columnName
                append(column: column)
            }
        }
    }

    /// The column an identifier names, as a column of its type.
    public subscript<T>(id: ColumnID<T>) -> Column<T> {
        get {
            self[id.name, T.self]
        }
        set {
            self[id.name, T.self] = newValue
        }
    }

    /// A frame with only the columns that have the given names.
    public subscript<S>(columnNames: S) -> DataFrame where S: Sequence, S.Element == String {
        selecting(columnNames: columnNames)
    }

    /// The column at a position.
    public subscript(column index: Int) -> AnyColumn {
        get {
            _columns[index]
        }
        set {
            precondition(newValue.count == _rowCount || _columns.count == 1,
                         "Can't replace a column of \(_rowCount) rows with one of \(newValue.count) rows.")
            _columns[index] = newValue
        }
    }

    /// The column at a position, as a column of the given type.
    public subscript<T>(column index: Int, type: T.Type) -> Column<T> {
        get {
            _columns[index].assumingType(T.self)
        }
        set {
            self[column: index] = newValue.eraseToAnyColumn()
        }
    }

    /// The row at an index.
    public subscript(row index: Int) -> Row {
        get {
            precondition(index >= 0 && index < _rowCount, "Row index out of range")
            return Row(base: self, index: index)
        }
        set {
            _setRow(index, from: newValue)
        }
    }

    /// The elements whose flag in the mask is true.
    public subscript<C>(mask: C) -> Slice where C: Collection, C.Element == Bool {
        precondition(mask.count == _rowCount, "Length mismatch. mask: \(mask.count)    rows: \(_rowCount)")
        var included: [Int] = []
        for (i, isIncluded) in mask.enumerated() where isIncluded && i < _rowCount { included.append(i) }
        return Slice(base: self, ranges: _RangeSet(sortedIndices: included))
    }

    /// Writes a row's values, by position, into a row of this frame.
    internal mutating func _setRow(_ index: Int, from row: Row) {
        precondition(row.count == _columns.count, "Can't set a row of size \(row.count) in a DataFrame with \(_columns.count) columns.")
        for i in _columns.indices { _columns[i][index] = row[i] }
    }
}

extension DataFrame: Hashable {
    /// Whether two values are equal.
    public static func == (lhs: DataFrame, rhs: DataFrame) -> Bool {
        lhs._columns == rhs._columns
    }

    /// Mixes the columns and their elements into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_columns)
    }
}

extension DataFrame: ExpressibleByDictionaryLiteral {
    /// The key of a dictionary literal: a column name.
    public typealias Key = String
    /// The value of a dictionary literal: the column's elements.
    public typealias Value = [Any?]

    /// Columns of the type all their values have, or of Any if they differ.
    public init(dictionaryLiteral elements: (String, [Any?])...) {
        self.init()
        for (name, values) in elements {
            append(column: _makeColumn(name: name, values: values))
        }
    }
}

/// A column of the values given, of the type they all have (Any if they
/// differ or are all nil).
internal func _makeColumn(name: String, values: [Any?]) -> AnyColumn {
    var elementType: (any Any.Type)?
    for case let value? in values where !_isNilValue(value) {
        let valueType = type(of: value)
        if elementType == nil {
            elementType = valueType
        } else if elementType! != valueType {
            elementType = nil
            return Column<Any>(name: name, contents: values.map { $0.flatMap { _isNilValue($0) ? nil : $0 } }).eraseToAnyColumn()
        }
    }
    func make<T>(_ type: T.Type) -> AnyColumn {
        Column<T>(name: name, contents: values.map { _cast($0, to: T.self, column: name) }).eraseToAnyColumn()
    }
    guard let elementType else {
        return Column<Any>(name: name, contents: values.map { _ in nil as Any? }).eraseToAnyColumn()
    }
    return _openExistential(elementType, do: make)
}

extension DataFrame {
    /// A view of a data frame's rows.
    @dynamicMemberLookup
    public struct Slice: DataFrameProtocol {
        /// The type the frame's columns are viewed as.
        public typealias ColumnType = AnyColumnSlice

        internal var _base: DataFrame
        internal var _set: _RangeSet

        internal init(base: DataFrame, ranges: _RangeSet) {
            _base = base
            _set = ranges
        }

        /// The data frame the slice looks into.
        public var base: DataFrame {
            _base
        }

        /// The rows of the frame, as a collection.
        public var rows: Rows {
            get {
                Rows(base: _base, subranges: _set)
            }
            set {
                _base = newValue.base
                _set = newValue.subranges
            }
        }

        /// The columns of the frame, type-erased, in order.
        public var columns: [AnyColumnSlice] {
            _base._columns.map { AnyColumnSlice(column: $0, set: _set) }
        }

        /// The number of rows and columns, as a pair.
        public var shape: (rows: Int, columns: Int) {
            (_set.count, _base._columns.count)
        }
    }

    /// A data frame's rows.
    public struct Rows: BidirectionalCollection, MutableCollection {
        /// The type of the elements the rows yields.
        public typealias Element = Row
        /// The type of a position in the rows.
        public typealias Index = Int
        /// The type of the rows's range of positions.
        public typealias Indices = DefaultIndices<Rows>
        /// The iterator that walks the rows.
        public typealias Iterator = IndexingIterator<Rows>
        /// The type of a contiguous piece of the rows.
        public typealias SubSequence = Rows

        internal var base: DataFrame
        internal var subranges: _RangeSet

        internal init(base: DataFrame, subranges: _RangeSet) {
            self.base = base
            self.subranges = subranges
        }

        /// The position of the first element.
        public var startIndex: Int {
            subranges.lowerBound
        }

        /// The position one past the last element.
        public var endIndex: Int {
            subranges.upperBound
        }

        /// The number of rows.
        public var count: Int {
            subranges.count
        }

        /// The position of the neighboring row.
        public func index(after i: Int) -> Int {
            subranges.index(after: i)
        }

        /// The position of the neighboring row.
        public func index(before i: Int) -> Int {
            subranges.index(before: i)
        }

        /// The element at a position in the rows.
        public subscript(position: Int) -> Row {
            get {
                Row(base: base, index: position)
            }
            set {
                base._setRow(position, from: newValue)
            }
        }

        /// Setting a range of rows replaces these rows (their frame and
        /// indices) with the new ones, as Apple's TabularData does.
        public subscript(bounds: Range<Int>) -> Rows {
            get {
                Rows(base: base, subranges: subranges.intersection(bounds))
            }
            set {
                self = newValue
            }
        }
    }

    /// A row of a data frame.
    public struct Row {
        internal var _base: DataFrame
        /// The position of the row in its frame.
        public let index: Int

        internal init(base: DataFrame, index: Int) {
            _base = base
            self.index = index
        }

        /// The data frame the slice looks into.
        public var base: DataFrame {
            _base
        }

        /// The element at a position in the row.
        public subscript<T>(position: Int, type: T.Type) -> T? {
            get {
                _base._columns[position].assumingType(T.self)[index]
            }
            set {
                _base._columns[position][index] = newValue
            }
        }

        /// The value in the column with a name, as the given type, or nil if missing or of another type.
        public subscript<T>(columnName: String, type: T.Type) -> T? {
            get {
                self[_base._requireColumn(columnName), T.self]
            }
            set {
                self[_base._requireColumn(columnName), T.self] = newValue
            }
        }

        /// The value in the column with a name.
        public subscript(columnName: String) -> Any? {
            get {
                self[_base._requireColumn(columnName)]
            }
            set {
                self[_base._requireColumn(columnName)] = newValue
            }
        }

        /// The value in the column an identifier names.
        public subscript<T>(columnID: ColumnID<T>) -> T? {
            get {
                self[columnID.name, T.self]
            }
            set {
                self[columnID.name, T.self] = newValue
            }
        }
    }
}

extension DataFrame.Row: RandomAccessCollection, MutableCollection {
    /// The type of the elements the row yields.
    public typealias Element = Any?
    /// The type of a position in the row.
    public typealias Index = Int
    /// The type of the row's range of positions.
    public typealias Indices = Range<Int>
    /// The iterator that walks the row.
    public typealias Iterator = IndexingIterator<DataFrame.Row>
    /// The type of a contiguous piece of the row.
    public typealias SubSequence = Slice<DataFrame.Row>

    /// The position of the first element.
    public var startIndex: Int {
        0
    }

    /// The position one past the last element.
    public var endIndex: Int {
        _base._columns.count
    }

    /// The position of the neighboring row.
    public func index(after i: Int) -> Int {
        i + 1
    }

    /// The position of the neighboring row.
    public func index(before i: Int) -> Int {
        i - 1
    }

    /// The number of rows.
    public var count: Int {
        _base._columns.count
    }

    /// The element at a position in the row.
    public subscript(position: Int) -> Any? {
        get {
            _base._columns[position][index]
        }
        set {
            _base._columns[position][index] = newValue
        }
    }

    /// The part of the row covered by a range of positions.
    public subscript(bounds: Range<Int>) -> Slice<DataFrame.Row> {
        get {
            Slice(base: self, bounds: bounds)
        }
        set {
            for i in bounds { self[i] = newValue[i] }
        }
    }
}

extension DataFrame.Row: Hashable {
    /// Compares each element of the column with a value, giving whether it is equal to it, one flag per element.
    public static func == (lhs: DataFrame.Row, rhs: DataFrame.Row) -> Bool {
        lhs.count == rhs.count && zip(lhs, rhs).allSatisfy { _valuesEqual($0, $1) }
    }

    /// Mixes the columns and their elements into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(count)
        for value in self { _hashValue(value, into: &hasher) }
    }
}

extension DataFrame.Slice {
    /// The column with a name, through member syntax.
    public subscript(dynamicMember columnName: String) -> AnyColumnSlice {
        self[columnName]
    }

    /// The column of the slice with a name.
    public subscript(columnName: String) -> AnyColumnSlice {
        AnyColumnSlice(column: _base[columnName], set: _set)
    }

    /// The column of the slice with a name, as the given type.
    public subscript<T>(columnName: String, type: T.Type) -> DiscontiguousColumnSlice<T> {
        DiscontiguousColumnSlice(column: _base[columnName, T.self], set: _set)
    }

    /// The column of the slice an identifier names.
    public subscript<T>(columnID: ColumnID<T>) -> DiscontiguousColumnSlice<T> {
        self[columnID.name, T.self]
    }

    /// The column at a position, as a column of the given type.
    public subscript<T>(column index: Int, type: T.Type) -> DiscontiguousColumnSlice<T> {
        DiscontiguousColumnSlice(column: _base[column: index, T.self], set: _set)
    }

    /// A slice with only the columns that have the given names.
    public subscript<S>(columnNames: S) -> DataFrame.Slice where S: Sequence, S.Element == String {
        selecting(columnNames: columnNames)
    }

    /// The rows for which the closure, given the value in one column, returns true.
    public func filter<T>(on columnName: String, _ type: T.Type, _ isIncluded: (T?) throws -> Bool) rethrows -> DataFrame.Slice {
        let column = _base[columnName, T.self]
        var included: [Int] = []
        for i in _set.indices where try isIncluded(column[i]) { included.append(i) }
        return DataFrame.Slice(base: _base, ranges: _RangeSet(sortedIndices: included))
    }

    /// The rows for which the closure, given the value in one column, returns true.
    public func filter<T>(on columnID: ColumnID<T>, _ isIncluded: (T?) throws -> Bool) rethrows -> DataFrame.Slice {
        try filter(on: columnID.name, T.self, isIncluded)
    }

    /// The first rows, as a slice.
    public func prefix(_ length: Int) -> DataFrame.Slice {
        DataFrame.Slice(base: _base, ranges: _set.prefix(length))
    }

    /// The rows up to and including the one at an offset in the slice.
    public func prefix(through position: Int) -> DataFrame.Slice {
        prefix(position + 1)
    }

    /// The rows before the one at an offset in the slice.
    public func prefix(upTo position: Int) -> DataFrame.Slice {
        prefix(position)
    }

    /// The last rows, as a slice.
    public func suffix(_ length: Int) -> DataFrame.Slice {
        DataFrame.Slice(base: _base, ranges: _set.suffix(length))
    }

    /// The rows from a base frame's row index on.
    public func suffix(from position: Int) -> DataFrame.Slice {
        DataFrame.Slice(base: _base, ranges: _set.intersection(position ..< Int.max))
    }

    /// A new frame with only the named columns.
    public func selecting<S>(columnNames: S) -> DataFrame.Slice where S: Sequence, S.Element == String {
        DataFrame.Slice(base: _base.selecting(columnNames: columnNames), ranges: _set)
    }

    /// A new frame with only the named columns.
    public func selecting(columnNames: String...) -> DataFrame.Slice {
        selecting(columnNames: columnNames)
    }
}

extension DataFrame.Slice: Hashable {
    /// Compares each element of the column with a value, giving whether it is equal to it, one flag per element.
    public static func == (lhs: DataFrame.Slice, rhs: DataFrame.Slice) -> Bool {
        DataFrame(lhs) == DataFrame(rhs)
    }

    /// Mixes the columns and their elements into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(DataFrame(self))
    }
}
