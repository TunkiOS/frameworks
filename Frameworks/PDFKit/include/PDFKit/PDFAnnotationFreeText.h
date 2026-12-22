#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationFreeTextPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationFreeText : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationFreeTextPrivateVars *_private2;
}
- (NSFont *)font;
- (void)setFont:(NSFont *)font;
- (NSColor *)fontColor;
- (void)setFontColor:(NSColor *)color;
- (NSTextAlignment)alignment;
- (void)setAlignment:(NSTextAlignment)alignment;
@end

#ifdef __cplusplus
}
#endif
