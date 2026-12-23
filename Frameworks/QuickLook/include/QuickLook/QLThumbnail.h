#pragma once
#include <os/availability.h>
#include <ApplicationServices/ApplicationServices.h>
#include <CoreFoundation/CoreFoundation.h>
#include <QuickLook/QLBase.h>
#include <QuickLook/QLThumbnailImage.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __QLThumbnail;
/// A thumbnail that is being made or is ready.
typedef struct __QLThumbnail *QLThumbnailRef;
/// The Core Foundation type of thumbnails.
__attribute__((visibility("default"))) extern CFTypeID QLThumbnailGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Prepares a thumbnail of a document, no larger than a size. It isn't made yet.
__attribute__((visibility("default"))) extern QLThumbnailRef QLThumbnailCreate(CFAllocatorRef allocator, CFURLRef url, CGSize maxThumbnailSize, CFDictionaryRef options) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// The document's URL.
__attribute__((visibility("default"))) extern CFURLRef QLThumbnailCopyDocumentURL(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// The largest size that the thumbnail may have.
__attribute__((visibility("default"))) extern CGSize QLThumbnailGetMaximumSize(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// The options that the thumbnail was prepared with.
__attribute__((visibility("default"))) extern CFDictionaryRef QLThumbnailCopyOptions(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Makes the thumbnail in the background, and calls a block on a queue when it is ready.
__attribute__((visibility("default"))) extern void QLThumbnailDispatchAsync(QLThumbnailRef thumbnail, dispatch_queue_t queue, dispatch_block_t completion) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// The image, for which this waits if it isn't ready. It is NULL if there is none.
__attribute__((visibility("default"))) extern CGImageRef QLThumbnailCopyImage(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// The part of the image that shows the document, without what an icon has around it.
__attribute__((visibility("default"))) extern CGRect QLThumbnailGetContentRect(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Stops making the thumbnail.
__attribute__((visibility("default"))) extern void QLThumbnailCancel(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Whether the thumbnail was stopped.
__attribute__((visibility("default"))) extern Boolean QLThumbnailIsCancelled(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));

#ifdef __cplusplus
}
#endif
