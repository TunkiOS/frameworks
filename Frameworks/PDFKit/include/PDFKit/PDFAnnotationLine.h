#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationLinePrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationLine : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationLinePrivateVars *_private2;
}
- (NSPoint)startPoint;
- (void)setStartPoint:(NSPoint)point;
- (NSPoint)endPoint;
- (void)setEndPoint:(NSPoint)point;
- (PDFLineStyle)startLineStyle;
- (void)setStartLineStyle:(PDFLineStyle)style;
- (PDFLineStyle)endLineStyle;
- (void)setEndLineStyle:(PDFLineStyle)style;
- (NSColor *)interiorColor;
- (void)setInteriorColor:(NSColor *)color;
@end

#ifdef __cplusplus
}
#endif
