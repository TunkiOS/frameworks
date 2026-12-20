import Darwin

// The constants of <xpc/xpc.h> that are macros over the addresses of the
// library's data (the object types, the two booleans, the connection
// errors) or its constant strings, and the helpers the Swift types use to
// read and make objects.

// MARK: Data symbols

@_silgen_name("_xpc_type_connection") private func typeConnection()
@_silgen_name("_xpc_type_endpoint") private func typeEndpoint()
@_silgen_name("_xpc_type_null") private func typeNull()
@_silgen_name("_xpc_type_bool") private func typeBool()
@_silgen_name("_xpc_type_int64") private func typeInt64()
@_silgen_name("_xpc_type_uint64") private func typeUInt64()
@_silgen_name("_xpc_type_double") private func typeDouble()
@_silgen_name("_xpc_type_date") private func typeDate()
@_silgen_name("_xpc_type_data") private func typeData()
@_silgen_name("_xpc_type_string") private func typeString()
@_silgen_name("_xpc_type_uuid") private func typeUUID()
@_silgen_name("_xpc_type_fd") private func typeFD()
@_silgen_name("_xpc_type_shmem") private func typeShmem()
@_silgen_name("_xpc_type_array") private func typeArray()
@_silgen_name("_xpc_type_dictionary") private func typeDictionary()
@_silgen_name("_xpc_type_error") private func typeError()
@_silgen_name("_xpc_type_activity") private func typeActivity()
@_silgen_name("_xpc_type_rich_error") private func typeRichError()
@_silgen_name("_xpc_type_bundle") private func typeBundle()
@_silgen_name("_xpc_type_file_transfer") private func typeFileTransfer()
@_silgen_name("_xpc_type_mach_recv") private func typeMachReceive()
@_silgen_name("_xpc_type_mach_send") private func typeMachSend()
@_silgen_name("_xpc_type_mach_send_once") private func typeMachSendOnce()
@_silgen_name("_xpc_type_pipe") private func typePipe()
@_silgen_name("_xpc_type_pointer") private func typePointer()
@_silgen_name("_xpc_type_serializer") private func typeSerializer()
@_silgen_name("_xpc_type_service") private func typeService()
@_silgen_name("_xpc_type_service_instance") private func typeServiceInstance()

@_silgen_name("_xpc_bool_true") private func boolTrue()
@_silgen_name("_xpc_bool_false") private func boolFalse()
@_silgen_name("_xpc_error_connection_interrupted") private func errorInterrupted()
@_silgen_name("_xpc_error_connection_invalid") private func errorInvalid()
@_silgen_name("_xpc_error_termination_imminent") private func errorTerminationImminent()
@_silgen_name("_xpc_error_peer_code_signing_requirement") private func errorPeerRequirement()
@_silgen_name("_xpc_error_key_description") private func errorKeyDescription()
@_silgen_name("_xpc_event_key_name") private func eventKeyName()

/// A symbol's address.
private func address(_ symbol: @convention(thin) () -> Void) -> OpaquePointer {
    unsafeBitCast(symbol, to: OpaquePointer.self)
}

/// The object at a symbol's address.
private func object(_ symbol: @convention(thin) () -> Void) -> xpc_object_t {
    unsafeBitCast(symbol, to: xpc_object_t.self)
}

/// The string a symbol's constant pointer points to.
private func string(_ symbol: @convention(thin) () -> Void) -> UnsafePointer<CChar> {
    unsafeBitCast(symbol, to: UnsafePointer<UnsafePointer<CChar>>.self).pointee
}

/// The XPC type object for connection values.
public var XPC_TYPE_CONNECTION: xpc_type_t { address(typeConnection) }
/// The XPC type object for endpoint values.
public var XPC_TYPE_ENDPOINT: xpc_type_t { address(typeEndpoint) }
/// The XPC type object for null values.
public var XPC_TYPE_NULL: xpc_type_t { address(typeNull) }
/// The XPC type object for bool values.
public var XPC_TYPE_BOOL: xpc_type_t { address(typeBool) }
/// The XPC type object for int64 values.
public var XPC_TYPE_INT64: xpc_type_t { address(typeInt64) }
/// The XPC type object for uint64 values.
public var XPC_TYPE_UINT64: xpc_type_t { address(typeUInt64) }
/// The XPC type object for double values.
public var XPC_TYPE_DOUBLE: xpc_type_t { address(typeDouble) }
/// The XPC type object for date values.
public var XPC_TYPE_DATE: xpc_type_t { address(typeDate) }
/// The XPC type object for data values.
public var XPC_TYPE_DATA: xpc_type_t { address(typeData) }
/// The XPC type object for string values.
public var XPC_TYPE_STRING: xpc_type_t { address(typeString) }
/// The XPC type object for uuid values.
public var XPC_TYPE_UUID: xpc_type_t { address(typeUUID) }
/// The XPC type object for fd values.
public var XPC_TYPE_FD: xpc_type_t { address(typeFD) }
/// The XPC type object for shmem values.
public var XPC_TYPE_SHMEM: xpc_type_t { address(typeShmem) }
/// The XPC type object for array values.
public var XPC_TYPE_ARRAY: xpc_type_t { address(typeArray) }
/// The XPC type object for dictionary values.
public var XPC_TYPE_DICTIONARY: xpc_type_t { address(typeDictionary) }
/// The XPC type object for error values.
public var XPC_TYPE_ERROR: xpc_type_t { address(typeError) }
/// The XPC type object for activity values.
public var XPC_TYPE_ACTIVITY: xpc_type_t { address(typeActivity) }
/// The XPC type object for rich error values.
public var XPC_TYPE_RICH_ERROR: xpc_type_t { address(typeRichError) }
/// The XPC type object for bundle values.
public var XPC_TYPE_BUNDLE: xpc_type_t { address(typeBundle) }
/// The XPC type object for file transfer values.
public var XPC_TYPE_FILE_TRANSFER: xpc_type_t { address(typeFileTransfer) }
/// The XPC type object for mach recv values.
public var XPC_TYPE_MACH_RECV: xpc_type_t { address(typeMachReceive) }
/// The XPC type object for mach send values.
public var XPC_TYPE_MACH_SEND: xpc_type_t { address(typeMachSend) }
/// The XPC type object for mach send once values.
public var XPC_TYPE_MACH_SEND_ONCE: xpc_type_t { address(typeMachSendOnce) }
/// The XPC type object for pipe values.
public var XPC_TYPE_PIPE: xpc_type_t { address(typePipe) }
/// The XPC type object for pointer values.
public var XPC_TYPE_POINTER: xpc_type_t { address(typePointer) }
/// The XPC type object for serializer values.
public var XPC_TYPE_SERIALIZER: xpc_type_t { address(typeSerializer) }
/// The XPC type object for service values.
public var XPC_TYPE_SERVICE: xpc_type_t { address(typeService) }
/// The XPC type object for service instance values.
public var XPC_TYPE_SERVICE_INSTANCE: xpc_type_t { address(typeServiceInstance) }

/// The key under which an error object stores its description.
public var XPC_ERROR_KEY_DESCRIPTION: UnsafePointer<CChar> { string(errorKeyDescription) }
/// The key under which an event stores its name.
public var XPC_EVENT_KEY_NAME: UnsafePointer<CChar> { string(eventKeyName) }

/// The shared true object.
public var XPC_BOOL_TRUE: xpc_object_t { object(boolTrue) }
/// The shared false object.
public var XPC_BOOL_FALSE: xpc_object_t { object(boolFalse) }

/// XPC_ARRAY_APPEND, (size_t)-1: the index that appends.
public var XPC_ARRAY_APPEND: size_t { -1 }

/// The error a connection delivers when it was interrupted and may be reused.
public var XPC_ERROR_CONNECTION_INTERRUPTED: xpc_object_t { object(errorInterrupted) }
/// The error a connection delivers when it can no longer be used.
public var XPC_ERROR_CONNECTION_INVALID: xpc_object_t { object(errorInvalid) }
/// The error delivered when the process is about to be terminated.
public var XPC_ERROR_TERMINATION_IMMINENT: xpc_object_t { object(errorTerminationImminent) }
/// The error delivered when a peer failed the code signing requirement.
public var XPC_ERROR_PEER_CODE_SIGNING_REQUIREMENT: xpc_object_t { object(errorPeerRequirement) }

// MARK: Reference counting

/// Retains an object, for C code that releases it; Swift code needs
/// neither.
public func xpc_retain(_ object: xpc_object_t) -> xpc_object_t {
    _ = Unmanaged.passUnretained(object as AnyObject).retain()
    return object
}

/// Releases a reference to the object.
public func xpc_release(_ object: xpc_object_t) {
    Unmanaged.passUnretained(object as AnyObject).release()
}

// MARK: Reading and making objects

extension OS_xpc_object {
    /// Whether the object is of the type given.
    internal func isType(_ type: xpc_type_t) -> Bool {
        xpc_get_type(self) == type
    }
}

/// An object's value, as Swift reads it.
internal enum Objects {
    static func bool(_ object: xpc_object_t?) -> Bool? {
        guard let object, object.isType(XPC_TYPE_BOOL) else { return nil }
        return xpc_bool_get_value(object)
    }

    static func integer<T: BinaryInteger>(_ object: xpc_object_t?, as type: T.Type) -> T? {
        guard let object else { return nil }
        if object.isType(XPC_TYPE_INT64) { return T(exactly: xpc_int64_get_value(object)) }
        if object.isType(XPC_TYPE_UINT64) { return T(exactly: xpc_uint64_get_value(object)) }
        return nil
    }

    static func floatingPoint<T: BinaryFloatingPoint>(_ object: xpc_object_t?, as type: T.Type) -> T? {
        guard let object, object.isType(XPC_TYPE_DOUBLE) else { return nil }
        return T(xpc_double_get_value(object))
    }

    static func string(_ object: xpc_object_t?) -> String? {
        guard let object, object.isType(XPC_TYPE_STRING), let chars = xpc_string_get_string_ptr(object) else { return nil }
        return String(cString: chars)
    }

    static func uuid(_ object: xpc_object_t?) -> uuid_t? {
        guard let object, object.isType(XPC_TYPE_UUID), let bytes = xpc_uuid_get_bytes(object) else { return nil }
        var uuid: uuid_t = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        withUnsafeMutableBytes(of: &uuid) { $0.copyMemory(from: UnsafeRawBufferPointer(start: bytes, count: 16)) }
        return uuid
    }

    static func makeUUID(_ uuid: uuid_t) -> xpc_object_t {
        withUnsafeBytes(of: uuid) { xpc_uuid_create($0.bindMemory(to: UInt8.self).baseAddress!) }
    }

    static func dictionary(_ object: xpc_object_t?) -> XPCDictionary? {
        guard let object, object.isType(XPC_TYPE_DICTIONARY) else { return nil }
        return XPCDictionary(object)
    }

    static func array(_ object: xpc_object_t?) -> XPCArray? {
        guard let object, object.isType(XPC_TYPE_ARRAY) else { return nil }
        return XPCArray(object)
    }

    static func endpoint(_ object: xpc_object_t?) -> XPCEndpoint? {
        guard let object, object.isType(XPC_TYPE_ENDPOINT) else { return nil }
        return XPCEndpoint(object)
    }

    /// The object's description, from xpc_copy_description.
    static func describe(_ object: xpc_object_t) -> String {
        let description = xpc_copy_description(object)
        defer { free(description) }
        return String(cString: description)
    }
}
