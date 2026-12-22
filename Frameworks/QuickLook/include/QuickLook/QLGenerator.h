#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <ApplicationServices/ApplicationServices.h>
#include <QuickLook/QLBase.h>

#define kQLReturnMask 0xaf00
#define kQLReturnHasMore (kQLReturnMask | 10)

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __QLThumbnailRequest;
typedef struct __QLThumbnailRequest *QLThumbnailRequestRef;
__attribute__((visibility("default"))) extern CFTypeID QLThumbnailRequestGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFURLRef QLThumbnailRequestCopyURL(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFDictionaryRef QLThumbnailRequestCopyOptions(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFStringRef QLThumbnailRequestCopyContentUTI(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CGSize QLThumbnailRequestGetMaximumSize(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFBundleRef QLThumbnailRequestGetGeneratorBundle(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetDocumentObject(QLThumbnailRequestRef thumbnail, const void *object, const CFArrayCallBacks *callbacks) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const void *QLThumbnailRequestGetDocumentObject(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImage(QLThumbnailRequestRef thumbnail, CGImageRef image, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImageWithData(QLThumbnailRequestRef thumbnail, CFDataRef data, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CGContextRef QLThumbnailRequestCreateContext(QLThumbnailRequestRef thumbnail, CGSize size, Boolean isBitmap, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestFlushContext(QLThumbnailRequestRef thumbnail, CGContextRef context) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImageAtURL(QLThumbnailRequestRef thumbnail, CFURLRef url, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetThumbnailWithDataRepresentation(QLThumbnailRequestRef thumbnail, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetThumbnailWithURLRepresentation(QLThumbnailRequestRef thumbnail, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern Boolean QLThumbnailRequestIsCancelled(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyExtensionKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyBadgeImageKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyBaseBundlePathKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
struct __attribute__((objc_bridge(id))) __QLPreviewRequest;
typedef struct __QLPreviewRequest *QLPreviewRequestRef;
__attribute__((visibility("default"))) extern CFTypeID QLPreviewRequestGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyDisplayNameKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyWidthKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyHeightKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyBaseBundlePathKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyStringEncodingKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));

typedef enum {
    kQLPreviewPDFStandardStyle = 0,
    kQLPreviewPDFPagesWithThumbnailsOnRightStyle = 3,
    kQLPreviewPDFPagesWithThumbnailsOnLeftStyle = 4
} QLPreviewPDFStyle;
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyPDFStyleKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewOptionCursorKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyCursorKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern CFURLRef QLPreviewRequestCopyURL(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFDictionaryRef QLPreviewRequestCopyOptions(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFStringRef QLPreviewRequestCopyContentUTI(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CFBundleRef QLPreviewRequestGetGeneratorBundle(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLPreviewRequestSetDocumentObject(QLPreviewRequestRef preview, const void *object, const CFArrayCallBacks *callbacks) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern const void *QLPreviewRequestGetDocumentObject(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
__attribute__((visibility("default"))) extern Boolean QLPreviewRequestIsCancelled(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLPreviewRequestSetDataRepresentation(QLPreviewRequestRef preview, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLPreviewRequestSetURLRepresentation(QLPreviewRequestRef preview, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CGContextRef QLPreviewRequestCreateContext(QLPreviewRequestRef preview, CGSize size, Boolean isBitmap, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern CGContextRef QLPreviewRequestCreatePDFContext(QLPreviewRequestRef preview, const CGRect *mediaBox, CFDictionaryRef auxiliaryInfo, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern void QLPreviewRequestFlushContext(QLPreviewRequestRef preview, CGContextRef context) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyMIMETypeKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyTextEncodingNameKey;
API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) __attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyAttachmentDataKey;
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyAttachmentsKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewContentIDScheme API_DEPRECATED("No longer supported.", macos(10.0, 12.0));

#ifdef __cplusplus
}
#endif
