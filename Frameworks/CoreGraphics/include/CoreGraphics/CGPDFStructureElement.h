#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGPDFTagType.h>
#include <CoreFoundation/CFString.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// A node of the tree that says what the parts of a PDF document are.
typedef struct CF_BRIDGED_TYPE(id) CGPDFStructureElement *CGPDFStructureElementRef API_AVAILABLE(macos(27.0), ios(27.0));

/// Makes a node for a part of a type.
CG_EXTERN CGPDFStructureElementRef _Nonnull CGPDFStructureElementCreate(CGPDFTagType type) CF_RETURNS_RETAINED
    CF_SWIFT_NAME(CGPDFStructureElement.init(tagType:)) API_AVAILABLE(macos(27.0), ios(27.0));
/// Puts a node under another, after those already there.
CG_EXTERN OSStatus CGPDFStructureElementAddStructureElement(CGPDFStructureElementRef _Nonnull element, CGPDFStructureElementRef _Nonnull child)
    CF_SWIFT_NAME(CGPDFStructureElement.addChild(self:_:)) API_AVAILABLE(macos(27.0), ios(27.0));

/// What a reader is told of a part: a title, its language, words for a
/// picture, an abbreviation in full, and the text that marks stand for.
CG_EXTERN void CGPDFStructureElementSetTitle(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(27.0), ios(27.0));
CG_EXTERN void CGPDFStructureElementSetLanguageIdentifier(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull identifier)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(27.0), ios(27.0));
CG_EXTERN void CGPDFStructureElementSetAlternativeText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(27.0), ios(27.0));
CG_EXTERN void CGPDFStructureElementSetExpansionText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(27.0), ios(27.0));
CG_EXTERN void CGPDFStructureElementSetActualText(CGPDFStructureElementRef _Nonnull element, CFStringRef _Nonnull text)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(27.0), ios(27.0));

CF_IMPLICIT_BRIDGING_DISABLED
