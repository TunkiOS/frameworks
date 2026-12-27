#pragma once
#include <CoreGraphics/CGPDFDocument.h>

/// The rectangles that a page can have.
typedef CF_ENUM(int32_t, CGPDFBox) {
    kCGPDFMediaBox = 0,
    kCGPDFCropBox = 1,
    kCGPDFBleedBox = 2,
    kCGPDFTrimBox = 3,
    kCGPDFArtBox = 4
};

CF_IMPLICIT_BRIDGING_ENABLED

/// Retains and releases a page; null is allowed.
CG_EXTERN CGPDFPageRef _Nullable CGPDFPageRetain(CGPDFPageRef _Nullable page)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN void CGPDFPageRelease(CGPDFPageRef _Nullable page)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.3), ios(2.0));

/// The document that a page is in, and its number there.
CG_EXTERN CGPDFDocumentRef _Nullable CGPDFPageGetDocument(CGPDFPageRef _Nullable page)
    CF_SWIFT_NAME(getter:CGPDFPage.document(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN size_t CGPDFPageGetPageNumber(CGPDFPageRef _Nullable page)
    CF_SWIFT_NAME(getter:CGPDFPage.pageNumber(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// One of a page's rectangles; for one it lacks, the one that stands in for it.
CG_EXTERN CGRect CGPDFPageGetBoxRect(CGPDFPageRef _Nullable page, CGPDFBox box)
    CF_SWIFT_NAME(CGPDFPage.getBoxRect(self:_:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// How far a page is turned clockwise to be shown, in degrees.
CG_EXTERN int CGPDFPageGetRotationAngle(CGPDFPageRef _Nullable page)
    CF_SWIFT_NAME(getter:CGPDFPage.rotationAngle(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// A page's own dictionary.
CG_EXTERN CGPDFDictionaryRef _Nullable CGPDFPageGetDictionary(CGPDFPageRef _Nullable page)
    CF_SWIFT_NAME(getter:CGPDFPage.dictionary(self:)) API_AVAILABLE(macos(10.3), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
