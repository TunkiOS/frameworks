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
        let selector = sel_registerName("encodeInteger:forKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return }
        typealias Encode = @convention(c) (AnyObject, Selector, Int, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(implementation, to: Encode.self)(object, selector, Int(bitPattern: value), key)
    }

    func integer(forKey key: String) -> UInt? {
        let selector = sel_registerName("decodeIntegerForKey:")
        guard let implementation = implementation(selector), let key = makeNSString(key) else { return nil }
        typealias Decode = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Int
        let value = unsafeBitCast(implementation, to: Decode.self)(object, selector, key)
        return value >= 0 ? UInt(value) : nil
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

}
