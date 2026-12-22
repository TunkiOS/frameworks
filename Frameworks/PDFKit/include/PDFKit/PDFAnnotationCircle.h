#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationCirclePrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// An ellipse.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationCircle : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationCirclePrivateVars *_private2;
}
/// The color inside.
- (NSColor *)interiorColor;
/// Changes the color inside, or removes it with nil.
- (void)setInteriorColor:(NSColor *)color;
@end

#ifdef __cplusplus
}
#endif
