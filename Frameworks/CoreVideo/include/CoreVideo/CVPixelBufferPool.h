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
typedef struct __CVPixelBufferPool *CVPixelBufferPoolRef;
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolMinimumBufferCountKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolMaximumBufferAgeKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFTypeID CVPixelBufferPoolGetTypeID(void) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVPixelBufferPoolRef _Nullable CVPixelBufferPoolRetain(CVPixelBufferPoolRef _Nullable pixelBufferPool) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVPixelBufferPoolRelease(__attribute__((cf_consumed)) CVPixelBufferPoolRef _Nullable pixelBufferPool) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferPoolRef _Nullable * _Nonnull poolOut) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVPixelBufferPoolGetAttributes(CVPixelBufferPoolRef _Nonnull pool) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVPixelBufferPoolGetPixelBufferAttributes(CVPixelBufferPoolRef _Nonnull pool) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreatePixelBuffer(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, CFDictionaryRef _Nullable auxAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolAllocationThresholdKey API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferPoolFreeBufferNotification API_AVAILABLE(macos(10.7));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVPixelBufferPoolFlushFlags : CVOptionFlags;
typedef enum CVPixelBufferPoolFlushFlags CVPixelBufferPoolFlushFlags;

enum CVPixelBufferPoolFlushFlags : CVOptionFlags {
    kCVPixelBufferPoolFlushExcessBuffers = 1
};
#else
typedef CVOptionFlags CVPixelBufferPoolFlushFlags;

enum {
    kCVPixelBufferPoolFlushExcessBuffers = 1
};
#endif
__attribute__((visibility("default"))) extern void CVPixelBufferPoolFlush(CVPixelBufferPoolRef _Nonnull pool, CVPixelBufferPoolFlushFlags options);

#ifdef __cplusplus
}
#endif
