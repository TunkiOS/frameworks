#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationTextWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A field for text.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationTextWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationTextWidgetPrivateVars *_private2;
}
/// The text in the field.
- (NSString *)stringValue;
/// Changes the text in the field.
- (void)setStringValue:(NSString *)value;
/// The text in the field with its styles.
- (NSAttributedString *)attributedStringValue;
/// Changes the text in the field with its styles.
- (void)setAttributedStringValue:(NSAttributedString *)value;
/// The color behind the field.
- (NSColor *)backgroundColor;
/// Changes the color behind the field.
- (void)setBackgroundColor:(NSColor *)color;
/// How far the field is turned, in degrees.
- (NSInteger)rotation;
/// Turns the field.
- (void)setRotation:(int)rotation;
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
/// How long the text can be, or 0 for any length.
- (NSUInteger)maximumLength;
/// Changes how long the text can be.
- (void)setMaximumLength:(NSUInteger)maxLen;
/// The name of the field. Fields with the same name have the same value.
- (NSString *)fieldName;
/// Changes the name of the field.
- (void)setFieldName:(NSString *)name;
/// Whether the field has several lines.
- (BOOL)isMultiline;
/// Changes whether the field has several lines.
- (void)setIsMultiline:(BOOL)multiline;
@end

#ifdef __cplusplus
}
#endif
