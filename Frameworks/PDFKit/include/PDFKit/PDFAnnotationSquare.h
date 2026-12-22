#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationSquarePrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationSquare : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationSquarePrivateVars *_private2;
}
- (NSColor *)interiorColor;
- (void)setInteriorColor:(NSColor *)color;
@end

#ifdef __cplusplus
}
#endif
