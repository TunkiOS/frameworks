#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <CoreVideo/CVBase.h>

/// How a function went.
typedef int32_t CVReturn;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : CVReturn {
    /// It did what was asked.
    kCVReturnSuccess = 0,
    /// The first of the errors.
    kCVReturnFirst = -6660,
    /// It failed for a reason that has no number of its own.
    kCVReturnError = kCVReturnFirst,
    /// An argument is missing or wrong.
    kCVReturnInvalidArgument = -6661,
    /// There is no memory for it, or it can't be laid out.
    kCVReturnAllocationFailed = -6662,
    /// This isn't supported.
    kCVReturnUnsupported = -6663,
    /// There is no such display.
    kCVReturnInvalidDisplay = -6670,
    /// The link has been started already.
    kCVReturnDisplayLinkAlreadyRunning = -6671,
    /// The link hasn't been started.
    kCVReturnDisplayLinkNotRunning = -6672,
    /// The link has nothing to call.
    kCVReturnDisplayLinkCallbacksNotSet = -6673,
    /// The format isn't known, or not one for this.
    kCVReturnInvalidPixelFormat = -6680,
    /// The size isn't one a buffer can have.
    kCVReturnInvalidSize = -6681,
    /// The attributes of the buffer are wrong or too few.
    kCVReturnInvalidPixelBufferAttributes = -6682,
    /// OpenGL can't use the buffer.
    kCVReturnPixelBufferNotOpenGLCompatible = -6683,
    /// Metal can't use the buffer.
    kCVReturnPixelBufferNotMetalCompatible = -6684,
    /// The pool has as many buffers in use as were allowed.
    kCVReturnWouldExceedAllocationThreshold = -6689,
    /// There is no memory for the pool.
    kCVReturnPoolAllocationFailed = -6690,
    /// The attributes of the pool are wrong.
    kCVReturnInvalidPoolAttributes = -6691,
    /// It may go well another time.
    kCVReturnRetry = -6692,
    /// The last of the errors.
    kCVReturnLast = -6699
};
#else

enum _CVReturn {
    /// It did what was asked.
    kCVReturnSuccess = 0,
    /// The first of the errors.
    kCVReturnFirst = -6660,
    /// It failed for a reason that has no number of its own.
    kCVReturnError = kCVReturnFirst,
    /// An argument is missing or wrong.
    kCVReturnInvalidArgument = -6661,
    /// There is no memory for it, or it can't be laid out.
    kCVReturnAllocationFailed = -6662,
    /// This isn't supported.
    kCVReturnUnsupported = -6663,
    /// There is no such display.
    kCVReturnInvalidDisplay = -6670,
    /// The link has been started already.
    kCVReturnDisplayLinkAlreadyRunning = -6671,
    /// The link hasn't been started.
    kCVReturnDisplayLinkNotRunning = -6672,
    /// The link has nothing to call.
    kCVReturnDisplayLinkCallbacksNotSet = -6673,
    /// The format isn't known, or not one for this.
    kCVReturnInvalidPixelFormat = -6680,
    /// The size isn't one a buffer can have.
    kCVReturnInvalidSize = -6681,
    /// The attributes of the buffer are wrong or too few.
    kCVReturnInvalidPixelBufferAttributes = -6682,
    /// OpenGL can't use the buffer.
    kCVReturnPixelBufferNotOpenGLCompatible = -6683,
    /// Metal can't use the buffer.
    kCVReturnPixelBufferNotMetalCompatible = -6684,
    /// The pool has as many buffers in use as were allowed.
    kCVReturnWouldExceedAllocationThreshold = -6689,
    /// There is no memory for the pool.
    kCVReturnPoolAllocationFailed = -6690,
    /// The attributes of the pool are wrong.
    kCVReturnInvalidPoolAttributes = -6691,
    /// It may go well another time.
    kCVReturnRetry = -6692,
    /// The last of the errors.
    kCVReturnLast = -6699
};
#endif

#ifdef __cplusplus
}
#endif
