#import "Internal.h"

// What a generator does for a request. Quick Look makes the requests and hands them to generators, which nothing here loads:
// there is never one, and these functions answer as for NULL.

CFStringRef QLPreviewRequestCopyContentUTI(QLPreviewRequestRef preview) { return NULL; }
CFDictionaryRef QLPreviewRequestCopyOptions(QLPreviewRequestRef preview) { return NULL; }
CFURLRef QLPreviewRequestCopyURL(QLPreviewRequestRef preview) { return NULL; }
CGContextRef QLPreviewRequestCreateContext(QLPreviewRequestRef preview, CGSize size, Boolean isBitmap, CFDictionaryRef properties) { return NULL; }
CGContextRef QLPreviewRequestCreatePDFContext(QLPreviewRequestRef preview, const CGRect *mediaBox, CFDictionaryRef auxiliaryInfo, CFDictionaryRef properties) { return NULL; }
void QLPreviewRequestFlushContext(QLPreviewRequestRef preview, CGContextRef context) {}
const void *QLPreviewRequestGetDocumentObject(QLPreviewRequestRef preview) { return NULL; }
CFBundleRef QLPreviewRequestGetGeneratorBundle(QLPreviewRequestRef preview) { return NULL; }
CFTypeID QLPreviewRequestGetTypeID(void) { return QLTypePreviewRequest; }
Boolean QLPreviewRequestIsCancelled(QLPreviewRequestRef preview) { return false; }
void QLPreviewRequestSetDataRepresentation(QLPreviewRequestRef preview, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef properties) {}
void QLPreviewRequestSetDocumentObject(QLPreviewRequestRef preview, const void *object, const CFArrayCallBacks *callbacks) {}
void QLPreviewRequestSetURLRepresentation(QLPreviewRequestRef preview, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef properties) {}
CFStringRef QLThumbnailRequestCopyContentUTI(QLThumbnailRequestRef thumbnail) { return NULL; }
CFDictionaryRef QLThumbnailRequestCopyOptions(QLThumbnailRequestRef thumbnail) { return NULL; }
CFURLRef QLThumbnailRequestCopyURL(QLThumbnailRequestRef thumbnail) { return NULL; }
CGContextRef QLThumbnailRequestCreateContext(QLThumbnailRequestRef thumbnail, CGSize size, Boolean isBitmap, CFDictionaryRef properties) { return NULL; }
void QLThumbnailRequestFlushContext(QLThumbnailRequestRef thumbnail, CGContextRef context) {}
const void *QLThumbnailRequestGetDocumentObject(QLThumbnailRequestRef thumbnail) { return NULL; }
CFBundleRef QLThumbnailRequestGetGeneratorBundle(QLThumbnailRequestRef thumbnail) { return NULL; }
CGSize QLThumbnailRequestGetMaximumSize(QLThumbnailRequestRef thumbnail) { return CGSizeZero; }
CFTypeID QLThumbnailRequestGetTypeID(void) { return QLTypeThumbnailRequest; }
Boolean QLThumbnailRequestIsCancelled(QLThumbnailRequestRef thumbnail) { return false; }
void QLThumbnailRequestSetDocumentObject(QLThumbnailRequestRef thumbnail, const void *object, const CFArrayCallBacks *callbacks) {}
void QLThumbnailRequestSetImage(QLThumbnailRequestRef thumbnail, CGImageRef image, CFDictionaryRef properties) {}
void QLThumbnailRequestSetImageAtURL(QLThumbnailRequestRef thumbnail, CFURLRef url, CFDictionaryRef properties) {}
void QLThumbnailRequestSetImageWithData(QLThumbnailRequestRef thumbnail, CFDataRef data, CFDictionaryRef properties) {}
void QLThumbnailRequestSetThumbnailWithDataRepresentation(QLThumbnailRequestRef thumbnail, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) {}
void QLThumbnailRequestSetThumbnailWithURLRepresentation(QLThumbnailRequestRef thumbnail, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) {}
