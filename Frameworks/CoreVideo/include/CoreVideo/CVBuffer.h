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

/// Among a buffer's attributes, a dictionary of attachments that are handed on to buffers made from it.
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferPropagatedAttachmentsKey API_AVAILABLE(macos(10.4));
/// Among a buffer's attributes, a dictionary of attachments that stay with it.
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferNonPropagatedAttachmentsKey API_AVAILABLE(macos(10.4));
/// The attachment that says when in a movie the picture is shown: a dictionary with a value and a scale.
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferMovieTimeKey API_AVAILABLE(macos(10.4));
/// The number of units, in the dictionary of a movie time.
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferTimeValueKey API_AVAILABLE(macos(10.4));
/// How many units a second has, in the dictionary of a movie time.
__attribute__((visibility("default"))) extern const CFStringRef kCVBufferTimeScaleKey API_AVAILABLE(macos(10.4));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CVAttachmentMode : uint32_t;
/// Whether an attachment is handed on.
typedef enum CVAttachmentMode CVAttachmentMode;

enum CVAttachmentMode : uint32_t {
    /// It stays with the buffer.
    kCVAttachmentMode_ShouldNotPropagate = 0,
    /// It is handed on to buffers made from this one.
    kCVAttachmentMode_ShouldPropagate = 1
};
#else
typedef uint32_t CVAttachmentMode;

enum {
    /// It stays with the buffer.
    kCVAttachmentMode_ShouldNotPropagate = 0,
    /// It is handed on to buffers made from this one.
    kCVAttachmentMode_ShouldPropagate = 1
};
#endif
struct __attribute__((objc_bridge(id))) __CVBuffer;
/// Any buffer: pixels, or a texture or buffer of a graphics interface. Values can be attached to it.
typedef struct __CVBuffer *CVBufferRef;
/// Keeps a buffer, and returns it. Nothing happens for NULL.
__attribute__((visibility("default"))) extern CVBufferRef _Nullable CVBufferRetain(CVBufferRef _Nullable buffer) API_AVAILABLE(macos(10.4));
/// Lets go of a buffer. Nothing happens for NULL.
__attribute__((visibility("default"))) extern void CVBufferRelease(__attribute__((cf_consumed)) CVBufferRef _Nullable buffer) API_AVAILABLE(macos(10.4));
/// Attaches a value by a name, in place of any other of that name.
__attribute__((visibility("default"))) extern void CVBufferSetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(10.4));
/// The value attached by a name, which the buffer owns, and its mode; NULL if there is none.
__attribute__((visibility("default"))) extern CFTypeRef _Nullable CVBufferGetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) API_DEPRECATED("No longer supported.", macos(10.4, 12.0), ios(4.0, 15.0), tvos(9.0, 15.0), watchos(4.0, 8.0));
/// Removes what is attached by a name.
__attribute__((visibility("default"))) extern void CVBufferRemoveAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.4));
/// Removes everything that is attached.
__attribute__((visibility("default"))) extern void CVBufferRemoveAllAttachments(CVBufferRef _Nonnull buffer) API_AVAILABLE(macos(10.4));
/// The dictionary of what is attached with a mode, which belongs to the buffer and changes with it.
__attribute__((visibility("default"))) __attribute__((cf_returns_not_retained)) extern CFDictionaryRef _Nullable CVBufferGetAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) API_DEPRECATED("No longer supported.", macos(10.4, 12.0), ios(4.0, 15.0), tvos(9.0, 15.0), watchos(4.0, 8.0));
/// Attaches every value of a dictionary with the same mode.
__attribute__((visibility("default"))) extern void CVBufferSetAttachments(CVBufferRef _Nonnull buffer, CFDictionaryRef _Nonnull theAttachments, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(10.4));
/// Attaches to another buffer what this one hands on.
__attribute__((visibility("default"))) extern void CVBufferPropagateAttachments(CVBufferRef _Nonnull sourceBuffer, CVBufferRef _Nonnull destinationBuffer) API_AVAILABLE(macos(10.4));
/// A copy of what is attached with a mode, which the caller owns.
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CVBufferCopyAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// The value attached by a name, which the caller owns, and its mode; NULL if there is none.
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFTypeRef _Nullable CVBufferCopyAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// Whether something is attached by a name.
__attribute__((visibility("default"))) extern Boolean CVBufferHasAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

#ifdef __cplusplus
}
#endif
