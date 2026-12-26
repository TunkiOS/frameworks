import OpenCLPrivate

// Platforms, devices and contexts. There is no platform, so there is no device to make a context on, and every
// function that takes an object says that it is none. A result is written only when there is one, as on the system.

func refuse(_ failure: Failure) -> Int32 { failure.rawValue }

/// Refuses to make an object.
func refuse(_ failure: Failure, _ error: UnsafeMutablePointer<Int32>?) -> UnsafeMutableRawPointer? {
    error?.pointee = failure.rawValue
    return nil
}

/// What comes of keeping or letting go of a thing where none is allowed.
private func accept(_ object: UnsafeRawPointer?, or failure: Failure) -> Int32 { object == nil ? 0 : failure.rawValue }

/// Lists the platforms. There are none.
@_cdecl("clGetPlatformIDs")
public func getPlatformIDs(_ capacity: UInt32, _ list: UnsafeRawPointer?, _ count: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let failure = Listing(capacity: capacity, hasList: list != nil, hasCount: count != nil).failure(orNone: .platformNotFound)
    if failure == .platformNotFound { count?.pointee = 0 }
    return refuse(failure)
}

/// Tells of a platform. None can be given.
@_cdecl("clGetPlatformInfo")
public func getPlatformInfo(_: UnsafeRawPointer?, _ name: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse((0x900...0x904).contains(name) ? .invalidPlatform : .invalidValue)
}

/// Lists the devices of a kind. There are none.
@_cdecl("clGetDeviceIDs")
public func getDeviceIDs(
    _: UnsafeRawPointer?, _: UInt64, _ capacity: UInt32, _ list: UnsafeRawPointer?, _ count: UnsafeMutablePointer<UInt32>?
) -> Int32 {
    let failure = Listing(capacity: capacity, hasList: list != nil, hasCount: count != nil).failure(orNone: .deviceNotFound)
    if failure == .deviceNotFound { count?.pointee = 0 }
    return refuse(failure)
}

/// Tells of a device. None can be given.
@_cdecl("clGetDeviceInfo")
public func getDeviceInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidDevice)
}

/// Splits a device. None can be given.
@_cdecl("clCreateSubDevices")
public func createSubDevices(
    _: UnsafeRawPointer?, _ properties: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(properties == nil ? .devicePartitionFailed : .invalidDevice)
}

/// Keeps a device. No device is accepted, as on the system.
@_cdecl("clRetainDevice") public func retainDevice(_ device: UnsafeRawPointer?) -> Int32 { accept(device, or: .invalidDevice) }

/// Lets go of a device. No device is accepted, as on the system.
@_cdecl("clReleaseDevice") public func releaseDevice(_ device: UnsafeRawPointer?) -> Int32 { accept(device, or: .invalidDevice) }

/// Makes a context on devices. None can be given.
@_cdecl("clCreateContext")
public func createContext(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidDevice, error)
}

/// Makes a context on the devices of a kind. There are none.
@_cdecl("clCreateContextFromType")
public func createContextFromType(
    _: UnsafeRawPointer?, _ type: UInt64, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(type == 0 ? .invalidValue : .deviceNotFound, error)
}

/// Makes a context and a queue at once. No device can be given.
@_cdecl("clCreateContextAndCommandQueueAPPLE")
public func createContextAndCommandQueue(
    _: UnsafeRawPointer?, _ count: UInt32, _ devices: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt64,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(count == 0 || devices == nil ? .invalidValue : .invalidDevice)
}

/// Keeps a context. None can be given.
@_cdecl("clRetainContext") public func retainContext(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidContext) }

/// Lets go of a context. None can be given.
@_cdecl("clReleaseContext") public func releaseContext(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidContext) }

/// Tells of a context. None can be given.
@_cdecl("clGetContextInfo")
public func getContextInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidContext)
}

/// Tells of a context's OpenGL context. None can be given.
@_cdecl("clGetGLContextInfoAPPLE")
public func getGLContextInfo(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidContext)
}

/// Lists the formats of images in a context. None can be given.
@_cdecl("clGetSupportedImageFormats")
public func getSupportedImageFormats(
    _: UnsafeRawPointer?, _: UInt64, _: UInt32, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidContext)
}

/// Lets the compiler go. There is none, which is as good.
@_cdecl("clUnloadCompiler") public func unloadCompiler() -> Int32 { 0 }

/// Lets a platform's compiler go. There is none, which is as good.
@_cdecl("clUnloadPlatformCompiler") public func unloadPlatformCompiler(_: UnsafeRawPointer?) -> Int32 { 0 }
