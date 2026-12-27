// NSData as a collection of bytes, as Data is one.

extension NSData: @retroactive DataProtocol {
    /// The index of the first byte.
    @nonobjc public var startIndex: Int { 0 }

    /// The index after the last byte.
    @nonobjc public var endIndex: Int { length }

    /// The byte at an index, which has to be one of the data's.
    @nonobjc public subscript(index: Int) -> UInt8 {
        precondition(index >= 0 && index < length, "index \(index) is outside data of \(length) bytes")
        return bytes.load(fromByteOffset: index, as: UInt8.self)
    }

    /// The data as one piece.
    @nonobjc public var regions: [Data] { [self as Data] }

    /// Where the bytes occur first in the range; nil when they don't, or when
    /// there are none.
    @nonobjc public func firstRange<D: DataProtocol, R: RangeExpression>(of data: D, in range: R) -> Range<Int>? where R.Bound == Int {
        occurrence(of: data, in: range, options: [])
    }

    /// Where the bytes occur last in the range; nil when they don't, or when
    /// there are none.
    @nonobjc public func lastRange<D: DataProtocol, R: RangeExpression>(of data: D, in range: R) -> Range<Int>? where R.Bound == Int {
        occurrence(of: data, in: range, options: .backwards)
    }

    private func occurrence<D: DataProtocol, R: RangeExpression>(of data: D, in range: R, options: NSData.SearchOptions) -> Range<Int>? where R.Bound == Int {
        Range(self.range(of: Data(data), options: options, in: NSRange(range.relative(to: 0 ..< length))))
    }
}
