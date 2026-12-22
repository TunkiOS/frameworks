#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationSquarePrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A rectangle.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationSquare : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationSquarePrivateVars *_private2;
}
/// The color inside.
- (NSColor *)interiorColor;
/// Changes the color inside, or removes it with nil.
- (void)setInteriorColor:(NSColor *)color;
@end

#ifdef __cplusplus
}
#endif
