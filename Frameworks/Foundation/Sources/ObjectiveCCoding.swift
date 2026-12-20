import ObjectiveC

/// Dispatches keyed coding selectors across the native Objective-C boundary.
/// The concrete archiver and data classes supply their own implementations.
struct ObjectiveCCoding {
    let object: AnyObject

    private func implementation(_ selector: Selector) -> IMP? {
        guard let cls = object_getClass(object) else { return nil }
        return class_getMethodImplementation(cls, selector)
    }

    func encode(_ value: UInt, forKey key: String) {
        encodeSignedInteger(Int(bitPattern: value), forKey: key)
    }

    func integer(forKey key: String) -> UInt? {
        signedInteger(forKey: key).flatMap(UInt.init(exactly:))
    }

    func encodeSignedInteger(_ value: Int, forKey key: String) {
        let selector = sel_registerName("encodeInteger:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, Int, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(implementation, to: Encode.self)(object, selector, value, key)
    }

    func signedInteger(forKey key: String) -> Int? {
        let selector = sel_registerName("decodeIntegerForKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Int
        return unsafeBitCast(implementation, to: Decode.self)(object, selector, key)
    }

    func encodeBool(_ value: Bool, forKey key: String) {
        let selector = sel_registerName("encodeBool:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, Bool, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(implementation, to: Encode.self)(object, selector, value, key)
    }

    func bool(forKey key: String) -> Bool {
        let selector = sel_registerName("decodeBoolForKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return false }
        typealias Decode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Bool
        return unsafeBitCast(implementation, to: Decode.self)(object, selector, key)
    }

    func encode(_ bytes: [UInt8], forKey key: String) {
        let selector = sel_registerName("encodeObject:forKey:")
        let create = sel_registerName("dataWithBytes:length:")
        guard let implementation = implementation(selector), let key = makeNSString(key),
              let cls = objc_lookUpClass("NSData"), let method = class_getClassMethod(cls, create) else { return }
        typealias Create = @convention(c) (AnyClass, Selector, UnsafeRawPointer?, UInt) -> UnsafeMutableRawPointer?
        typealias Encode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer?, UnsafeMutableRawPointer) -> Void
        let createData = unsafeBitCast(method_getImplementation(method), to: Create.self)
        bytes.withUnsafeBytes { buffer in
            let data = createData(cls, create, buffer.baseAddress, UInt(buffer.count))
            unsafeBitCast(implementation, to: Encode.self)(object, selector, data, key)
        }
    }

    func bytes(forKey key: String) -> [UInt8]? {
        let selector = sel_registerName("decodeObjectOfClass:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key),
              let cls = objc_lookUpClass("NSData") else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, AnyClass, UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?
        guard let data = unsafeBitCast(implementation, to: Decode.self)(object, selector, cls, key) else { return nil }
        let value = Unmanaged<AnyObject>.fromOpaque(data).takeUnretainedValue()
        let lengthSelector = sel_registerName("length")
        let bytesSelector = sel_registerName("bytes")
        guard let dataClass = object_getClass(value),
              let length = class_getInstanceMethod(dataClass, lengthSelector),
              let bytes = class_getInstanceMethod(dataClass, bytesSelector) else { return nil }
        typealias Length = @convention(c) (AnyObject, Selector) -> UInt
        typealias Bytes = @convention(c) (AnyObject, Selector) -> UnsafePointer<UInt8>?
        let count = unsafeBitCast(method_getImplementation(length), to: Length.self)(value, lengthSelector)
        guard count <= UInt(Int.max) else { return nil }
        if count == 0 { return [] }
        guard let pointer = unsafeBitCast(method_getImplementation(bytes), to: Bytes.self)(value, bytesSelector) else { return nil }
        return Array(UnsafeBufferPointer(start: pointer, count: Int(count)))
    }
    func encodeRawBytes(_ bytes: [UInt8], forKey key: String) {
        let selector = sel_registerName("encodeBytes:length:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, UnsafeRawPointer?, UInt, UnsafeMutableRawPointer) -> Void
        bytes.withUnsafeBytes { buffer in
            unsafeBitCast(implementation, to: Encode.self)(object, selector, buffer.baseAddress, UInt(buffer.count), key)
        }
    }

    func rawBytes(forKey key: String) -> [UInt8]? {
        let selector = sel_registerName("decodeBytesForKey:returnedLength:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer, UnsafeMutablePointer<UInt>) -> UnsafePointer<UInt8>?
        var length: UInt = 0
        guard let bytes = unsafeBitCast(implementation, to: Decode.self)(object, selector, key, &length),
              length <= UInt(Int.max) else { return nil }
        return Array(UnsafeBufferPointer(start: bytes, count: Int(length)))
    }

    private func encodeObject(_ value: UnsafeMutableRawPointer?, forKey key: String) {
        let selector = sel_registerName("encodeObject:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer?, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(implementation, to: Encode.self)(object, selector, value, key)
    }

    func decodeObject(className: String, forKey key: String) -> UnsafeMutableRawPointer? {
        let selector = sel_registerName("decodeObjectOfClass:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key),
              let cls = objc_lookUpClass(className) else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, AnyClass, UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?
        return unsafeBitCast(implementation, to: Decode.self)(object, selector, cls, key)
    }

    func encodeStringObject(_ string: UnsafeMutableRawPointer?, forKey key: String) {
        encodeObject(string, forKey: key)
    }

    func encodeUnsignedNumber(_ number: UInt, forKey key: String) {
        let selector = sel_registerName("numberWithUnsignedLongLong:")
        guard let cls = objc_lookUpClass("NSNumber"), let method = class_getClassMethod(cls, selector) else { return }
        typealias Create = @convention(c) (AnyClass, Selector, UInt64) -> UnsafeMutableRawPointer?
        let value = unsafeBitCast(method_getImplementation(method), to: Create.self)(cls, selector, UInt64(number))
        encodeObject(value, forKey: key)
    }

    func unsignedNumber(forKey key: String) -> UInt? {
        let selector = sel_registerName("unsignedLongLongValue")
        guard let pointer = decodeObject(className: "NSNumber", forKey: key) else { return nil }
        let value = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
        guard let cls = object_getClass(value), let method = class_getInstanceMethod(cls, selector) else { return nil }
        typealias Read = @convention(c) (AnyObject, Selector) -> UInt64
        return UInt(exactly: unsafeBitCast(method_getImplementation(method), to: Read.self)(value, selector))
    }

    func encodeDouble(_ value: Double, forKey key: String) {
        let selector = sel_registerName("encodeDouble:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, Double, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(implementation, to: Encode.self)(object, selector, value, key)
    }

    func double(forKey key: String) -> Double? {
        let selector = sel_registerName("decodeDoubleForKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Double
        return unsafeBitCast(implementation, to: Decode.self)(object, selector, key)
    }

}
