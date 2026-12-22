#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationInk : PDFAnnotation <NSCopying, NSCoding>
- (NSArray *)paths;
- (void)addBezierPath:(NSBezierPath *)path;
- (void)removeBezierPath:(NSBezierPath *)path;
@end

#ifdef __cplusplus
}
#endif
