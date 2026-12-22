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
/// What a generator is asked for when a thumbnail is needed, and where it puts the answer.
typedef struct __QLThumbnailRequest *QLThumbnailRequestRef;
/// The Core Foundation type of thumbnail requests.
__attribute__((visibility("default"))) extern CFTypeID QLThumbnailRequestGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The document's URL.
__attribute__((visibility("default"))) extern CFURLRef QLThumbnailRequestCopyURL(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The options that the thumbnail was asked for with.
__attribute__((visibility("default"))) extern CFDictionaryRef QLThumbnailRequestCopyOptions(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The type of the document.
__attribute__((visibility("default"))) extern CFStringRef QLThumbnailRequestCopyContentUTI(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The largest size that the thumbnail may have.
__attribute__((visibility("default"))) extern CGSize QLThumbnailRequestGetMaximumSize(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The bundle of the generator that answers.
__attribute__((visibility("default"))) extern CFBundleRef QLThumbnailRequestGetGeneratorBundle(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Keeps an object with the request, and the functions that retain and release it.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetDocumentObject(QLThumbnailRequestRef thumbnail, const void *object, const CFArrayCallBacks *callbacks) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The object that was kept with the request.
__attribute__((visibility("default"))) extern const void *QLThumbnailRequestGetDocumentObject(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Answers with an image.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImage(QLThumbnailRequestRef thumbnail, CGImageRef image, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with the data of an image file.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImageWithData(QLThumbnailRequestRef thumbnail, CFDataRef data, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Makes a context to draw the thumbnail in, as pixels or as vectors.
__attribute__((visibility("default"))) extern CGContextRef QLThumbnailRequestCreateContext(QLThumbnailRequestRef thumbnail, CGSize size, Boolean isBitmap, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with what was drawn in the context.
__attribute__((visibility("default"))) extern void QLThumbnailRequestFlushContext(QLThumbnailRequestRef thumbnail, CGContextRef context) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with an image file.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetImageAtURL(QLThumbnailRequestRef thumbnail, CFURLRef url, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with data of a type that Quick Look can draw itself.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetThumbnailWithDataRepresentation(QLThumbnailRequestRef thumbnail, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Answers with a file of a type that Quick Look can draw itself.
__attribute__((visibility("default"))) extern void QLThumbnailRequestSetThumbnailWithURLRepresentation(QLThumbnailRequestRef thumbnail, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Whether nobody waits for the answer any more.
__attribute__((visibility("default"))) extern Boolean QLThumbnailRequestIsCancelled(QLThumbnailRequestRef thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The text of the badge on an icon.
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyExtensionKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The image of the badge on an icon.
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyBadgeImageKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The folder of the bundle where the files are that HTML refers to.
__attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailPropertyBaseBundlePathKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
struct __attribute__((objc_bridge(id))) __QLPreviewRequest;
/// What a generator is asked for when a preview is needed, and where it puts the answer.
typedef struct __QLPreviewRequest *QLPreviewRequestRef;
/// The Core Foundation type of preview requests.
__attribute__((visibility("default"))) extern CFTypeID QLPreviewRequestGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The title of the preview.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyDisplayNameKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The width of the preview in points.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyWidthKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The height of the preview in points.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyHeightKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The folder of the bundle where the files are that HTML refers to.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyBaseBundlePathKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The encoding of text, as a Core Foundation number.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyStringEncodingKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));

/// How to show the pages of a PDF document.
typedef enum {
    /// One below the other.
    kQLPreviewPDFStandardStyle = 0,
    /// With small pages to choose from on the right.
    kQLPreviewPDFPagesWithThumbnailsOnRightStyle = 3,
    /// With small pages to choose from on the left.
    kQLPreviewPDFPagesWithThumbnailsOnLeftStyle = 4
} QLPreviewPDFStyle;
/// How to show the pages of a PDF document.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyPDFStyleKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Where the last answer ended, when more of a document is asked for.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewOptionCursorKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Where this answer ends, if there is more of the document.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyCursorKey API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The document's URL.
__attribute__((visibility("default"))) extern CFURLRef QLPreviewRequestCopyURL(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The options that the preview was asked for with.
__attribute__((visibility("default"))) extern CFDictionaryRef QLPreviewRequestCopyOptions(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The type of the document.
__attribute__((visibility("default"))) extern CFStringRef QLPreviewRequestCopyContentUTI(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The bundle of the generator that answers.
__attribute__((visibility("default"))) extern CFBundleRef QLPreviewRequestGetGeneratorBundle(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Keeps an object with the request, and the functions that retain and release it.
__attribute__((visibility("default"))) extern void QLPreviewRequestSetDocumentObject(QLPreviewRequestRef preview, const void *object, const CFArrayCallBacks *callbacks) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// The object that was kept with the request.
__attribute__((visibility("default"))) extern const void *QLPreviewRequestGetDocumentObject(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.6, 12.0));
/// Whether nobody waits for the answer any more.
__attribute__((visibility("default"))) extern Boolean QLPreviewRequestIsCancelled(QLPreviewRequestRef preview) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with data of a type that Quick Look can show itself.
__attribute__((visibility("default"))) extern void QLPreviewRequestSetDataRepresentation(QLPreviewRequestRef preview, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with a file of a type that Quick Look can show itself.
__attribute__((visibility("default"))) extern void QLPreviewRequestSetURLRepresentation(QLPreviewRequestRef preview, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Makes a context to draw the preview in, as pixels or as vectors.
__attribute__((visibility("default"))) extern CGContextRef QLPreviewRequestCreateContext(QLPreviewRequestRef preview, CGSize size, Boolean isBitmap, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Makes a context for a preview of several pages.
__attribute__((visibility("default"))) extern CGContextRef QLPreviewRequestCreatePDFContext(QLPreviewRequestRef preview, const CGRect *mediaBox, CFDictionaryRef auxiliaryInfo, CFDictionaryRef properties) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// Answers with what was drawn in the context.
__attribute__((visibility("default"))) extern void QLPreviewRequestFlushContext(QLPreviewRequestRef preview, CGContextRef context) API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The MIME type of an attachment.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyMIMETypeKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The name of an attachment's text encoding.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyTextEncodingNameKey;
/// The data of an attachment.
API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) __attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyAttachmentDataKey;
/// The attachments of an answer in HTML, by their identifiers.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewPropertyAttachmentsKey API_DEPRECATED("No longer supported.", macos(10.0, 12.0));
/// The scheme of the URLs that HTML refers to attachments with.
__attribute__((visibility("default"))) extern const CFStringRef kQLPreviewContentIDScheme API_DEPRECATED("No longer supported.", macos(10.0, 12.0));

#ifdef __cplusplus
}
#endif
