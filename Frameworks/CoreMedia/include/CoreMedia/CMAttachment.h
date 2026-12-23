#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

/// Anything that attachments can be put on.
typedef CFTypeRef CMAttachmentBearerRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether an attachment goes along to buffers made from its bearer.
typedef uint32_t CMAttachmentMode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAttachmentMode {
    /// The value stays on its bearer.
    kCMAttachmentMode_ShouldNotPropagate = 0,
    /// The value goes along to buffers made from its bearer.
    kCMAttachmentMode_ShouldPropagate = 1
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// The value stays on its bearer.
    kCMAttachmentMode_ShouldNotPropagate = 0,
    /// The value goes along to buffers made from its bearer.
    kCMAttachmentMode_ShouldPropagate = 1
};
#endif
/// Puts a value on a bearer under a name.
extern void CMSetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CFTypeRef _Nullable value, CMAttachmentMode attachmentMode) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The value under a name, or nothing, and how it goes along.
extern CFTypeRef _Nullable CMGetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CMAttachmentMode * _Nullable attachmentModeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes the value under a name away.
extern void CMRemoveAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes all values away.
extern void CMRemoveAllAttachments(CMAttachmentBearerRef _Nonnull target) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a dictionary of the values of one mode.
extern CFDictionaryRef _Nullable CMCopyDictionaryOfAttachments(CFAllocatorRef _Nullable allocator, CMAttachmentBearerRef _Nonnull target, CMAttachmentMode attachmentMode) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Puts all values of a dictionary on a bearer.
extern void CMSetAttachments(CMAttachmentBearerRef _Nonnull target, CFDictionaryRef _Nonnull theAttachments, CMAttachmentMode attachmentMode) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Puts the values that go along on another bearer too.
extern void CMPropagateAttachments(CMAttachmentBearerRef _Nonnull source, CMAttachmentBearerRef _Nonnull destination) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
