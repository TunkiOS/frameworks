import OpenCLPrivate

// Command queues, and what is put in them. No queue can be given, so nothing is done and no event is made.

/// Makes a queue. No context can be given.
@_cdecl("clCreateCommandQueue")
public func createCommandQueue(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt64, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Makes a queue, with a priority. No context can be given.
@_cdecl("clCreateCommandQueueWithPropertiesAPPLE")
public func createCommandQueueWithProperties(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidContext, error)
}

/// Keeps a queue.
@_cdecl("clRetainCommandQueue") public func retainCommandQueue(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidCommandQueue) }

/// Lets go of a queue.
@_cdecl("clReleaseCommandQueue") public func releaseCommandQueue(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidCommandQueue) }

/// Tells of a queue.
@_cdecl("clGetCommandQueueInfo")
public func getCommandQueueInfo(_: UnsafeRawPointer?, _: UInt32, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Has the device start on what is queued.
@_cdecl("clFlush") public func flush(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidCommandQueue) }

/// Waits for all that is queued.
@_cdecl("clFinish") public func finish(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidCommandQueue) }

/// Reads a buffer.
@_cdecl("clEnqueueReadBuffer")
public func enqueueReadBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: Int, _: Int, _: UnsafeRawPointer?, _: UInt32,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Reads a box of a buffer.
@_cdecl("clEnqueueReadBufferRect")
public func enqueueReadBufferRect(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: Int, _: Int, _: Int, _: Int, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Writes to a buffer.
@_cdecl("clEnqueueWriteBuffer")
public func enqueueWriteBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: Int, _: Int, _: UnsafeRawPointer?, _: UInt32,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Writes to a box of a buffer.
@_cdecl("clEnqueueWriteBufferRect")
public func enqueueWriteBufferRect(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: Int, _: Int, _: Int, _: Int, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Fills a buffer with a pattern.
@_cdecl("clEnqueueFillBuffer")
public func enqueueFillBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Copies between buffers.
@_cdecl("clEnqueueCopyBuffer")
public func enqueueCopyBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Copies a box between buffers.
@_cdecl("clEnqueueCopyBufferRect")
public func enqueueCopyBufferRect(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: Int, _: Int, _: Int, _: Int, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Reads an image.
@_cdecl("clEnqueueReadImage")
public func enqueueReadImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: Int,
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Writes to an image.
@_cdecl("clEnqueueWriteImage")
public func enqueueWriteImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: Int,
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Fills an image with a color.
@_cdecl("clEnqueueFillImage")
public func enqueueFillImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Copies between images.
@_cdecl("clEnqueueCopyImage")
public func enqueueCopyImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Copies an image to a buffer.
@_cdecl("clEnqueueCopyImageToBuffer")
public func enqueueCopyImageToBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int,
    _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Copies a buffer to an image.
@_cdecl("clEnqueueCopyBufferToImage")
public func enqueueCopyBufferToImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Ends the mapping of a buffer or image.
@_cdecl("clEnqueueUnmapMemObject")
public func enqueueUnmapMemObject(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Moves buffers and images to a device.
@_cdecl("clEnqueueMigrateMemObjects")
public func enqueueMigrateMemObjects(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UInt64, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Runs a function of the program in a queue.
@_cdecl("clEnqueueNativeKernel")
public func enqueueNativeKernel(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: Int, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Makes an event for what was queued before.
@_cdecl("clEnqueueMarker")
public func enqueueMarker(_: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Makes an event for others, or for what was queued before.
@_cdecl("clEnqueueMarkerWithWaitList")
public func enqueueMarkerWithWaitList(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Holds what comes after until what came before is done.
@_cdecl("clEnqueueBarrier") public func enqueueBarrier(_: UnsafeRawPointer?) -> Int32 { refuse(.invalidCommandQueue) }

/// Holds what comes after until events are done.
@_cdecl("clEnqueueBarrierWithWaitList")
public func enqueueBarrierWithWaitList(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Holds what comes after until events are done.
@_cdecl("clEnqueueWaitForEvents")
public func enqueueWaitForEvents(_: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Takes objects over from OpenGL.
@_cdecl("clEnqueueAcquireGLObjects")
public func enqueueAcquireGLObjects(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Gives objects back to OpenGL.
@_cdecl("clEnqueueReleaseGLObjects")
public func enqueueReleaseGLObjects(
    _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidCommandQueue)
}

/// Runs a kernel over a range. The kernel is what is found wrong first.
@_cdecl("clEnqueueNDRangeKernel")
public func enqueueNDRangeKernel(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidKernel)
}

/// Runs a kernel once. The kernel is what is found wrong first.
@_cdecl("clEnqueueTask")
public func enqueueTask(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?
) -> Int32 {
    refuse(.invalidKernel)
}

/// Maps a buffer into memory.
@_cdecl("clEnqueueMapBuffer")
public func enqueueMapBuffer(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UInt64, _: Int, _: Int, _: UInt32, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidCommandQueue, error)
}

/// Maps an image into memory.
@_cdecl("clEnqueueMapImage")
public func enqueueMapImage(
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UInt64, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _: UnsafeRawPointer?, _: UnsafeRawPointer?, _: UInt32, _: UnsafeRawPointer?, _: UnsafeRawPointer?,
    _ error: UnsafeMutablePointer<Int32>?
) -> UnsafeMutableRawPointer? {
    refuse(.invalidCommandQueue, error)
}
