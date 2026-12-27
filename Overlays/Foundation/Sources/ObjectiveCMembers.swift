// Swift members of Foundation's Objective-C classes and structures that
// have no other place: an undo handler that is given its target, variadic
// collections, a value's contents by type, and what a range and an edge can
// be made of.

// MARK: - Undo

@available(macOS 10.11, iOS 9.0, watchOS 2.0, tvOS 9.0, *)
extension UndoManager {
    /// Registers what undoes a change: a closure that is given the target
    /// back. The undo manager doesn't retain the target.
    public func registerUndo<TargetType: AnyObject>(withTarget target: TargetType, handler: @escaping (TargetType) -> Void) {
        __registerUndoWithTarget(target) { handler($0 as! TargetType) }
    }
}

// MARK: - Collections of what is listed

extension NSArray {
    /// An array of the elements, each bridged.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }
}

extension NSOrderedSet {
    /// An ordered set of the elements, each bridged; of equal ones, the first.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }
}

extension NSSet {
    /// A set of the elements, each bridged.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }
}

// MARK: - Index sets

/// Gives an index set's indexes, in increasing order.
public struct NSIndexSetIterator: IteratorProtocol {
    public typealias Element = Int

    private let indexes: NSIndexSet
    private var last: Int?
    private var isDone = false

    fileprivate init(_ indexes: NSIndexSet) {
        self.indexes = indexes
    }

    /// The next index; nil after the last.
    public mutating func next() -> Int? {
        guard !isDone else { return nil }
        let index = last.map { indexes.indexGreaterThanIndex($0) } ?? indexes.firstIndex
        isDone = index == NSNotFound
        guard !isDone else { return nil }
        last = index
        return index
    }
}

@available(*, unavailable)
extension NSIndexSetIterator: Sendable {}

extension NSIndexSet: Sequence {
    /// An iterator over the indexes.
    public func makeIterator() -> NSIndexSetIterator {
        NSIndexSetIterator(self)
    }
}

// MARK: - Values

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
extension NSValue {
    /// The bytes held, as a type of the same size; nil when the sizes
    /// differ. What the bytes mean isn't checked.
    ///
    /// QUIRK: a type that Swift has to copy with care (String, say) gives nil
    /// though its size is right, but a class doesn't: a pointer is read as an
    /// object. Seen by calling it on macOS 27.0.1.
    public func value<StoredType>(of type: StoredType.Type) -> StoredType? {
        var size = 0
        NSGetSizeAndAlignment(objCType, &size, nil)
        let isObject = type is AnyClass
        guard size == MemoryLayout<StoredType>.size, size > 0, isObject || _isPOD(type) else { return nil }
        return withUnsafeTemporaryAllocation(byteCount: size, alignment: Swift.max(MemoryLayout<StoredType>.alignment, 16)) { bytes in
            guard let start = bytes.baseAddress else { return nil }
            getValue(start, size: size)
            guard isObject else { return start.load(as: StoredType.self) }
            guard let object = start.load(as: UnsafeRawPointer?.self) else { return nil }
            return Unmanaged<AnyObject>.fromOpaque(object).takeUnretainedValue() as? StoredType
        }
    }
}

// MARK: - Ranges

extension NSRange {
    /// The range written in a string: its first two whole numbers, whatever
    /// is between them. Nil when there are fewer.
    ///
    /// QUIRK: a minus sign is passed over like any other character, and a
    /// number too large is Int.max. Digits followed by a point are read as a
    /// Double, with the fraction and the exponent after it if there are any:
    /// "1.0e3" is 1000, and one that is no whole number, or none an Int holds,
    /// makes the whole nil. Without the point an "e" ends the number. Digits of
    /// every script count, but one outside the Basic Multilingual Plane makes
    /// the whole nil where a number would begin, and ends a number elsewhere.
    /// Seen by calling it on macOS 27.0.1; Tests/ObjectiveCMembers.swift.
    public init?(_ string: __shared String) {
        var rest = string.unicodeScalars[...]
        guard let location = Self.number(in: &rest), let length = Self.number(in: &rest) else { return nil }
        self.init(location: location, length: length)
    }

    /// Takes the next number out of the text, with all that is before it.
    private static func number(in text: inout Substring.UnicodeScalarView) -> Int? {
        text = text.drop { $0.properties.numericType != .decimal }
        let whole = digits(in: &text)
        guard !whole.isEmpty else { return nil }
        guard text.first == "." else { return Int(whole) ?? .max }
        text.removeFirst()
        var number = whole + "." + digits(in: &text) + "0"
        var exponent = text
        if let mark = exponent.popFirst(), mark == "e" || mark == "E" {
            let sign = exponent.first == "-" ? "-" : ""
            if exponent.first == "-" || exponent.first == "+" { exponent.removeFirst() }
            let power = digits(in: &exponent)
            if !power.isEmpty {
                number += "e" + sign + power
                text = exponent
            }
        }
        return Double(number).flatMap { Int(exactly: $0) }
    }

    /// Takes the decimal digits the text begins with, as ASCII ones.
    private static func digits(in text: inout Substring.UnicodeScalarView) -> String {
        var digits = ""
        while let value = text.first.flatMap(digit) {
            digits.append(String(value))
            text.removeFirst()
        }
        return digits
    }

    /// What a decimal digit of the Basic Multilingual Plane stands for, in
    /// any script; nil for the rest.
    private static func digit(_ scalar: Unicode.Scalar) -> Int? {
        guard scalar.value <= 0xFFFF, scalar.properties.numericType == .decimal else { return nil }
        return scalar.properties.numericValue.map { Int($0) }
    }
}

extension NSRange: @retroactive Codable {
    /// Decodes an array of the location and the length.
    public init(from decoder: Decoder) throws {
        var values = try decoder.unkeyedContainer()
        let location = try values.decode(Int.self)
        self.init(location: location, length: try values.decode(Int.self))
    }

    /// Encodes an array of the location and the length.
    public func encode(to encoder: Encoder) throws {
        var values = encoder.unkeyedContainer()
        try values.encode(location)
        try values.encode(length)
    }
}

extension NSRange: @retroactive CustomReflectable {
    /// The location and the length.
    public var customMirror: Mirror {
        Mirror(self, children: ["location": location, "length": length])
    }
}

// MARK: - Edges

#if os(macOS)
extension CGRectEdge {
    /// Core Graphics' name for one of Foundation's edges.
    public init(rectEdge: NSRectEdge) {
        self = CGRectEdge(rawValue: UInt32(rectEdge.rawValue))!
    }
}

extension NSRectEdge {
    /// Foundation's name for one of Core Graphics' edges.
    public init(rectEdge: CGRectEdge) {
        self = NSRectEdge(rawValue: UInt(rectEdge.rawValue))!
    }
}
#endif
