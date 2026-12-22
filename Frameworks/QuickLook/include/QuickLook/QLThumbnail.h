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
typedef struct __QLThumbnail *QLThumbnailRef;
__attribute__((visibility("default"))) extern CFTypeID QLThumbnailGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern QLThumbnailRef QLThumbnailCreate(CFAllocatorRef allocator, CFURLRef url, CGSize maxThumbnailSize, CFDictionaryRef options) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern CFURLRef QLThumbnailCopyDocumentURL(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern CGSize QLThumbnailGetMaximumSize(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern CFDictionaryRef QLThumbnailCopyOptions(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern void QLThumbnailDispatchAsync(QLThumbnailRef thumbnail, dispatch_queue_t queue, dispatch_block_t completion) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern CGImageRef QLThumbnailCopyImage(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern CGRect QLThumbnailGetContentRect(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern void QLThumbnailCancel(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
__attribute__((visibility("default"))) extern Boolean QLThumbnailIsCancelled(QLThumbnailRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));

#ifdef __cplusplus
}
#endif
