// Placeholder bodies for what QuickLook declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QuickLook/QuickLook.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QuickLook: %s is not implemented\n", name);
    abort();
}

CFStringRef QLPreviewRequestCopyContentUTI(QLPreviewRequestRef preview) { Stop(__func__); }
CFDictionaryRef QLPreviewRequestCopyOptions(QLPreviewRequestRef preview) { Stop(__func__); }
CFURLRef QLPreviewRequestCopyURL(QLPreviewRequestRef preview) { Stop(__func__); }
CGContextRef QLPreviewRequestCreateContext(QLPreviewRequestRef preview, CGSize size, Boolean isBitmap, CFDictionaryRef properties) { Stop(__func__); }
CGContextRef QLPreviewRequestCreatePDFContext(QLPreviewRequestRef preview, const CGRect *mediaBox, CFDictionaryRef auxiliaryInfo, CFDictionaryRef properties) { Stop(__func__); }
void QLPreviewRequestFlushContext(QLPreviewRequestRef preview, CGContextRef context) { Stop(__func__); }
const void *QLPreviewRequestGetDocumentObject(QLPreviewRequestRef preview) { Stop(__func__); }
CFBundleRef QLPreviewRequestGetGeneratorBundle(QLPreviewRequestRef preview) { Stop(__func__); }
CFTypeID QLPreviewRequestGetTypeID(void) { Stop(__func__); }
Boolean QLPreviewRequestIsCancelled(QLPreviewRequestRef preview) { Stop(__func__); }
void QLPreviewRequestSetDataRepresentation(QLPreviewRequestRef preview, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef properties) { Stop(__func__); }
void QLPreviewRequestSetDocumentObject(QLPreviewRequestRef preview, const void *object, const CFArrayCallBacks *callbacks) { Stop(__func__); }
void QLPreviewRequestSetURLRepresentation(QLPreviewRequestRef preview, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailCancel(QLThumbnailRef thumbnail) { Stop(__func__); }
CFURLRef QLThumbnailCopyDocumentURL(QLThumbnailRef thumbnail) { Stop(__func__); }
CGImageRef QLThumbnailCopyImage(QLThumbnailRef thumbnail) { Stop(__func__); }
CFDictionaryRef QLThumbnailCopyOptions(QLThumbnailRef thumbnail) { Stop(__func__); }
QLThumbnailRef QLThumbnailCreate(CFAllocatorRef allocator, CFURLRef url, CGSize maxThumbnailSize, CFDictionaryRef options) { Stop(__func__); }
void QLThumbnailDispatchAsync(QLThumbnailRef thumbnail, dispatch_queue_t queue, dispatch_block_t completion) { Stop(__func__); }
CGRect QLThumbnailGetContentRect(QLThumbnailRef thumbnail) { Stop(__func__); }
CGSize QLThumbnailGetMaximumSize(QLThumbnailRef thumbnail) { Stop(__func__); }
CFTypeID QLThumbnailGetTypeID(void) { Stop(__func__); }
CGImageRef QLThumbnailImageCreate(CFAllocatorRef allocator, CFURLRef url, CGSize maxThumbnailSize, CFDictionaryRef options) { Stop(__func__); }
Boolean QLThumbnailIsCancelled(QLThumbnailRef thumbnail) { Stop(__func__); }
CFStringRef QLThumbnailRequestCopyContentUTI(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CFDictionaryRef QLThumbnailRequestCopyOptions(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CFURLRef QLThumbnailRequestCopyURL(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CGContextRef QLThumbnailRequestCreateContext(QLThumbnailRequestRef thumbnail, CGSize size, Boolean isBitmap, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailRequestFlushContext(QLThumbnailRequestRef thumbnail, CGContextRef context) { Stop(__func__); }
const void *QLThumbnailRequestGetDocumentObject(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CFBundleRef QLThumbnailRequestGetGeneratorBundle(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CGSize QLThumbnailRequestGetMaximumSize(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
CFTypeID QLThumbnailRequestGetTypeID(void) { Stop(__func__); }
Boolean QLThumbnailRequestIsCancelled(QLThumbnailRequestRef thumbnail) { Stop(__func__); }
void QLThumbnailRequestSetDocumentObject(QLThumbnailRequestRef thumbnail, const void *object, const CFArrayCallBacks *callbacks) { Stop(__func__); }
void QLThumbnailRequestSetImage(QLThumbnailRequestRef thumbnail, CGImageRef image, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailRequestSetImageAtURL(QLThumbnailRequestRef thumbnail, CFURLRef url, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailRequestSetImageWithData(QLThumbnailRequestRef thumbnail, CFDataRef data, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailRequestSetThumbnailWithDataRepresentation(QLThumbnailRequestRef thumbnail, CFDataRef data, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) { Stop(__func__); }
void QLThumbnailRequestSetThumbnailWithURLRepresentation(QLThumbnailRequestRef thumbnail, CFURLRef url, CFStringRef contentTypeUTI, CFDictionaryRef previewProperties, CFDictionaryRef properties) { Stop(__func__); }
