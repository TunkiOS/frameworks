// Statistics of columns: minimums and maximums, sums, means, standard
// deviations, numeric and categorical summaries, and a frame's summary.

import Foundation

// MARK: - Helpers over (index, element) pairs

internal func _minimum<S: Sequence, T: Comparable>(_ pairs: S, maximum: Bool) -> (index: Int, value: T)?
where S.Element == (Int, T?) {
    var best: (index: Int, value: T)?
    for (index, element) in pairs {
        guard let element else { continue }
        if let current = best {
            if maximum ? element > current.value : element < current.value { best = (index, element) }
        } else {
            best = (index, element)
        }
    }
    return best
}

internal func _sum<S: Sequence, T: AdditiveArithmetic>(_ elements: S) -> T where S.Element == T? {
    var total = T.zero
    for case let element? in elements { total += element }
    return total
}

internal func _mean<T: FloatingPoint>(_ values: [T]) -> T? {
    guard !values.isEmpty else { return nil }
    return values.reduce(T.zero, +) / T(values.count)
}

/// The standard deviation, nil when there are no more values than degrees of freedom removed.
internal func _standardDeviation<T: FloatingPoint>(_ values: [T], deltaDegreesOfFreedom: Int) -> T? {
    guard values.count > deltaDegreesOfFreedom, let mean = _mean(values) else { return nil }
    let squares = values.reduce(T.zero) { $0 + ($1 - mean) * ($1 - mean) }
    return (squares / T(values.count - deltaDegreesOfFreedom)).squareRoot()
}

/// The quantile of sorted values, interpolating linearly between neighbors.
internal func _quantile<T: BinaryFloatingPoint>(_ sorted: [T], _ quantile: T) -> T {
    guard !sorted.isEmpty else { return .nan }
    let position = quantile * T(sorted.count - 1)
    let lower = Int(position.rounded(.down))
    let upper = Swift.min(lower + 1, sorted.count - 1)
    let fraction = position - T(lower)
    if fraction == 0 { return sorted[Swift.max(lower, 0)] }
    return sorted[lower] + (sorted[upper] - sorted[lower]) * fraction
}

internal func _numericSummary<T: BinaryFloatingPoint>(_ values: [T], noneCount: Int) -> NumericSummary<T> {
    guard !values.isEmpty else {
        var summary = NumericSummary<T>()
        summary.noneCount = noneCount
        return summary
    }
    let sorted = values.sorted()
    return NumericSummary(
        someCount: values.count, noneCount: noneCount,
        mean: _mean(values)!, standardDeviation: _standardDeviation(values, deltaDegreesOfFreedom: 1) ?? .nan,
        min: sorted.first!, max: sorted.last!,
        median: _quantile(sorted, 0.5), firstQuartile: _quantile(sorted, 0.25), thirdQuartile: _quantile(sorted, 0.75))
}

internal func _categoricalSummary<S: Sequence, T: Hashable>(_ elements: S) -> CategoricalSummary<T> where S.Element == T? {
    var counts: [T: Int] = [:]
    var order: [T] = []
    var someCount = 0, noneCount = 0
    for element in elements {
        guard let element else {
            noneCount += 1
            continue
        }
        someCount += 1
        if let count = counts[element] {
            counts[element] = count + 1
        } else {
            counts[element] = 1
            order.append(element)
        }
    }
    let highest = counts.values.max() ?? 0
    return CategoricalSummary(someCount: someCount, noneCount: noneCount,
                              uniqueCount: order.count + (noneCount > 0 ? 1 : 0),
                              mode: order.filter { counts[$0] == highest })
}

// MARK: - Summaries

/// Statistics of a numeric column.
public struct NumericSummary<Element>: Hashable, CustomDebugStringConvertible where Element: BinaryFloatingPoint {
    /// The number of values present.
    public var someCount: Int
    /// The number of values missing.
    public var noneCount: Int

    /// The number of values, present and missing.
    public var totalCount: Int {
        someCount + noneCount
    }

    /// The middle value.
    public var median: Element
    /// The value a quarter of the way up the sorted values.
    public var firstQuartile: Element
    /// The value three quarters of the way up the sorted values.
    public var thirdQuartile: Element
    /// The average of the values.
    public var mean: Element
    /// The sample standard deviation of the values.
    public var standardDeviation: Element
    /// The smallest value.
    public var min: Element
    /// The largest value.
    public var max: Element

    /// Creates a summary with every count zero.
    public init() {
        self.init(someCount: 0, noneCount: 0, mean: .nan, standardDeviation: .nan, min: .nan, max: .nan,
                  median: .nan, firstQuartile: .nan, thirdQuartile: .nan)
    }

    /// Creates a summary from its statistics.
    public init(someCount: Int, noneCount: Int, mean: Element, standardDeviation: Element, min: Element, max: Element,
                median: Element, firstQuartile: Element, thirdQuartile: Element) {
        self.someCount = someCount
        self.noneCount = noneCount
        self.mean = mean
        self.standardDeviation = standardDeviation
        self.min = min
        self.max = max
        self.median = median
        self.firstQuartile = firstQuartile
        self.thirdQuartile = thirdQuartile
    }

    /// A textual description for debugging.
    public var debugDescription: String {
        """
        Numeric Summary:
          someCount: \(someCount)
          noneCount: \(noneCount)
          mean: \(mean)
          std-dev: \(standardDeviation)
          min: \(min)
          max: \(max)
          25%: \(firstQuartile)
          median: \(median)
          75%: \(thirdQuartile)
        """
    }
}

extension NumericSummary: Sendable where Element: Sendable {}

/// Statistics of a column of values that are counted rather than averaged.
public struct CategoricalSummary<Element>: Hashable, CustomDebugStringConvertible where Element: Hashable {
    /// The number of values present.
    public var someCount: Int
    /// The number of values missing.
    public var noneCount: Int

    /// The number of values, present and missing.
    public var totalCount: Int {
        someCount + noneCount
    }

    /// The number of different values.
    public var uniqueCount: Int
    /// The most frequent value.
    public var mode: [Element]

    /// Creates a summary with every count zero.
    public init() {
        self.init(someCount: 0, noneCount: 0, uniqueCount: 0, mode: [])
    }

    /// Creates a summary from its statistics.
    public init(someCount: Int, noneCount: Int, uniqueCount: Int, mode: [Element]) {
        self.someCount = someCount
        self.noneCount = noneCount
        self.uniqueCount = uniqueCount
        self.mode = mode
    }

    /// A textual description for debugging.
    public var debugDescription: String {
        """
        Summary:
          someCount: \(someCount)
          noneCount: \(noneCount)
          unique: \(uniqueCount)
          mode: \(mode)
        """
    }
}

extension CategoricalSummary: Sendable where Element: Sendable {}

/// A categorical summary whose element type is erased.
public struct AnyCategoricalSummary: Equatable {
    /// The number of values present.
    public var someCount: Int
    /// The number of values missing.
    public var noneCount: Int

    /// The number of values, present and missing.
    public var totalCount: Int {
        someCount + noneCount
    }

    /// The number of different values.
    public var uniqueCount: Int
    /// The most frequent value.
    public var mode: [Any]
    /// The type of the most frequent value.
    public var modeType: any Any.Type

    /// Erases the element type of a summary.
    public init<T>(_ summary: CategoricalSummary<T>) where T: Hashable {
        someCount = summary.someCount
        noneCount = summary.noneCount
        uniqueCount = summary.uniqueCount
        mode = summary.mode.map { $0 as Any }
        modeType = T.self
    }

    /// Creates a summary from one of any hashable elements.
    public init(_ summary: CategoricalSummary<AnyHashable>) {
        someCount = summary.someCount
        noneCount = summary.noneCount
        uniqueCount = summary.uniqueCount
        mode = summary.mode.map(\.base)
        modeType = summary.mode.first.map { type(of: $0.base) } ?? AnyHashable.self
    }

    /// Whether two values are equal.
    public static func == (lhs: AnyCategoricalSummary, rhs: AnyCategoricalSummary) -> Bool {
        lhs.someCount == rhs.someCount && lhs.noneCount == rhs.noneCount && lhs.uniqueCount == rhs.uniqueCount
            && lhs.modeType == rhs.modeType && lhs.mode.count == rhs.mode.count
            && zip(lhs.mode, rhs.mode).allSatisfy { _valuesEqual($0, $1) }
    }
}

// MARK: - Column statistics

extension Column where WrappedElement: Comparable {
    /// The smallest non-missing value, or nil.
    public func min() -> Element {
        _minimum(zip(indices, self), maximum: false)?.value
    }

    /// The largest non-missing value, or nil.
    public func max() -> Element {
        _minimum(zip(indices, self), maximum: true)?.value
    }

    /// The position of the smallest non-missing value, or nil.
    public func argmin() -> Int? {
        _minimum(zip(indices, self), maximum: false)?.index
    }

    /// The position of the largest non-missing value, or nil.
    public func argmax() -> Int? {
        _minimum(zip(indices, self), maximum: true)?.index
    }
}

extension DiscontiguousColumnSlice where WrappedElement: Comparable {
    /// The smallest non-missing value, or nil.
    public func min() -> Element {
        _minimum(zip(indices, self), maximum: false)?.value
    }

    /// The largest non-missing value, or nil.
    public func max() -> Element {
        _minimum(zip(indices, self), maximum: true)?.value
    }

    /// The position of the smallest non-missing value, or nil.
    public func argmin() -> Int? {
        _minimum(zip(indices, self), maximum: false)?.index
    }

    /// The position of the largest non-missing value, or nil.
    public func argmax() -> Int? {
        _minimum(zip(indices, self), maximum: true)?.index
    }
}

extension ColumnSlice where WrappedElement: Comparable {
    /// The smallest non-missing value, or nil.
    public func min() -> Element {
        _minimum(zip(indices, self), maximum: false)?.value
    }

    /// The largest non-missing value, or nil.
    public func max() -> Element {
        _minimum(zip(indices, self), maximum: true)?.value
    }

    /// The position of the smallest non-missing value, or nil.
    public func argmin() -> Int? {
        _minimum(zip(indices, self), maximum: false)?.index
    }

    /// The position of the largest non-missing value, or nil.
    public func argmax() -> Int? {
        _minimum(zip(indices, self), maximum: true)?.index
    }
}

extension Column where WrappedElement: AdditiveArithmetic {
    /// The sum of the non-missing values.
    public func sum() -> WrappedElement {
        _sum(self)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: AdditiveArithmetic {
    /// The sum of the non-missing values.
    public func sum() -> WrappedElement {
        _sum(self)
    }
}

extension ColumnSlice where WrappedElement: AdditiveArithmetic {
    /// The sum of the non-missing values.
    public func sum() -> WrappedElement {
        _sum(self)
    }
}

extension Column where WrappedElement: FloatingPoint {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Element {
        _mean(compactMap { $0 })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Element {
        _standardDeviation(compactMap { $0 }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: FloatingPoint {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Element {
        _mean(compactMap { $0 })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Element {
        _standardDeviation(compactMap { $0 }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension ColumnSlice where WrappedElement: FloatingPoint {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Element {
        _mean(compactMap { $0 })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Element {
        _standardDeviation(compactMap { $0 }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension Column where WrappedElement: BinaryInteger {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Double? {
        _mean(compactMap { $0.map(Double.init) })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Double? {
        _standardDeviation(compactMap { $0.map(Double.init) }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: BinaryInteger {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Double? {
        _mean(compactMap { $0.map(Double.init) })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Double? {
        _standardDeviation(compactMap { $0.map(Double.init) }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension ColumnSlice where WrappedElement: BinaryInteger {
    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Double? {
        _mean(compactMap { $0.map(Double.init) })
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Double? {
        _standardDeviation(compactMap { $0.map(Double.init) }, deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension FilledColumn where Base.WrappedElement: Comparable {
    /// The smallest non-missing value, or nil.
    public func min() -> Element? {
        self.min(by: <)
    }

    /// The largest non-missing value, or nil.
    public func max() -> Element? {
        self.max(by: <)
    }

    /// The position of the smallest non-missing value, or nil.
    public func argmin() -> Base.Index? {
        var best: (Base.Index, Element)?
        for i in indices where best == nil || self[i] < best!.1 { best = (i, self[i]) }
        return best?.0
    }

    /// The position of the largest non-missing value, or nil.
    public func argmax() -> Index? {
        var best: (Base.Index, Element)?
        for i in indices where best == nil || self[i] > best!.1 { best = (i, self[i]) }
        return best?.0
    }
}

extension FilledColumn where Base.WrappedElement: BinaryInteger {
    /// The sum of the non-missing values.
    public func sum() -> Element {
        reduce(.zero, +)
    }

    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Double? {
        _mean(map(Double.init))
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Double? {
        _standardDeviation(map(Double.init), deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

extension FilledColumn where Base.WrappedElement: FloatingPoint {
    /// The sum of the non-missing values.
    public func sum() -> Element {
        reduce(.zero, +)
    }

    /// The mean of the non-missing values, or nil when there are none.
    public func mean() -> Element? {
        _mean(Array(self))
    }

    /// The sample standard deviation of the non-missing values, with a given number of degrees of freedom removed.
    public func standardDeviation(deltaDegreesOfFreedom: Int = 1) -> Element? {
        _standardDeviation(Array(self), deltaDegreesOfFreedom: deltaDegreesOfFreedom)
    }
}

// MARK: - Numeric and categorical summaries

extension Column where WrappedElement: BinaryFloatingPoint {
    /// Count, spread and quartile statistics for the column.
    public func numericSummary() -> NumericSummary<WrappedElement> {
        _numericSummary(compactMap { $0 }, noneCount: missingCount)
    }
}

extension ColumnSlice where WrappedElement: BinaryFloatingPoint {
    /// Count, spread and quartile statistics for the slice.
    public func numericSummary() -> NumericSummary<WrappedElement> {
        _numericSummary(compactMap { $0 }, noneCount: missingCount)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: BinaryFloatingPoint {
    /// Count, spread and quartile statistics for the slice.
    public func numericSummary() -> NumericSummary<WrappedElement> {
        _numericSummary(compactMap { $0 }, noneCount: missingCount)
    }
}

extension FilledColumn where Base.WrappedElement: BinaryFloatingPoint {
    /// Count, spread and quartile statistics for the filled column.
    public func numericSummary() -> NumericSummary<Base.WrappedElement> {
        _numericSummary(Array(self), noneCount: 0)
    }
}

extension FilledColumn where Base.WrappedElement: BinaryInteger {
    /// Count, spread and quartile statistics for the filled column.
    public func numericSummary() -> NumericSummary<Double> {
        _numericSummary(map(Double.init), noneCount: 0)
    }
}

extension Column where WrappedElement: BinaryInteger {
    /// Count, spread and quartile statistics for the column.
    public func numericSummary() -> NumericSummary<Double> {
        _numericSummary(compactMap { $0.map(Double.init) }, noneCount: missingCount)
    }
}

extension ColumnSlice where WrappedElement: BinaryInteger {
    /// Count, spread and quartile statistics for the slice.
    public func numericSummary() -> NumericSummary<Double> {
        _numericSummary(compactMap { $0.map(Double.init) }, noneCount: missingCount)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: BinaryInteger {
    /// Count, spread and quartile statistics for the slice.
    public func numericSummary() -> NumericSummary<Double> {
        _numericSummary(compactMap { $0.map(Double.init) }, noneCount: missingCount)
    }
}

extension Column where WrappedElement: Hashable {
    /// Summary statistics for each group, one row per group.
    public func summary() -> CategoricalSummary<WrappedElement> {
        _categoricalSummary(self)
    }
}

extension DiscontiguousColumnSlice where WrappedElement: Hashable {
    /// Summary statistics for each group, one row per group.
    public func summary() -> CategoricalSummary<WrappedElement> {
        _categoricalSummary(self)
    }
}

extension ColumnSlice where WrappedElement: Hashable {
    /// Summary statistics for each group, one row per group.
    public func summary() -> CategoricalSummary<WrappedElement> {
        _categoricalSummary(self)
    }
}

extension FilledColumn where Base.WrappedElement: Hashable {
    /// Summary statistics for each group, one row per group.
    public func summary() -> CategoricalSummary<FilledColumn<Base>.WrappedElement> {
        _categoricalSummary(map { Optional($0) })
    }
}

extension AnyColumnSlice {
    /// Summary statistics for each group, one row per group.
    public func summary() -> AnyCategoricalSummary {
        if let type = wrappedElementType as? any Hashable.Type {
            func typed<T: Hashable>(_ type: T.Type) -> AnyCategoricalSummary {
                AnyCategoricalSummary(assumingType(T.self).summary())
            }
            return typed(type)
        }
        // Values that aren't hashable are told apart by their descriptions.
        let summary: CategoricalSummary<String> = _categoricalSummary(map { $0.map { String(reflecting: $0) } })
        var result = AnyCategoricalSummary(summary)
        result.mode = []
        result.modeType = wrappedElementType
        return result
    }
}

// MARK: - A frame's summary

/// Identifiers of the columns in a summary frame.
public enum SummaryColumnIDs: Sendable {
    /// The identifier of the column that names the summarized column.
    public static let columnName = ColumnID("column", String.self)
    /// The identifier of the mean column.
    public static let mean = ColumnID("mean", Double.self)
    /// The identifier of the standard deviation column.
    public static let standardDeviation = ColumnID("std", Double.self)
    /// The identifier of the minimum column.
    public static let minimum = ColumnID("min", Double.self)
    /// The identifier of the maximum column.
    public static let maximum = ColumnID("max", Double.self)
    /// The identifier of the median column.
    public static let median = ColumnID("median", Double.self)
    /// The identifier of the first quartile column.
    public static let firstQuartile = ColumnID("Q1", Double.self)
    /// The identifier of the third quartile column.
    public static let thirdQuartile = ColumnID("Q3", Double.self)
    /// The identifier of the mode column.
    public static let mode = ColumnID("mode", [Any].self)
    /// The identifier of the unique count column.
    public static let uniqueCount = ColumnID("uniqueCount", Int.self)
    /// The identifier of the missing count column.
    public static let noneCount = ColumnID("noneCount", Int.self)
    /// The identifier of the present count column.
    public static let someCount = ColumnID("someCount", Int.self)
}

/// The values of a column at the indices given as Doubles, if its elements are numbers.
internal func _doubles(_ column: AnyColumn, _ indices: [Int]) -> [Double?]? {
    if let type = column.wrappedElementType as? any BinaryInteger.Type {
        func typed<T: BinaryInteger>(_ type: T.Type) -> [Double?] {
            let typed = column.assumingType(T.self)
            return indices.map { typed[$0].map(Double.init) }
        }
        return typed(type)
    }
    if let type = column.wrappedElementType as? any BinaryFloatingPoint.Type {
        func typed<T: BinaryFloatingPoint>(_ type: T.Type) -> [Double?] {
            let typed = column.assumingType(T.self)
            return indices.map { typed[$0].map(Double.init) }
        }
        return typed(type)
    }
    return nil
}

/// A frame of one row per column given: numeric statistics where the column
/// holds numbers, and categorical ones for all.
internal func _summary(of frame: DataFrame, columns columnIndices: [Int], rows: [Int]) -> DataFrame {
    var names = Column(SummaryColumnIDs.columnName, capacity: columnIndices.count)
    var means = Column(SummaryColumnIDs.mean, capacity: columnIndices.count)
    var deviations = Column(SummaryColumnIDs.standardDeviation, capacity: columnIndices.count)
    var minimums = Column(SummaryColumnIDs.minimum, capacity: columnIndices.count)
    var maximums = Column(SummaryColumnIDs.maximum, capacity: columnIndices.count)
    var medians = Column(SummaryColumnIDs.median, capacity: columnIndices.count)
    var firstQuartiles = Column(SummaryColumnIDs.firstQuartile, capacity: columnIndices.count)
    var thirdQuartiles = Column(SummaryColumnIDs.thirdQuartile, capacity: columnIndices.count)
    var modes = Column(SummaryColumnIDs.mode, capacity: columnIndices.count)
    var uniqueCounts = Column(SummaryColumnIDs.uniqueCount, capacity: columnIndices.count)
    var noneCounts = Column(SummaryColumnIDs.noneCount, capacity: columnIndices.count)
    var someCounts = Column(SummaryColumnIDs.someCount, capacity: columnIndices.count)
    let set = _RangeSet(sortedIndices: rows)
    for index in columnIndices {
        let column = frame._columns[index]
        names.append(column.name)
        if let values = _doubles(column, rows) {
            let summary = _numericSummary(values.compactMap { $0 }, noneCount: values.count { $0 == nil })
            means.append(summary.mean)
            deviations.append(summary.standardDeviation)
            minimums.append(summary.min)
            maximums.append(summary.max)
            medians.append(summary.median)
            firstQuartiles.append(summary.firstQuartile)
            thirdQuartiles.append(summary.thirdQuartile)
        } else {
            means.append(nil)
            deviations.append(nil)
            minimums.append(nil)
            maximums.append(nil)
            medians.append(nil)
            firstQuartiles.append(nil)
            thirdQuartiles.append(nil)
        }
        let categorical = AnyColumnSlice(column: column, set: set).summary()
        modes.append(categorical.mode)
        uniqueCounts.append(categorical.uniqueCount)
        noneCounts.append(categorical.noneCount)
        someCounts.append(categorical.someCount)
    }
    var result = DataFrame()
    result.append(column: names)
    result.append(column: means)
    result.append(column: deviations)
    result.append(column: minimums)
    result.append(column: maximums)
    result.append(column: medians)
    result.append(column: firstQuartiles)
    result.append(column: thirdQuartiles)
    result.append(column: modes)
    result.append(column: uniqueCounts)
    result.append(column: noneCounts)
    result.append(column: someCounts)
    return result
}

extension DataFrame {
    /// Summary statistics for each group, one row per group.
    public func summary() -> DataFrame {
        _summary(of: self, columns: Array(_columns.indices), rows: Array(0 ..< _rowCount))
    }

    /// Summary statistics for each group, one row per group.
    public func summary(of columnNames: String...) -> DataFrame {
        _summary(of: self, columns: columnNames.map(_requireColumn), rows: Array(0 ..< _rowCount))
    }

    /// Summary statistics for each group, one row per group.
    public func summary(ofColumns columnIndices: Int...) -> DataFrame {
        _summary(of: self, columns: columnIndices, rows: Array(0 ..< _rowCount))
    }
}

extension DataFrame.Slice {
    /// Summary statistics for each group, one row per group.
    public func summary() -> DataFrame {
        _summary(of: _base, columns: Array(_base._columns.indices), rows: _set.indices)
    }

    /// Summary statistics for each group, one row per group.
    public func summary(of columnNames: String...) -> DataFrame {
        _summary(of: _base, columns: columnNames.map(_base._requireColumn), rows: _set.indices)
    }

    /// Summary statistics for each group, one row per group.
    public func summary(ofColumns columnIndices: Int...) -> DataFrame {
        _summary(of: _base, columns: columnIndices, rows: _set.indices)
    }
}
