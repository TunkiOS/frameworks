#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stddef.h>
#include <stdint.h>

/// A Metal buffer in the memory of a picture.
typedef CVBufferRef CVMetalBufferRef;

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of these buffers.
__attribute__((visibility("default"))) extern CFTypeID CVMetalBufferGetTypeID(void) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#ifdef __OBJC__
@protocol MTLBuffer;
/// The Metal buffer.
__attribute__((visibility("default"))) extern id<MTLBuffer> _Nullable CVMetalBufferGetBuffer(CVMetalBufferRef _Nonnull buffer) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#endif

#ifdef __cplusplus
}
#endif
