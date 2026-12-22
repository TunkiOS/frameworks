#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationChoiceWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A list or menu to choose from.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationChoiceWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationChoiceWidgetPrivateVars *_private2;
}
/// The text in the field.
- (NSString *)stringValue;
/// Changes the text in the field.
- (void)setStringValue:(NSString *)value;
/// The color behind the field.
- (NSColor *)backgroundColor;
/// Changes the color behind the field.
- (void)setBackgroundColor:(NSColor *)color;
/// The font of the text.
- (NSFont *)font;
/// Changes the font of the text.
- (void)setFont:(NSFont *)font;
/// The color of the text.
- (NSColor *)fontColor;
/// Changes the color of the text.
- (void)setFontColor:(NSColor *)color;
/// The name of the field. Fields with the same name have the same value.
- (NSString *)fieldName;
/// Changes the name of the field.
- (void)setFieldName:(NSString *)name;
/// Whether it is a list, not a menu.
- (BOOL)isListChoice;
/// Changes whether it is a list, not a menu.
- (void)setIsListChoice:(BOOL)isList;
/// What can be chosen.
- (NSArray *)choices;
/// Changes what can be chosen.
- (void)setChoices:(NSArray *)options;
@end

#ifdef __cplusplus
}
#endif
