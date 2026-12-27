// String bridges to NSString. A native string becomes the standard
// library's NSString subclass, which keeps its storage; an NSString becomes
// a string that reads it lazily until it is copied or mutated.

/// The standard library's `String.init(_cocoaString:)`, SPI for Foundation
/// that the SDK's interface leaves out. An initializer takes its argument
/// owned.
@_silgen_name("$sSS12_cocoaStringSSyXl_tcfC")
private func _stringFromCocoa(_ string: __owned AnyObject) -> String

/// The string of an NSString.
///
/// One that is a tagged pointer has nothing to keep and is copied. The
/// standard library reads short strings of that kind, but not the long ASCII
/// literals that it makes tagged pointers of itself, nor Foundation's others.
private func string(of source: NSString) -> String {
    guard isTaggedPointer(source) else { return _stringFromCocoa(source) }
    let length = source.length
    return withUnsafeTemporaryAllocation(of: UInt16.self, capacity: length) { units in
        guard let start = units.baseAddress, length > 0 else { return "" }
        source.getCharacters(start, range: NSRange(location: 0, length: length))
        return String(decoding: units, as: UTF16.self)
    }
}

/// Whether the Objective-C runtime keeps an object in its pointer: the bit
/// that says so is part of each architecture's ABI.
private func isTaggedPointer(_ object: AnyObject) -> Bool {
    let pointer = UInt(bitPattern: ObjectIdentifier(object))
#if arch(arm64)
    return pointer >> 63 == 1
#elseif arch(x86_64)
    return pointer & 1 == 1
#else
    return false
#endif
}

extension String: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    @_semantics("convertToObjectiveC")
    public func _bridgeToObjectiveC() -> NSString {
        unsafeDowncast(_bridgeToObjectiveCImpl(), to: NSString.self)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout String?) {
        result = string(of: source)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout String?) -> Bool {
        result = string(of: source)
        return true
    }

    @_effects(readonly)
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> String {
        guard let source else { return "" }
        return string(of: source)
    }
}

extension Substring: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        String(self)._bridgeToObjectiveC()
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout Substring?) {
        result = Substring(string(of: source))
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout Substring?) -> Bool {
        result = Substring(string(of: source))
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> Substring {
        Substring(String._unconditionallyBridgeFromObjectiveC(source))
    }
}
