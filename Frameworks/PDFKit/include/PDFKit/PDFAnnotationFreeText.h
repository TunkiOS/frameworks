#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationFreeTextPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Text on the page.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationFreeText : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationFreeTextPrivateVars *_private2;
}
/// The font of the text.
- (NSFont *)font;
/// Changes the font of the text.
- (void)setFont:(NSFont *)font;
/// The color of the text.
- (NSColor *)fontColor;
/// Changes the color of the text.
- (void)setFontColor:(NSColor *)color;
/// How the text is aligned.
- (NSTextAlignment)alignment;
/// Changes how the text is aligned.
- (void)setAlignment:(NSTextAlignment)alignment;
@end

#ifdef __cplusplus
}
#endif
