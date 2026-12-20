import FoundationPrivate
import ObjectiveC
import Darwin

private final class BoxStorage {
    var value = BoxedValue(bytes: [], type: "v")!
    var cType: UnsafeMutablePointer<CChar> = strdup("v")!

    func assign(_ value: BoxedValue) {
        self.value = value
        free(cType)
        cType = strdup(value.type)!
    }
    deinit { free(cType) }
}

@objc @implementation
extension NSValue {
    @nonobjc private let storage = BoxStorage()

    @objc override init() { super.init() }

    @objc(initWithBytes:objCType:)
    init(bytes: UnsafeRawPointer, objCType type: UnsafePointer<CChar>) {
        super.init()
        let encoding = String(cString: type)
        guard let size = ObjectiveCTypeLayout.size(of: encoding),
              let value = BoxedValue(bytes: Array(UnsafeRawBufferPointer(start: bytes, count: size)), type: encoding) else {
            raiseInvalidArgument("Unsupported Objective-C value encoding")
        }
        storage.assign(value)
    }

    @nonobjc final func assignBoxedValue(_ value: BoxedValue) {
        storage.assign(value)
    }

    @objc var objCType: UnsafePointer<CChar> { UnsafePointer(storage.cType) }

    @objc(getValue:size:)
    func getValue(_ value: UnsafeMutableRawPointer, size: UInt) {
        guard size == UInt(storage.value.bytes.count) else { raiseInvalidArgument("Value buffer size does not match its Objective-C type") }
        storage.value.bytes.withUnsafeBytes { bytes in
            if let address = bytes.baseAddress { value.copyMemory(from: address, byteCount: bytes.count) }
        }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
    @objc class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder)
        switch storage.value.type {
        case "{_NSRange=QQ}":
            archive.encode(4, forKey: "NS.special")
            archive.encodeUnsignedNumber(rangeValue.location, forKey: "NS.rangeval.location")
            archive.encodeUnsignedNumber(rangeValue.length, forKey: "NS.rangeval.length")
        #if os(macOS) || targetEnvironment(macCatalyst)
        case "{CGPoint=dd}", "{_NSPoint=dd}":
            archive.encode(1, forKey: "NS.special")
            archive.encodeStringObject(stringFromPoint(pointValue), forKey: "NS.pointval")
        case "{CGSize=dd}", "{_NSSize=dd}":
            archive.encode(2, forKey: "NS.special")
            archive.encodeStringObject(stringFromSize(sizeValue), forKey: "NS.sizeval")
        case "{CGRect={CGPoint=dd}{CGSize=dd}}", "{_NSRect={_NSPoint=dd}{_NSSize=dd}}":
            archive.encode(3, forKey: "NS.special")
            archive.encodeStringObject(stringFromRect(rectValue), forKey: "NS.rectval")
        case "{NSEdgeInsets=dddd}":
            archive.encode(12, forKey: "NS.special")
            archive.encodeDouble(edgeInsetsValue.top, forKey: "NS.edgeval.top")
            archive.encodeDouble(edgeInsetsValue.left, forKey: "NS.edgeval.left")
            archive.encodeDouble(edgeInsetsValue.bottom, forKey: "NS.edgeval.bottom")
            archive.encodeDouble(edgeInsetsValue.right, forKey: "NS.edgeval.right")
        #endif
        default:
            archive.encodeRawBytes(storage.value.bytes, forKey: "NS.bytes")
            archive.encodeRawBytes(Array(storage.value.type.utf8), forKey: "NS.type")
        }
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let archive = ObjectiveCCoding(object: coder)
        let value: BoxedValue?
        switch archive.integer(forKey: "NS.special") {
        case 4:
            guard let location = archive.unsignedNumber(forKey: "NS.rangeval.location"),
                  let length = archive.unsignedNumber(forKey: "NS.rangeval.length") else { return nil }
            value = BoxedValue(NSRange(location: location, length: length), type: "{_NSRange=QQ}")
        #if os(macOS) || targetEnvironment(macCatalyst)
        case 1:
            value = BoxedValue(pointFromString(archive.decodeObject(className: "NSString", forKey: "NS.pointval")), type: "{CGPoint=dd}")
        case 2:
            value = BoxedValue(sizeFromString(archive.decodeObject(className: "NSString", forKey: "NS.sizeval")), type: "{CGSize=dd}")
        case 3:
            value = BoxedValue(rectFromString(archive.decodeObject(className: "NSString", forKey: "NS.rectval")), type: "{CGRect={CGPoint=dd}{CGSize=dd}}")
        case 12:
            guard let top = archive.double(forKey: "NS.edgeval.top"), let left = archive.double(forKey: "NS.edgeval.left"),
                  let bottom = archive.double(forKey: "NS.edgeval.bottom"), let right = archive.double(forKey: "NS.edgeval.right") else { return nil }
            value = BoxedValue(NSEdgeInsets(top: top, left: left, bottom: bottom, right: right), type: "{NSEdgeInsets=dddd}")
        #endif
        default:
            guard let bytes = archive.rawBytes(forKey: "NS.bytes"), let type = archive.rawBytes(forKey: "NS.type") else { return nil }
            value = BoxedValue(bytes: bytes, type: String(decoding: type, as: UTF8.self))
        }
        guard let value else { return nil }
        storage.assign(value)
    }

    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let value = object as? NSValue else { return false }
        return isEqual(to: value)
    }
    @objc public override var hash: Int { storage.value.hashValue }
}

@objc(NSValueCreation) @implementation
extension NSValue {
    @objc(valueWithBytes:objCType:)
    class func value(bytes: UnsafeRawPointer, objCType type: UnsafePointer<CChar>) -> NSValue {
        NSValue(bytes: bytes, objCType: type)
    }
    @objc(value:withObjCType:)
    class func value(_ bytes: UnsafeRawPointer, withObjCType type: UnsafePointer<CChar>) -> NSValue {
        NSValue(bytes: bytes, objCType: type)
    }
}

@objc(NSValueExtensionMethods) @implementation
extension NSValue {
    @objc(valueWithNonretainedObject:)
    class func value(nonretainedObject object: Any?) -> NSValue {
        var pointer = object.map { Unmanaged.passUnretained($0 as AnyObject).toOpaque() }
        return withUnsafePointer(to: &pointer) { NSValue.value(bytes: $0, objCType: "@") }
    }
    @objc var nonretainedObjectValue: Any? {
        guard let pointer = storage.value.value(as: UnsafeRawPointer?.self) ?? nil else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    }
    @objc(valueWithPointer:)
    class func value(pointer: UnsafeRawPointer?) -> NSValue {
        var pointer = pointer
        return withUnsafePointer(to: &pointer) { NSValue.value(bytes: $0, objCType: "^v") }
    }
    @objc var pointerValue: UnsafeMutableRawPointer? { storage.value.value(as: UnsafeMutableRawPointer?.self) ?? nil }
    @objc(isEqualToValue:) func isEqual(to value: NSValue) -> Bool { storage.value == value.storage.value }
}

@objc(NSValueRangeExtensions) @implementation
extension NSValue {
    @objc(valueWithRange:) class func value(range: NSRange) -> NSValue {
        var range = range
        return withUnsafePointer(to: &range) { NSValue.value(bytes: $0, objCType: "{_NSRange=QQ}") }
    }
    @objc var rangeValue: NSRange { storage.value.value(as: NSRange.self) ?? NSRange(location: 0, length: 0) }
}

#if os(macOS) || targetEnvironment(macCatalyst)
@objc(NSValueGeometryExtensions) @implementation
extension NSValue {
    @objc(valueWithPoint:) class func value(point: NSPoint) -> NSValue {
        var point = point
        return withUnsafePointer(to: &point) { NSValue.value(bytes: $0, objCType: "{CGPoint=dd}") }
    }
    @objc(valueWithSize:) class func value(size: NSSize) -> NSValue {
        var size = size
        return withUnsafePointer(to: &size) { NSValue.value(bytes: $0, objCType: "{CGSize=dd}") }
    }
    @objc(valueWithRect:) class func value(rect: NSRect) -> NSValue {
        var rect = rect
        return withUnsafePointer(to: &rect) { NSValue.value(bytes: $0, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}") }
    }
    @objc(valueWithEdgeInsets:) class func value(edgeInsets: NSEdgeInsets) -> NSValue {
        var insets = edgeInsets
        return withUnsafePointer(to: &insets) { NSValue.value(bytes: $0, objCType: "{NSEdgeInsets=dddd}") }
    }
    @objc var pointValue: NSPoint { storage.value.value(as: NSPoint.self) ?? NSPoint() }
    @objc var sizeValue: NSSize { storage.value.value(as: NSSize.self) ?? NSSize() }
    @objc var rectValue: NSRect { storage.value.value(as: NSRect.self) ?? NSRect() }
    @objc var edgeInsetsValue: NSEdgeInsets { storage.value.value(as: NSEdgeInsets.self) ?? NSEdgeInsets() }
}
#endif

@objc(NSDeprecated) @implementation
extension NSValue {
    @objc(getValue:) func getValue(_ value: UnsafeMutableRawPointer) { getValue(value, size: UInt(storage.value.bytes.count)) }
}
