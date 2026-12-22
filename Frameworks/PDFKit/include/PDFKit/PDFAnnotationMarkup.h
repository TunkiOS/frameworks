#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationMarkupPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Text that is highlighted, underlined or struck out.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationMarkup : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationMarkupPrivateVars *_private2;
}
/// The corners of the areas that are marked, four for each.
- (NSArray *)quadrilateralPoints;
/// Changes the areas that are marked.
- (void)setQuadrilateralPoints:(NSArray *)points;
/// How the text is marked.
- (PDFMarkupType)markupType;
/// Changes how the text is marked.
- (void)setMarkupType:(PDFMarkupType)type;
@end

#ifdef __cplusplus
}
#endif
