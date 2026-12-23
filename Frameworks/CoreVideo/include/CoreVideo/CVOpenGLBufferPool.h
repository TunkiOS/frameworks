#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVOpenGLBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVOpenGLBufferPool;
/// What makes OpenGL buffers that are alike.
typedef struct __CVOpenGLBufferPool *CVOpenGLBufferPoolRef;
/// How many buffers a pool keeps at least.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferPoolMinimumBufferCountKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// How many seconds a pool keeps a buffer that isn't used.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferPoolMaximumBufferAgeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The Core Foundation type of these pools.
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLBufferPoolGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Keeps a pool, and returns it.
__attribute__((visibility("default"))) extern CVOpenGLBufferPoolRef _Nullable CVOpenGLBufferPoolRetain(CVOpenGLBufferPoolRef _Nullable openGLBufferPool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Lets go of a pool.
__attribute__((visibility("default"))) extern void CVOpenGLBufferPoolRelease(__attribute__((cf_consumed)) CVOpenGLBufferPoolRef _Nullable openGLBufferPool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes a pool, from its attributes and those of its buffers.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable openGLBufferAttributes, __attribute__((cf_returns_retained)) CVOpenGLBufferPoolRef _Nullable * _Nonnull poolOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The attributes of a pool.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CVOpenGLBufferPoolGetAttributes(CVOpenGLBufferPoolRef _Nonnull pool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The attributes of the buffers of a pool.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CVOpenGLBufferPoolGetOpenGLBufferAttributes(CVOpenGLBufferPoolRef _Nonnull pool) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes a buffer of a pool. This always fails now.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferPoolCreateOpenGLBuffer(CFAllocatorRef _Nullable allocator, CVOpenGLBufferPoolRef _Nonnull openGLBufferPool, __attribute__((cf_returns_retained)) CVOpenGLBufferRef _Nullable * _Nonnull openGLBufferOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
