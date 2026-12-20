import FoundationPrivate
import ObjectiveC

private final class UUIDStorage {
    var value = UUIDValue()
}

@objc @implementation
extension NSUUID {
    @nonobjc private let storage = UUIDStorage()

    @objc public override init() { super.init() }

    @objc(UUID) class func uuid() -> Self {
        let allocate = sel_registerName("alloc")
        let initialize = sel_registerName("init")
        typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
        typealias Initialize = @convention(c) (UnsafeMutableRawPointer, Selector) -> UnsafeMutableRawPointer
        let allocation = unsafeBitCast(class_getMethodImplementation(object_getClass(self), allocate), to: Allocate.self)
        let initialization = unsafeBitCast(class_getMethodImplementation(self, initialize), to: Initialize.self)
        return Unmanaged<Self>.fromOpaque(initialization(allocation(self, allocate), initialize)).takeRetainedValue()
    }

    @objc(initWithUUIDBytes:)
    convenience init(uuidBytes bytes: UnsafePointer<UInt8>?) {
        self.init()
        let values = bytes.map { Array(UnsafeBufferPointer(start: $0, count: 16)) } ?? Array(repeating: 0, count: 16)
        storage.value = UUIDValue(bytes: values)!
    }

    @objc(getUUIDBytes:)
    func getBytes(_ bytes: UnsafeMutablePointer<UInt8>) {
        for (index, byte) in storage.value.bytes.enumerated() { bytes[index] = byte }
    }

    @objc(compare:) func compare(_ other: NSUUID) -> NSComparisonResult {
        NSComparisonResult(rawValue: storage.value.compare(other.storage.value))!
    }

    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSUUID else { return false }
        return storage.value == other.storage.value
    }
    @objc public override var hash: Int { storage.value.hashValue }
    @objc class var supportsSecureCoding: Bool { true }
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        ObjectiveCCoding(object: coder).encodeRawBytes(storage.value.bytes, forKey: "NS.uuidbytes")
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder)
        guard let bytes = archive.rawBytes(forKey: "NS.uuidbytes"), let value = UUIDValue(bytes: bytes) else { return nil }
        self.init()
        storage.value = value
    }

    // NSString's own class implementation is built separately. Keep the
    // object boundary in Objective-C while the UUID conversion stays in Swift.
    @objc(_initializeWithStringObject:) private func initialize(stringObject: AnyObject?) -> Bool {
        guard let stringObject,
              let value = UUIDValue(string: readNSString(Unmanaged.passUnretained(stringObject).toOpaque())) else { return false }
        storage.value = value
        return true
    }

    @objc(_UUIDStringObject) private func stringObject() -> AnyObject? {
        makeNSString(storage.value.string).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }
}
