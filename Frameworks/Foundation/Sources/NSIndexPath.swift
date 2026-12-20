import FoundationPrivate
import ObjectiveC

private final class IndexPathStorage {
    var value = IndexPathValue()
}

@objc @implementation
extension NSIndexPath {
    @nonobjc private let storage = IndexPathStorage()
    @nonobjc private final var value: IndexPathValue {
        get { storage.value }
        set { storage.value = newValue }
    }

    @objc override init() { super.init() }

    @objc(initWithIndexes:length:)
    init(indexes: UnsafePointer<UInt>?, length: UInt) {
        super.init()
        if let indexes, length <= UInt(Int.max) {
            value = IndexPathValue(Array(UnsafeBufferPointer(start: indexes, count: Int(length))))
        }
    }

    @objc(initWithIndex:)
    convenience init(index: UInt) {
        var index = index
        self.init(indexes: &index, length: 1)
    }

    @objc(indexPathWithIndex:)
    class func indexPath(index: UInt) -> Self {
        var index = index
        return indexPath(indexes: &index, length: 1)
    }

    @objc(indexPathWithIndexes:length:)
    class func indexPath(indexes: UnsafePointer<UInt>?, length: UInt) -> Self {
        let alloc = sel_registerName("alloc")
        let initialize = sel_registerName("initWithIndexes:length:")
        typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
        typealias Initialize = @convention(c) (UnsafeMutableRawPointer, Selector, UnsafePointer<UInt>?, UInt) -> UnsafeMutableRawPointer
        let allocate = unsafeBitCast(class_getMethodImplementation(object_getClass(self), alloc), to: Allocate.self)
        let initializeObject = unsafeBitCast(class_getMethodImplementation(self, initialize), to: Initialize.self)
        let object = initializeObject(allocate(self, alloc), initialize, indexes, length)
        return Unmanaged<Self>.fromOpaque(object).takeRetainedValue()
    }

    @objc var length: UInt { value.length }
    @objc(indexAtPosition:) func index(atPosition position: UInt) -> UInt { value.index(at: position) ?? UInt(Int.max) }
    @objc(indexPathByAddingIndex:) func adding(_ index: UInt) -> NSIndexPath {
        Self.make(value.adding(index))
    }
    @objc(indexPathByRemovingLastIndex) func removingLastIndex() -> NSIndexPath {
        Self.make(value.removingLast())
    }
    @objc(compare:) func compare(_ other: NSIndexPath) -> NSComparisonResult {
        NSComparisonResult(rawValue: value.compare(other.value))!
    }
    @objc(getIndexes:range:)
    func getIndexes(_ indexes: UnsafeMutablePointer<UInt>, range: NSRange) {
        guard let slice = value.indexes(in: RangeValue(location: range.location, length: range.length)) else { return }
        for (offset, index) in slice.enumerated() { indexes[offset] = index }
    }

    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSIndexPath else { return false }
        return value == other.value
    }
    @objc public override var hash: Int { Int(bitPattern: value.stableHash) }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder)
        archive.encode(length, forKey: "NSIndexPathLength")
        if length != 0 { archive.encode(value.archiveBytes, forKey: "NSIndexPathData") }
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder)
        guard let length = archive.integer(forKey: "NSIndexPathLength") else { return nil }
        let bytes = length == 0 ? [] : archive.bytes(forKey: "NSIndexPathData")
        guard let bytes, let decoded = IndexPathValue(archiveBytes: bytes, count: length) else { return nil }
        self.init(indexes: nil, length: 0)
        value = decoded
    }

    @objc class var supportsSecureCoding: Bool { true }
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc private static func make(_ value: IndexPathValue) -> NSIndexPath {
        value.indexes.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: UInt($0.count)) }
    }
}

@objc(NSDeprecated) @implementation
extension NSIndexPath {
    @objc func getIndexes(_ indexes: UnsafeMutablePointer<UInt>) {
        getIndexes(indexes, range: NSRange(location: 0, length: length))
    }
}
