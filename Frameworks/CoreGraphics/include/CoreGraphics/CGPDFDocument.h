#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGDataProvider.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

/// A PDF file, open for reading, and one of its pages.
typedef struct CF_BRIDGED_TYPE(id) CGPDFDocument *CGPDFDocumentRef;
typedef struct CF_BRIDGED_TYPE(id) CGPDFPage *CGPDFPageRef;

#include <CoreGraphics/CGPDFDictionary.h>

/// What a document's author lets a reader without the owner's password do.
typedef CF_OPTIONS(uint32_t, CGPDFAccessPermissions) {
    kCGPDFAllowsLowQualityPrinting = 1 << 0,
    kCGPDFAllowsHighQualityPrinting = 1 << 1,
    kCGPDFAllowsDocumentChanges = 1 << 2,
    kCGPDFAllowsDocumentAssembly = 1 << 3,
    kCGPDFAllowsContentCopying = 1 << 4,
    kCGPDFAllowsContentAccessibility = 1 << 5,
    kCGPDFAllowsCommenting = 1 << 6,
    kCGPDFAllowsFormFieldEntry = 1 << 7
};

/// The keys of an entry of an outline: its title, the entries under it, and
/// where it leads (a URL, a page's number or a name) and to which part of a page.
CG_EXTERN const CFStringRef _Nonnull kCGPDFOutlineTitle API_AVAILABLE(macos(10.13), ios(11.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFOutlineChildren API_AVAILABLE(macos(10.13), ios(11.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFOutlineDestination API_AVAILABLE(macos(10.13), ios(11.0));
CG_EXTERN const CFStringRef _Nonnull kCGPDFOutlineDestinationRect API_AVAILABLE(macos(10.13), ios(11.0));

CF_IMPLICIT_BRIDGING_ENABLED

/// Opens a document from a provider's data, or a file.
CG_EXTERN CGPDFDocumentRef _Nullable CGPDFDocumentCreateWithProvider(CGDataProviderRef _Nonnull contents)
    CF_SWIFT_NAME(CGPDFDocument.init(_:)) API_AVAILABLE(macos(10.0), ios(2.0));
CG_EXTERN CGPDFDocumentRef _Nullable CGPDFDocumentCreateWithURL(CFURLRef _Nonnull file)
    CF_SWIFT_NAME(CGPDFDocument.init(_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains and releases a document; null is allowed.
CG_EXTERN CGPDFDocumentRef _Nullable CGPDFDocumentRetain(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
CG_EXTERN void CGPDFDocumentRelease(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));

/// The version of PDF that a file says it is.
CG_EXTERN void CGPDFDocumentGetVersion(CGPDFDocumentRef _Nullable document, int * _Nonnull major, int * _Nonnull minor)
    CF_SWIFT_NAME(CGPDFDocument.getVersion(self:majorVersion:minorVersion:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Whether a document is encrypted, and whether it can be read.
CG_EXTERN bool CGPDFDocumentIsEncrypted(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_NAME(getter:CGPDFDocument.isEncrypted(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN bool CGPDFDocumentIsUnlocked(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_NAME(getter:CGPDFDocument.isUnlocked(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Tries a password, and says whether it opened the document.
CG_EXTERN bool CGPDFDocumentUnlockWithPassword(CGPDFDocumentRef _Nullable document, const char * _Nonnull password)
    CF_SWIFT_NAME(CGPDFDocument.unlockWithPassword(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// What may be done with the document as it was opened.
CG_EXTERN CGPDFAccessPermissions CGPDFDocumentGetAccessPermissions(CGPDFDocumentRef _Nonnull document)
    CF_SWIFT_NAME(getter:CGPDFDocument.accessPermissions(self:)) API_AVAILABLE(macos(10.13), ios(11.0));

/// How many pages there are, and one of them by its number, which starts at 1.
CG_EXTERN size_t CGPDFDocumentGetNumberOfPages(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_NAME(getter:CGPDFDocument.numberOfPages(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
CG_EXTERN CGPDFPageRef _Nullable CGPDFDocumentGetPage(CGPDFDocumentRef _Nullable document, size_t number)
    CF_SWIFT_NAME(CGPDFDocument.page(self:at:)) API_AVAILABLE(macos(10.3), ios(2.0));

/// The dictionary that a document starts from, and that of its title, author and the like.
CG_EXTERN CGPDFDictionaryRef _Nullable CGPDFDocumentGetCatalog(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_NAME(getter:CGPDFDocument.catalog(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN CGPDFDictionaryRef _Nullable CGPDFDocumentGetInfo(CGPDFDocumentRef _Nullable document)
    CF_SWIFT_NAME(getter:CGPDFDocument.info(self:)) API_AVAILABLE(macos(10.4), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
