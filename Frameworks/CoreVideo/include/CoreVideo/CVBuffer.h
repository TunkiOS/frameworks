#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreFoundation/CFDictionary.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCVBufferPropagatedAttachmentsKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferNonPropagatedAttachmentsKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferMovieTimeKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferTimeValueKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferTimeScaleKey API_AVAILABLE(macos(10.4));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CVAttachmentMode : uint32_t;
typedef enum CVAttachmentMode CVAttachmentMode;

enum CVAttachmentMode : uint32_t {
    kCVAttachmentMode_ShouldNotPropagate = 0,
    kCVAttachmentMode_ShouldPropagate = 1
};
#else
typedef uint32_t CVAttachmentMode;

enum {
    kCVAttachmentMode_ShouldNotPropagate = 0,
    kCVAttachmentMode_ShouldPropagate = 1
};
#endif
struct __attribute__((objc_bridge(id))) __CVBuffer;
typedef struct __CVBuffer *CVBufferRef;
__attribute__((visibility("default"))) extern CVBufferRef _Nullable CVBufferRetain(CVBufferRef _Nullable buffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVBufferRelease(__attribute__((cf_consumed)) CVBufferRef _Nullable buffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVBufferSetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFTypeRef _Nullable CVBufferGetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) API_DEPRECATED("No longer supported.", macos(10.4, 12.0), ios(4.0, 15.0), tvos(9.0, 15.0), watchos(4.0, 8.0));
__attribute__((visibility("default"))) extern void CVBufferRemoveAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVBufferRemoveAllAttachments(CVBufferRef _Nonnull buffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVBufferGetAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) API_DEPRECATED("No longer supported.", macos(10.4, 12.0), ios(4.0, 15.0), tvos(9.0, 15.0), watchos(4.0, 8.0));
__attribute__((visibility("default"))) extern void CVBufferSetAttachments(CVBufferRef _Nonnull buffer, CFDictionaryRef _Nonnull theAttachments, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVBufferPropagateAttachments(CVBufferRef _Nonnull sourceBuffer, CVBufferRef _Nonnull destinationBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CVBufferCopyAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFTypeRef CVBufferCopyAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) extern Boolean CVBufferHasAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

#ifdef __cplusplus
}
#endif
