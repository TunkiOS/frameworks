#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationTextWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationTextWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationTextWidgetPrivateVars *_private2;
}
- (NSString *)stringValue;
- (void)setStringValue:(NSString *)value;
- (NSAttributedString *)attributedStringValue;
- (void)setAttributedStringValue:(NSAttributedString *)value;
- (NSColor *)backgroundColor;
- (void)setBackgroundColor:(NSColor *)color;
- (NSInteger)rotation;
- (void)setRotation:(int)rotation;
- (NSFont *)font;
- (void)setFont:(NSFont *)font;
- (NSColor *)fontColor;
- (void)setFontColor:(NSColor *)color;
- (NSTextAlignment)alignment;
- (void)setAlignment:(NSTextAlignment)alignment;
- (NSUInteger)maximumLength;
- (void)setMaximumLength:(NSUInteger)maxLen;
- (NSString *)fieldName;
- (void)setFieldName:(NSString *)name;
- (BOOL)isMultiline;
- (void)setIsMultiline:(BOOL)multiline;
@end

#ifdef __cplusplus
}
#endif
