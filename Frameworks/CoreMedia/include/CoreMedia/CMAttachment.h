#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

typedef CFTypeRef CMAttachmentBearerRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef uint32_t CMAttachmentMode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAttachmentMode {
    kCMAttachmentMode_ShouldNotPropagate = 0,
    kCMAttachmentMode_ShouldPropagate = 1
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMAttachmentMode_ShouldNotPropagate = 0,
    kCMAttachmentMode_ShouldPropagate = 1
};
#endif
extern void CMSetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CFTypeRef _Nullable value, CMAttachmentMode attachmentMode) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeRef _Nullable CMGetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CMAttachmentMode * _Nullable attachmentModeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMRemoveAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMRemoveAllAttachments(CMAttachmentBearerRef _Nonnull target) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMCopyDictionaryOfAttachments(CFAllocatorRef _Nullable allocator, CMAttachmentBearerRef _Nonnull target, CMAttachmentMode attachmentMode) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMSetAttachments(CMAttachmentBearerRef _Nonnull target, CFDictionaryRef _Nonnull theAttachments, CMAttachmentMode attachmentMode) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMPropagateAttachments(CMAttachmentBearerRef _Nonnull source, CMAttachmentBearerRef _Nonnull destination) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
