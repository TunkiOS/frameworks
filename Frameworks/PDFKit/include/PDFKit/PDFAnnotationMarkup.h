#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationMarkupPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationMarkup : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationMarkupPrivateVars *_private2;
}
- (NSArray *)quadrilateralPoints;
- (void)setQuadrilateralPoints:(NSArray *)points;
- (PDFMarkupType)markupType;
- (void)setMarkupType:(PDFMarkupType)type;
@end

#ifdef __cplusplus
}
#endif
