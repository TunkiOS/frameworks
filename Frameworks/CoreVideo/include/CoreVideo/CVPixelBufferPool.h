#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVPixelBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVPixelBufferPool;
/// What makes pixel buffers that are alike, and uses their memory again.
typedef struct __CVPixelBufferPool *CVPixelBufferPoolRef;
/// How many buffers a pool keeps at least.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolMinimumBufferCountKey API_AVAILABLE(macos(10.4));
/// How many seconds a pool keeps the memory of a buffer that isn't used; 0 for ever.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolMaximumBufferAgeKey API_AVAILABLE(macos(10.4));
/// The Core Foundation type of pools.
__attribute__((visibility("default"))) extern CFTypeID CVPixelBufferPoolGetTypeID(void) API_AVAILABLE(macos(10.4));
/// Keeps a pool, and returns it.
__attribute__((visibility("default"))) extern CVPixelBufferPoolRef _Nullable CVPixelBufferPoolRetain(CVPixelBufferPoolRef _Nullable pixelBufferPool) API_AVAILABLE(macos(10.4));
/// Lets go of a pool. Its buffers live on.
__attribute__((visibility("default"))) extern void CVPixelBufferPoolRelease(__attribute__((cf_consumed)) CVPixelBufferPoolRef _Nullable pixelBufferPool) API_AVAILABLE(macos(10.4));
/// Makes a pool, from its attributes and those of its buffers, which need a size and a format.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferPoolRef _Nullable * _Nonnull poolOut) API_AVAILABLE(macos(10.4));
/// The attributes of a pool, or NULL if it was made without.
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVPixelBufferPoolGetAttributes(CVPixelBufferPoolRef _Nonnull pool) API_AVAILABLE(macos(10.4));
/// The attributes of the buffers of a pool.
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVPixelBufferPoolGetPixelBufferAttributes(CVPixelBufferPoolRef _Nonnull pool) API_AVAILABLE(macos(10.4));
/// Makes a buffer, in memory used before if there is some. The pixels may be those of an older picture.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreatePixelBuffer(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
/// Makes a buffer as well, unless as many as a threshold are in use.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, CFDictionaryRef _Nullable auxAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.7));
/// How many buffers may be in use at once, among the attributes of a request.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolAllocationThresholdKey API_AVAILABLE(macos(10.7));
/// Sent when a buffer comes back to a pool that had refused one.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolFreeBufferNotification API_AVAILABLE(macos(10.7));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVPixelBufferPoolFlushFlags : CVOptionFlags;
/// What of a pool is to be forgotten.
typedef enum CVPixelBufferPoolFlushFlags CVPixelBufferPoolFlushFlags;

enum CVPixelBufferPoolFlushFlags : CVOptionFlags {
    /// All the memory that isn't used, however young.
    kCVPixelBufferPoolFlushExcessBuffers = 1
};
#else
typedef CVOptionFlags CVPixelBufferPoolFlushFlags;

enum {
    /// All the memory that isn't used, however young.
    kCVPixelBufferPoolFlushExcessBuffers = 1
};
#endif
/// Forgets memory that isn't used, if it is old or everything is asked for.
__attribute__((visibility("default"))) extern void CVPixelBufferPoolFlush(CVPixelBufferPoolRef _Nonnull pool, CVPixelBufferPoolFlushFlags options);

#ifdef __cplusplus
}
#endif
