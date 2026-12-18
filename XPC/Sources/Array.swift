import Darwin
import System

// XPCArray: an XPC array with typed subscripts, as XPCDictionary has. An
// index of XPC_ARRAY_APPEND (or the count) appends when setting.

/// An XPC array object with typed access by index.
public struct XPCArray {
    /// The array object.
    internal let object: xpc_object_t

    /// Wraps an existing XPC object.
    public init(_ value: xpc_object_t) {
        object = value
    }

    /// Makes an empty one.
    public init() {
        object = xpc_array_create(nil, 0)
    }

    /// Calls the closure with the underlying XPC object.
    public func withUnsafeUnderlyingArray<ReturnType>(_ closure: (xpc_object_t) throws -> ReturnType) rethrows -> ReturnType {
        try closure(object)
    }

    /// The value at an index, or nil past the end.
    internal func value(_ index: Int) -> xpc_object_t? {
        guard index >= 0, index < xpc_array_get_count(object) else { return nil }
        return xpc_array_get_value(object, index)
    }

    /// Sets the value at an index; nil sets a null object, as an array
    /// can't hold nothing.
    internal func set(_ index: Int, _ value: xpc_object_t?) {
        xpc_array_set_value(object, index == xpc_array_get_count(object) ? XPC_ARRAY_APPEND : index, value ?? xpc_null_create())
    }
}

extension XPCArray {
    /// The Boolean at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: Bool.Type = Bool.self) -> Bool? {
        Objects.bool(value(index))
    }

    /// Reads or writes the Boolean at the index.
    public subscript(index: Int) -> Bool? {
        get { Objects.bool(value(index)) }
        set { set(index, newValue.map { xpc_bool_create($0) }) }
    }

    /// The Bool) -> Bool at the index, or the default when there is none or it has another type.
    public subscript(index: Int, as type: Bool.Type = Bool.self, default defaultValue: @autoclosure () -> Bool) -> Bool {
        Objects.bool(value(index)) ?? defaultValue()
    }
}

extension XPCArray {
    /// The integer of any type at the index, or nil when there is none or it has another type.
    public subscript<T: BinaryInteger>(index: Int, as type: T.Type = T.self) -> T? {
        Objects.integer(value(index), as: T.self)
    }

    /// Reads or writes the signed integer at the index.
    public subscript<T: SignedInteger>(index: Int) -> T? {
        get { Objects.integer(value(index), as: T.self) }
        set { set(index, newValue.map { xpc_int64_create(Int64($0)) }) }
    }

    /// Reads or writes the unsigned integer at the index.
    public subscript<T: UnsignedInteger>(index: Int) -> T? {
        get { Objects.integer(value(index), as: T.self) }
        set { set(index, newValue.map { xpc_uint64_create(UInt64($0)) }) }
    }
}

extension XPCArray {
    /// The floating-point number at the index, or nil when there is none or it has another type.
    public subscript<T: BinaryFloatingPoint>(index: Int, as type: T.Type = T.self) -> T? {
        Objects.floatingPoint(value(index), as: T.self)
    }

    /// Reads or writes the floating-point number at the index.
    public subscript<T: BinaryFloatingPoint>(index: Int) -> T? {
        get { Objects.floatingPoint(value(index), as: T.self) }
        set { set(index, newValue.map { xpc_double_create(Double($0)) }) }
    }

    /// The floating-point number at the index, or the default when there is none or it has another type.
    public subscript<T: BinaryFloatingPoint>(index: Int, as type: T.Type = T.self, default defaultValue: @autoclosure () -> T) -> T {
        Objects.floatingPoint(value(index), as: T.self) ?? defaultValue()
    }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension XPCArray {
    /// A data value's bytes, which live as long as the dictionary holds
    /// the value.
    public subscript(index: Int, as type: RawSpan.Type = RawSpan.self) -> RawSpan? {
        @_lifetime(borrow self)
        get { dataSpan(value(index)) }
    }

    /// Reads or writes the byte span (data) at the index.
    public subscript(index: Int) -> RawSpan? {
        @_lifetime(borrow self)
        get { dataSpan(value(index)) }
        set {
            if let span = newValue { set(index, makeData(span)) } else { set(index, nil) }
        }
    }

    @_lifetime(borrow self)
    private func dataSpan(_ value: xpc_object_t?) -> RawSpan? {
        guard let value, value.isType(XPC_TYPE_DATA), let bytes = xpc_data_get_bytes_ptr(value) else { return nil }
        let span = RawSpan(_unsafeStart: bytes, byteCount: xpc_data_get_length(value))
        return _overrideLifetime(span, borrowing: self)
    }
}

extension XPCArray {
    /// The string at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: String.Type = String.self) -> String? {
        Objects.string(value(index))
    }

    /// Reads or writes the string at the index.
    public subscript(index: Int) -> String? {
        get { Objects.string(value(index)) }
        set { set(index, newValue.map { xpc_string_create($0) }) }
    }
}

extension XPCArray {
    /// The UUID at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: uuid_t.Type = uuid_t.self) -> uuid_t? {
        Objects.uuid(value(index))
    }

    /// Reads or writes the UUID at the index.
    public subscript(index: Int) -> uuid_t? {
        get { Objects.uuid(value(index)) }
        set { set(index, newValue.map(Objects.makeUUID)) }
    }

    /// The uuid_t) -> uuid_t at the index, or the default when there is none or it has another type.
    public subscript(index: Int, as type: uuid_t.Type = uuid_t.self, default defaultValue: @autoclosure () -> uuid_t) -> uuid_t {
        Objects.uuid(value(index)) ?? defaultValue()
    }
}

extension XPCArray {
    /// A duplicate of a file descriptor value, which the caller closes.
    public subscript(index: Int, as type: FileDescriptor.Type = FileDescriptor.self) -> FileDescriptor? {
        fileDescriptor(value(index))
    }

    /// Reads or writes the file descriptor at the index.
    public subscript(index: Int) -> FileDescriptor? {
        get { fileDescriptor(value(index)) }
        set { set(index, newValue.flatMap { xpc_fd_create($0.rawValue) }) }
    }

    /// The  at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: FileDescriptor.Type = FileDescriptor.self,
                     default defaultValue: @autoclosure () -> FileDescriptor) -> FileDescriptor {
        fileDescriptor(value(index)) ?? defaultValue()
    }
}


extension XPCArray {
    /// The dictionary at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: XPCDictionary.Type = XPCDictionary.self) -> XPCDictionary? {
        Objects.dictionary(value(index))
    }

    /// Reads or writes the dictionary at the index.
    public subscript(index: Int) -> XPCDictionary? {
        get { Objects.dictionary(value(index)) }
        set { set(index, newValue?.object) }
    }
}

extension XPCArray {
    /// The array at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: XPCArray.Type = XPCArray.self) -> XPCArray? {
        Objects.array(value(index))
    }

    /// Reads or writes the array at the index.
    public subscript(index: Int) -> XPCArray? {
        get { Objects.array(value(index)) }
        set { set(index, newValue?.object) }
    }

    /// The XPCArray) -> XPCArray at the index, or the default when there is none or it has another type.
    public subscript(index: Int, as type: XPCArray.Type = XPCArray.self, default defaultValue: @autoclosure () -> XPCArray) -> XPCArray {
        Objects.array(value(index)) ?? defaultValue()
    }
}

extension XPCArray {
    /// The endpoint at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: XPCEndpoint.Type = XPCEndpoint.self) -> XPCEndpoint? {
        Objects.endpoint(value(index))
    }

    /// Reads or writes the endpoint at the index.
    public subscript(index: Int) -> XPCEndpoint? {
        get { Objects.endpoint(value(index)) }
        set { set(index, newValue?._endpoint) }
    }

    /// The  at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: XPCEndpoint.Type = XPCEndpoint.self,
                     default defaultValue: @autoclosure () -> XPCEndpoint) -> XPCEndpoint {
        Objects.endpoint(value(index)) ?? defaultValue()
    }
}

extension XPCArray {
    /// The raw XPC object at the index, or nil when there is none or it has another type.
    public subscript(index: Int, as type: any OS_xpc_object.Type = xpc_object_t.self) -> xpc_object_t? {
        value(index)
    }

    /// The value, if it is of the type given.
    public subscript(index: Int, as type: xpc_type_t) -> xpc_object_t? {
        guard let value = value(index), value.isType(type) else { return nil }
        return value
    }

    /// Reads or writes the raw XPC object at the index.
    public subscript(index: Int) -> xpc_object_t? {
        get { value(index) }
        set { set(index, newValue) }
    }
}


extension XPCArray {
    /// Copies every element to the end of the destination array.
    public func copy(into destination: XPCArray) {
        forEach { (_: Int, value: xpc_object_t) in xpc_array_append_value(destination.object, value) }
    }

    /// Whether it holds nothing.
    public var isEmpty: Bool {
        count == 0
    }

    /// The number of entries.
    public var count: Int {
        xpc_array_get_count(object)
    }

    /// Calls the closure on each entry.
    public func forEach(_ body: (_ index: Int, _ value: xpc_object_t) throws -> Void) rethrows {
        var failure: (any Error)?
        try withoutActuallyEscaping(body) { body in
            _ = xpc_array_apply(object) { index, value in
                do {
                    try body(index, value)
                    return true
                } catch {
                    failure = error
                    return false
                }
            }
            if let failure { throw failure }
        }
    }

    /// An array element with its index.
    public typealias IndexValuePair = (index: Int, value: xpc_object_t)

    /// An array element with its index.
    public func forEach(_ body: (IndexValuePair) throws -> Void) rethrows {
        try forEach { (index: Int, value: xpc_object_t) in try body((index: index, value: value)) }
    }

    /// An array element with its index.
    public func map<ReturnType>(_ transform: (IndexValuePair) throws -> ReturnType) rethrows -> [ReturnType] {
        var results: [ReturnType] = []
        try forEach { (index: Int, value: xpc_object_t) in results.append(try transform((index: index, value: value))) }
        return results
    }
}

extension XPCArray: Equatable {
    /// Whether both refer to equal XPC objects.
    public static func == (lhs: XPCArray, rhs: XPCArray) -> Bool {
        xpc_equal(lhs.object, rhs.object)
    }
}

extension XPCArray: Hashable {
    /// Hashes the underlying object.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(xpc_hash(object))
    }
}

extension XPCArray: CustomDebugStringConvertible {
    /// A textual description for debugging.
    public var debugDescription: String {
        Objects.describe(object)
    }
}
