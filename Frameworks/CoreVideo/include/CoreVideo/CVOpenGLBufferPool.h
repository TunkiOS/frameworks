#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVOpenGLBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVOpenGLBufferPool;
typedef struct __CVOpenGLBufferPool *CVOpenGLBufferPoolRef;
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferPoolMinimumBufferCountKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferPoolMaximumBufferAgeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLBufferPoolGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVOpenGLBufferPoolRef _Nullable CVOpenGLBufferPoolRetain(CVOpenGLBufferPoolRef _Nullable openGLBufferPool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern void CVOpenGLBufferPoolRelease(__attribute__((cf_consumed)) CVOpenGLBufferPoolRef _Nullable openGLBufferPool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable openGLBufferAttributes, __attribute__((cf_returns_retained)) CVOpenGLBufferPoolRef _Nullable * _Nonnull poolOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CVOpenGLBufferPoolGetAttributes(CVOpenGLBufferPoolRef _Nonnull pool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CVOpenGLBufferPoolGetOpenGLBufferAttributes(CVOpenGLBufferPoolRef _Nonnull pool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferPoolCreateOpenGLBuffer(CFAllocatorRef _Nullable allocator, CVOpenGLBufferPoolRef _Nonnull openGLBufferPool, __attribute__((cf_returns_retained)) CVOpenGLBufferRef _Nullable * _Nonnull openGLBufferOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
