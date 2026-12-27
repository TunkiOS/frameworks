#pragma once
#include <CoreGraphics/CGBase.h>

/// What a part of a document is, by the names of PDF's standard structure types.
typedef CF_ENUM(int32_t, CGPDFTagType) {
    // Groups.
    CGPDFTagTypeDocument = 100,
    CGPDFTagTypePart,
    CGPDFTagTypeArt,
    CGPDFTagTypeSection,
    CGPDFTagTypeDiv,
    CGPDFTagTypeBlockQuote,
    CGPDFTagTypeCaption,
    CGPDFTagTypeTOC CF_SWIFT_NAME(TOC),
    CGPDFTagTypeTOCI CF_SWIFT_NAME(TOCI),
    CGPDFTagTypeIndex,
    CGPDFTagTypeNonStructure,
    CGPDFTagTypePrivate,
    // Paragraphs and headings.
    CGPDFTagTypeParagraph = 200,
    CGPDFTagTypeHeader,
    CGPDFTagTypeHeader1,
    CGPDFTagTypeHeader2,
    CGPDFTagTypeHeader3,
    CGPDFTagTypeHeader4,
    CGPDFTagTypeHeader5,
    CGPDFTagTypeHeader6,
    // Lists.
    CGPDFTagTypeList = 300,
    CGPDFTagTypeListItem,
    CGPDFTagTypeLabel,
    CGPDFTagTypeListBody,
    // Tables.
    CGPDFTagTypeTable = 400,
    CGPDFTagTypeTableRow,
    CGPDFTagTypeTableHeaderCell,
    CGPDFTagTypeTableDataCell,
    CGPDFTagTypeTableHeader,
    CGPDFTagTypeTableBody,
    CGPDFTagTypeTableFooter,
    // Parts of a line.
    CGPDFTagTypeSpan = 500,
    CGPDFTagTypeQuote,
    CGPDFTagTypeNote,
    CGPDFTagTypeReference,
    CGPDFTagTypeBibliography,
    CGPDFTagTypeCode,
    CGPDFTagTypeLink,
    CGPDFTagTypeAnnotation,
    // Notes beside and inside Japanese text.
    CGPDFTagTypeRuby = 600,
    CGPDFTagTypeRubyBaseText,
    CGPDFTagTypeRubyAnnotationText,
    CGPDFTagTypeRubyPunctuation,
    CGPDFTagTypeWarichu,
    CGPDFTagTypeWarichuText,
    CGPDFTagTypeWarichuPunctiation,
    // Pictures, formulas and forms.
    CGPDFTagTypeFigure = 700,
    CGPDFTagTypeFormula,
    CGPDFTagTypeForm,
    // Others.
    CGPDFTagTypeObject = 800
} API_AVAILABLE(macos(10.15), ios(13.0));

/// The name of a type, as PDF spells it; null for a number that is none, which
/// Swift, whose types are only those above, is not told of.
#ifdef __swift__
CG_EXTERN const char * _Nonnull CGPDFTagTypeGetName(CGPDFTagType type)
#else
CG_EXTERN const char * _Nullable CGPDFTagTypeGetName(CGPDFTagType type)
#endif
    CF_SWIFT_NAME(getter:CGPDFTagType.name(self:)) API_AVAILABLE(macos(10.15), ios(13.0));
