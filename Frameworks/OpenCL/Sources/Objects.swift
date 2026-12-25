import OpenCLPrivate

// Memory, programs, kernels, queues and events: what is made in a context. No context can be given.

// MARK: Memory

/// Makes a buffer.
@_cdecl("clCreateBuffer")
public func createBuffer(
    _: UnsafeRawPointer?, _: UInt64, _: Int, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a buffer that is part of another. None can be given.
@_cdecl("clCreateSubBuffer")
public func createSubBuffer(
    _: UnsafeRawPointer?, _: UInt64, _: UInt32, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidMemoryObject, error)
}

/// Makes an image.
@_cdecl("clCreateImage")
public func createImage(
    _: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a flat image.
@_cdecl("clCreateImage2D")
public func createImage2D(
    _: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image with depth.
@_cdecl("clCreateImage3D")
public func createImage3D(
    _: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: Int, _: Int, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image of a surface.
@_cdecl("clCreateImageFromIOSurface2DAPPLE")
public func createImageFromIOSurface2D(
    _: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: Int, _: Int, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image of a surface, or of a plane of one.
@_cdecl("clCreateImageFromIOSurfaceWithPropertiesAPPLE")
public func createImageFromIOSurfaceWithProperties(
    _: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a buffer of one of OpenGL.
@_cdecl("clCreateFromGLBuffer")
public func createFromGLBuffer(
    _: UnsafeRawPointer?, _: UInt64, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image of a render buffer of OpenGL.
@_cdecl("clCreateFromGLRenderbuffer")
public func createFromGLRenderbuffer(
    _: UnsafeRawPointer?, _: UInt64, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image of a texture of OpenGL.
@_cdecl("clCreateFromGLTexture")
public func createFromGLTexture(
    _: UnsafeRawPointer?, _: UInt64, _ target: UInt32, _: Int32, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(target == 0 ? .invalidValue : .invalidContext, error)
}

/// Makes an image of a flat texture of OpenGL.
@_cdecl("clCreateFromGLTexture2D")
public func createFromGLTexture2D(
    _: UnsafeRawPointer?, _: UInt64, _: UInt32, _: Int32, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an image of a texture of OpenGL with depth.
@_cdecl("clCreateFromGLTexture3D")
public func createFromGLTexture3D(
    _: UnsafeRawPointer?, _: UInt64, _ target: UInt32, _: Int32, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(target == 0 ? .invalidValue : .invalidContext, error)
}

/// Makes a sampler, which says how images are read.
@_cdecl("clCreateSampler")
public func createSampler(
    _: UnsafeRawPointer?, _: UInt32, _: UInt32, _: UInt32, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Keeps a buffer or image. None can be given.
@_cdecl("clRetainMemObject") public func retainMemObject(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidMemoryObject) }

/// Lets go of a buffer or image. None can be given.
@_cdecl("clReleaseMemObject") public func releaseMemObject(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidMemoryObject) }

/// Tells of a buffer or image. None can be given.
@_cdecl("clGetMemObjectInfo")
public func getMemObjectInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Tells of an image. None can be given.
@_cdecl("clGetImageInfo")
public func getImageInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Tells what of OpenGL a buffer or image was made of. None can be given.
@_cdecl("clGetGLObjectInfo")
public func getGLObjectInfo(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Tells of the texture an image was made of. None can be given.
@_cdecl("clGetGLTextureInfo")
public func getGLTextureInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Has a function called when a buffer or image goes. None can be given.
@_cdecl("clSetMemObjectDestructorCallback")
public func setMemObjectDestructorCallback(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Has a function called when a buffer or image goes. None can be given.
@_cdecl("clSetMemObjectDestructorAPPLE")
public func setMemObjectDestructor(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidMemoryObject)
}

/// Keeps a sampler. None can be given.
@_cdecl("clRetainSampler") public func retainSampler(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidSampler) }

/// Lets go of a sampler. None can be given.
@_cdecl("clReleaseSampler") public func releaseSampler(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidSampler) }

/// Tells of a sampler. None can be given.
@_cdecl("clGetSamplerInfo")
public func getSamplerInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidSampler)
}

// MARK: Programs

/// Makes a program of its source.
@_cdecl("clCreateProgramWithSource")
public func createProgramWithSource(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a program that was compiled before.
@_cdecl("clCreateProgramWithBinary")
public func createProgramWithBinary(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a program of a device's own kernels.
@_cdecl("clCreateProgramWithBuiltInKernels")
public func createProgramWithBuiltInKernels(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a program, builds it and makes its kernels.
@_cdecl("clCreateProgramAndKernelsWithSourceAPPLE")
public func createProgramAndKernelsWithSource(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidContext)
}

/// Makes one program of several. No device can be given.
@_cdecl("clLinkProgram")
public func linkProgram(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidDevice, error)
}

/// Keeps a program. No program is accepted, as on the system.
@_cdecl("clRetainProgram")
public func retainProgram(_ program: UnsafeRawPointer?) -> Int32 {
    program == nil ? 0 : refuse(.invalidProgram)
}

/// Lets go of a program. No program is accepted, as on the system.
@_cdecl("clReleaseProgram")
public func releaseProgram(_ program: UnsafeRawPointer?) -> Int32 {
    program == nil ? 0 : refuse(.invalidProgram)
}

/// Compiles and links a program. None can be given.
@_cdecl("clBuildProgram")
public func buildProgram(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidProgram)
}

/// Compiles a program. None can be given.
@_cdecl("clCompileProgram")
public func compileProgram(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidProgram)
}

/// Tells of a program. None can be given.
@_cdecl("clGetProgramInfo")
public func getProgramInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidProgram)
}

/// Tells how building a program went. None can be given.
@_cdecl("clGetProgramBuildInfo")
public func getProgramBuildInfo(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidProgram)
}

/// Makes all kernels of a program. None can be given.
@_cdecl("clCreateKernelsInProgram")
public func createKernelsInProgram(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidProgram)
}

// MARK: Kernels

/// Makes a kernel of a program's function. No program can be given.
@_cdecl("clCreateKernel")
public func createKernel(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidProgram, error)
}

/// Keeps a kernel. None can be given.
@_cdecl("clRetainKernel") public func retainKernel(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidKernel) }

/// Lets go of a kernel. None can be given.
@_cdecl("clReleaseKernel") public func releaseKernel(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidKernel) }

/// Tells of a kernel. None can be given.
@_cdecl("clGetKernelInfo")
public func getKernelInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Tells of a kernel's argument. None can be given.
@_cdecl("clGetKernelArgInfo")
public func getKernelArgInfo(
    _: UnsafeRawPointer?, _: UInt32, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidKernel)
}

/// Tells how a kernel runs on a device. None can be given.
@_cdecl("clGetKernelWorkGroupInfo")
public func getKernelWorkGroupInfo(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidKernel)
}

/// Sets a kernel's argument by its place. None can be given.
@_cdecl("clSetKernelArg")
public func setKernelArg(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Sets a kernel's argument by its name. None can be given.
@_cdecl("clSetKernelArgByNameAPPLE")
public func setKernelArgByName(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Sets a kernel's arguments from a list of sizes and values, which isn't read. None can be given.
@_cdecl("clSetKernelArgsVaListAPPLE")
public func setKernelArgsVaList(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Makes a graph of kernels. There is no context for one.
@_cdecl("clCreateDAGAPPLE") public func createDAG(_: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { nil }

/// Lets go of a graph of kernels. There is none.
@_cdecl("clReleaseDAGAPPLE") public func releaseDAG(_: UnsafeRawPointer?) {}

/// Adds a kernel to a graph. There is no graph, and so no node.
@_cdecl("clGetDAGNodeAPPLE")
public func getDAGNode(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32
) -> Int32 {
    -1
}

/// Makes a kernel of a graph. There is none.
@_cdecl("clCreateKernelFromDAGAPPLE")
public func createKernelFromDAG(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

// MARK: Events

/// Makes an event that the program itself completes.
@_cdecl("clCreateUserEvent")
public func createUserEvent(_: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes an event of a fence of OpenGL.
@_cdecl("clCreateEventFromGLsyncKHR")
public func createEventFromGLsync(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Waits for events. None can be given.
@_cdecl("clWaitForEvents")
public func waitForEvents(_ count: UInt32, _ events: UnsafeRawPointer?) -> Int32 {
    refuse(count == 0 || events == nil ? .invalidValue : .invalidEvent)
}

/// Keeps an event. None can be given.
@_cdecl("clRetainEvent") public func retainEvent(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidEvent) }

/// Lets go of an event. None can be given.
@_cdecl("clReleaseEvent") public func releaseEvent(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidEvent) }

/// Tells of an event. None can be given.
@_cdecl("clGetEventInfo")
public func getEventInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidEvent)
}

/// Tells when an event happened. None can be given.
@_cdecl("clGetEventProfilingInfo")
public func getEventProfilingInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidEvent)
}

/// Has a function called when an event comes to a state. None can be given.
@_cdecl("clSetEventCallback")
public func setEventCallback(_: UnsafeRawPointer?, _: Int32, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidEvent)
}

/// Completes an event of the program. None can be given.
@_cdecl("clSetUserEventStatus") public func setUserEventStatus(_: UnsafeRawPointer?, _: Int32) -> Int32 { refuse(.invalidEvent) }
