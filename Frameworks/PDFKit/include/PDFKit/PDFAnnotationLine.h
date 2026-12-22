#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationLinePrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A straight line.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationLine : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationLinePrivateVars *_private2;
}
/// Where it starts, from the lower left corner of the annotation.
- (NSPoint)startPoint;
/// Changes where it starts.
- (void)setStartPoint:(NSPoint)point;
/// Where it ends, from the lower left corner of the annotation.
- (NSPoint)endPoint;
/// Changes where it ends.
- (void)setEndPoint:(NSPoint)point;
/// The shape at its start.
- (PDFLineStyle)startLineStyle;
/// Changes the shape at its start.
- (void)setStartLineStyle:(PDFLineStyle)style;
/// The shape at its end.
- (PDFLineStyle)endLineStyle;
/// Changes the shape at its end.
- (void)setEndLineStyle:(PDFLineStyle)style;
/// The color inside.
- (NSColor *)interiorColor;
/// Changes the color inside, or removes it with nil.
- (void)setInteriorColor:(NSColor *)color;
@end

#ifdef __cplusplus
}
#endif
