#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Lines drawn by hand.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationInk : PDFAnnotation <NSCopying, NSCoding>
/// The lines, from the lower left corner of the annotation.
- (NSArray *)paths;
/// Adds a line.
- (void)addBezierPath:(NSBezierPath *)path;
/// Removes a line.
- (void)removeBezierPath:(NSBezierPath *)path;
@end

#ifdef __cplusplus
}
#endif
