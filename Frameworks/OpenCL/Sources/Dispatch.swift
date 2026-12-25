import Foundation
import OpenCLPrivate

// The functions of gcl.h and gcl_priv.h, OpenCL through dispatch queues, and those that log. Without a device there is
// no queue and no memory of one; what needs none works.

/// An extension's function by its name. Those of the standard itself aren't given.
private func extensionFunction(_ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer? {
    guard let name else { return nil }
    let text = String(cString: name)
    guard text.hasPrefix("cl"), text.hasSuffix("APPLE") || text.hasSuffix("KHR") else { return nil }
    // The library this very function is in, whatever others with these names are loaded.
    var info = Dl_info()
    guard dladdr(#dsohandle, &info) != 0, let path = info.dli_fname, let library = dlopen(path, RTLD_LAZY | RTLD_NOLOAD) else { return nil }
    defer { dlclose(library) }
    return dlsym(library, name)
}

/// An extension's function by its name.
@_cdecl("clGetExtensionFunctionAddress")
public func getExtensionFunctionAddress(_ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer? {
    extensionFunction(name)
}

/// An extension's function by its name, for any platform.
@_cdecl("clGetExtensionFunctionAddressForPlatform")
public func getExtensionFunctionAddressForPlatform(
    _: UnsafeRawPointer?, _ name: UnsafePointer<CChar>?
) -> UnsafeMutableRawPointer? {
    extensionFunction(name)
}

// MARK: Logging

/// Writes a message of a context to the standard error. It is made to be given to clCreateContext.
@_cdecl("clLogMessagesToStderrAPPLE")
public func logMessagesToStderr(_ message: UnsafePointer<CChar>?, _: UnsafeRawPointer?, _: Int, _: UnsafeRawPointer?) {
    if let message { fputs(String(cString: message) + "\n", stderr) }
}

/// Writes a message of a context to the standard output. It is made to be given to clCreateContext.
@_cdecl("clLogMessagesToStdoutAPPLE")
public func logMessagesToStdout(_ message: UnsafePointer<CChar>?, _: UnsafeRawPointer?, _: Int, _: UnsafeRawPointer?) {
    if let message { fputs(String(cString: message) + "\n", stdout) }
}

/// Writes a message of a context to the system's log. It is made to be given to clCreateContext.
@_cdecl("clLogMessagesToSystemLogAPPLE")
public func logMessagesToSystemLog(_ message: UnsafePointer<CChar>?, _: UnsafeRawPointer?, _: Int, _: UnsafeRawPointer?) {
    if let message { NSLog("%@", String(cString: message)) }
}

/// Writes a line of one of the gcl_log functions where CL_LOG_ERRORS says, or nowhere.
@_cdecl("_OpenCLLog") func log(_ kind: Int32, _ hasError: Bool, _ error: Int32, _ message: UnsafePointer<CChar>) {
    let kinds: [LogLine.Kind] = [.warning, .error, .fatal]
    let line = LogLine(kind: kinds[Int(kind)], message: String(cString: message), error: hasError ? error : nil).text
    switch LogTarget(ProcessInfo.processInfo.environment["CL_LOG_ERRORS"]) {
    case .output: fputs(line + "\n", stdout)
    case .errors: fputs(line + "\n", stderr)
    case .system: NSLog("%@", line)
    case nil: break
    }
}

// MARK: Queues and memory

/// Makes a dispatch queue for a device. There is none.
@_cdecl("gcl_create_dispatch_queue")
public func createDispatchQueue(_: UInt64, _: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

/// A dispatch queue's device. There is none.
@_cdecl("gcl_get_device_id_with_dispatch_queue")
public func getDeviceIdWithDispatchQueue(_: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

/// The context of the dispatch queues. There is none.
@_cdecl("gcl_get_context") public func getContext() -> UnsafeMutableRawPointer? { nil }

/// Shares objects with OpenGL. There are none.
@_cdecl("gcl_gl_set_sharegroup") public func glSetSharegroup(_: UnsafeRawPointer?) {}

/// Makes memory of a device. There is none.
@_cdecl("gcl_malloc") public func malloc(_: Int, _: UnsafeRawPointer?, _: UInt64) -> UnsafeMutableRawPointer? { nil }

/// Frees memory of a device. None can be given.
@_cdecl("gcl_free") public func free(_: UnsafeRawPointer?) {}

/// Maps memory of a device. None can be given.
@_cdecl("gcl_map_ptr") public func mapPtr(_: UnsafeRawPointer?, _: UInt64, _: Int) -> UnsafeMutableRawPointer? { nil }

/// Maps an image. None can be given.
@_cdecl("gcl_map_image")
public func mapImage(_: UnsafeRawPointer?, _: UInt64, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

/// Ends a mapping. There is none.
@_cdecl("gcl_unmap") public func unmap(_: UnsafeRawPointer?) {}

/// The buffer behind memory of a device. There is none.
@_cdecl("gcl_create_buffer_from_ptr") public func createBufferFromPtr(_: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { nil }

/// Makes memory of a buffer of OpenGL. There is no device for it.
@_cdecl("gcl_gl_create_ptr_from_buffer") public func glCreatePtrFromBuffer(_: UInt32) -> UnsafeMutableRawPointer? { nil }

/// Has a function called when an object goes. None can be given.
@_cdecl("gcl_set_finalizer") public func setFinalizer(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) {}

/// Copies memory. All of it is the program's, as no device has any.
@_cdecl("gcl_memcpy")
public func memcpy(_ target: UnsafeMutableRawPointer?, _ source: UnsafeRawPointer?, _ size: Int) {
    if let target, let source { memmove(target, source, size) }
}

/// Copies a box of memory. All of it is the program's, as no device has any.
@_cdecl("gcl_memcpy_rect")
public func memcpyRect(
    _ target: UnsafeMutableRawPointer?, _ source: UnsafeRawPointer?, _ targetOrigin: UnsafePointer<Int>?,
    _ sourceOrigin: UnsafePointer<Int>?, _ region: UnsafePointer<Int>?, _ targetRow: Int, _ targetSlice: Int, _ sourceRow: Int,
    _ sourceSlice: Int
) {
    guard let target, let source, let targetOrigin, let sourceOrigin, let region else { return }
    let box = Box(width: region[0], height: region[1], depth: region[2])
    let to = Layout(origin: (targetOrigin[0], targetOrigin[1], targetOrigin[2]), rowPitch: targetRow, slicePitch: targetSlice)
    let from = Layout(origin: (sourceOrigin[0], sourceOrigin[1], sourceOrigin[2]), rowPitch: sourceRow, slicePitch: sourceSlice)
    box.forEachRow(from: from, to: to) { memmove(target + $1, source + $0, box.width) }
}

// MARK: Images

/// Makes an image. There is no device for it.
@_cdecl("gcl_create_image")
public func createImage(_: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

/// Makes an image of a texture of OpenGL. There is no device for it.
@_cdecl("gcl_gl_create_image_from_texture")
public func glCreateImageFromTexture(_: UInt32, _: Int32, _: UInt32) -> UnsafeMutableRawPointer? {
    nil
}

/// Makes an image of a render buffer of OpenGL. There is no device for it.
@_cdecl("gcl_gl_create_image_from_renderbuffer")
public func glCreateImageFromRenderbuffer(_: UInt32) -> UnsafeMutableRawPointer? {
    nil
}

/// Keeps an image. None can be given.
@_cdecl("gcl_retain_image") public func retainImage(_: UnsafeRawPointer?) {}

/// Lets go of an image. None can be given.
@_cdecl("gcl_release_image") public func releaseImage(_: UnsafeRawPointer?) {}

/// Lists the formats of images on a device. There are none.
@_cdecl("gcl_get_supported_image_formats")
public func getSupportedImageFormats(
    _: UnsafeRawPointer?, _: UInt32, _: UInt32, _: UnsafeRawPointer?, _ count: UnsafeMutablePointer<UInt32>?
) {
    count?.pointee = 0
}

/// Copies between images. None can be given.
@_cdecl("gcl_copy_image")
public func copyImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) {

}

/// Copies memory to an image. None can be given.
@_cdecl("gcl_copy_ptr_to_image")
public func copyPtrToImage(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) {

}

/// Copies an image to memory. None can be given.
@_cdecl("gcl_copy_image_to_ptr")
public func copyImageToPtr(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) {

}

// MARK: Kernels

/// Learns of a program's kernels. Code that Xcode generates calls this as the program loads, so it can't fail; the
/// kernels are never run.
@_cdecl("gclRegisterBlockKernelMap") public func registerBlockKernelMap(_: UnsafeRawPointer?) {}

/// Builds a program from a file. There is no device for it.
@_cdecl("gclBuildProgramAPPLE")
public func buildProgram(_: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.deviceNotFound)
}

/// Builds a program that was compiled before. There is no device for it.
@_cdecl("gclBuildProgramBinaryAPPLE")
public func buildProgramBinary(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.deviceNotFound)
}

/// The kernel behind a block. There is none.
@_cdecl("gcl_create_kernel_from_block")
public func createKernelFromBlock(_: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    nil
}

/// Tells how a block runs on a device. There is none, so nothing is written.
@_cdecl("gcl_get_kernel_block_workgroup_info")
public func getKernelBlockWorkgroupInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) {

}

/// Makes room for the arguments of a kernel. None can be given, so there is none.
@_cdecl("gclCreateArgsAPPLE")
public func createArgs(_: UnsafeRawPointer?, _ arguments: UnsafeMutableRawPointer?) {
    arguments?.initializeMemory(as: UInt8.self, repeating: 0, count: 3 * MemoryLayout<UInt>.size)
}

/// Frees the room for arguments. There is none.
@_cdecl("gclDeleteArgsAPPLE") public func deleteArgs(_: UnsafeRawPointer?, _: UnsafeRawPointer?) {}

/// Sets a kernel's argument. None can be given.
@_cdecl("gclSetKernelArgAPPLE")
public func setKernelArg(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Sets a kernel's argument to memory. None can be given.
@_cdecl("gclSetKernelArgMemAPPLE")
public func setKernelArgMem(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Sets a kernel's argument to a sampler. None can be given.
@_cdecl("gclSetKernelArgSamplerAPPLE")
public func setKernelArgSampler(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidKernel)
}

/// Runs a kernel over a range. None can be given.
@_cdecl("gclExecKernelAPPLE")
public func execKernel(_: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidKernel)
}

/// Lets go of a sampler. None can be given.
@_cdecl("gclReleaseSampler") public func releaseBlockSampler(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidSampler) }

// MARK: Timers

/// Starts a timer, which is the time now.
@_cdecl("gcl_start_timer") public func startTimer() -> UInt64 { DispatchTime.now().uptimeNanoseconds }

/// The seconds since a timer was started.
@_cdecl("gcl_stop_timer")
public func stopTimer(_ start: UInt64) -> Double {
    Double(DispatchTime.now().uptimeNanoseconds &- start) / 1e9
}
