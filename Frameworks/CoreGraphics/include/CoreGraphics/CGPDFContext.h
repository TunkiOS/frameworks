#pragma once
#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGDataConsumer.h>
#include <CoreGraphics/CGPDFDocument.h>
#include <CoreGraphics/CGPDFStructureElement.h>
#include <CoreGraphics/CGPDFTagType.h>
#include <CoreFoundation/CFDictionary.h>

/// A page's rectangles, each a data object with a CGRect in it.
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextMediaBox API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextCropBox API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextBleedBox API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextTrimBox API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextArtBox API_AVAILABLE(macos(10.4), ios(2.0));

/// What a document says of itself.
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextTitle API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextAuthor API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextSubject API_AVAILABLE(macos(10.5), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextKeywords API_AVAILABLE(macos(10.5), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextCreator API_AVAILABLE(macos(10.4), ios(2.0));

/// The passwords a document is locked with, the key's length in bits, and what the user's one lets be done.
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextOwnerPassword API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextUserPassword API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextEncryptionKeyLength API_AVAILABLE(macos(10.5), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextAllowsPrinting API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextAllowsCopying API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFContextAccessPermissions API_AVAILABLE(macos(10.13), ios(11.0));

CF_IMPLICIT_BRIDGING_ENABLED

/// Makes a context that writes a PDF document. The box is that of pages that give none; a US Letter page if null.
CG_EXTERN CGContextRef _Nullable CGPDFContextCreate(CGDataConsumerRef _Nonnull destination, const CGRect * _Nullable box, CFDictionaryRef _Nullable about)
    CF_SWIFT_NAME(CGContext.init(consumer:mediaBox:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Ends the document: nothing more can be drawn.
CG_EXTERN void CGPDFContextClose(CGContextRef _Nullable context)
    CF_SWIFT_NAME(CGContext.closePDF(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Starts a page, and ends it.
CG_EXTERN void CGPDFContextBeginPage(CGContextRef _Nullable context, CFDictionaryRef _Nullable about)
    CF_SWIFT_NAME(CGContext.beginPDFPage(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN void CGPDFContextEndPage(CGContextRef _Nullable context)
    CF_SWIFT_NAME(CGContext.endPDFPage(self:)) API_AVAILABLE(macos(10.4), ios(2.0));

/// Makes a part of the page a link to a URL.
CG_EXTERN void CGPDFContextSetURLForRect(CGContextRef _Nullable context, CFURLRef _Nonnull link, CGRect part)
    CF_SWIFT_NAME(CGContext.setURL(self:_:for:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Names a point of the page, and makes a part of the page a link to a name.
CG_EXTERN void CGPDFContextAddDestinationAtPoint(CGContextRef _Nullable context, CFStringRef _Nonnull name, CGPoint place)
    CF_SWIFT_NAME(CGContext.addDestination(self:_:at:)) API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN void CGPDFContextSetDestinationForRect(CGContextRef _Nullable context, CFStringRef _Nonnull name, CGRect part)
    CF_SWIFT_NAME(CGContext.setDestination(self:_:for:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Gives the document an outline.
CG_EXTERN void CGPDFContextSetOutline(CGContextRef _Nonnull context, CFDictionaryRef _Nullable outline) API_AVAILABLE(macos(10.13), ios(11.0));

CF_IMPLICIT_BRIDGING_DISABLED
