#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationButtonWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A button, check box or radio button.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationButtonWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationButtonWidgetPrivateVars *_private2;
}
/// Which of the three it is.
- (PDFWidgetControlType)controlType;
/// Changes which of the three it is.
- (void)setControlType:(PDFWidgetControlType)type;
/// Whether it is on.
- (NSInteger)state;
/// Turns it on or off.
- (void)setState:(NSInteger)value;
/// The color behind the field.
- (NSColor *)backgroundColor;
/// Changes the color behind the field.
- (void)setBackgroundColor:(NSColor *)color;
/// Whether a radio button can be turned off by a click.
- (BOOL)allowsToggleToOff;
/// Changes whether a radio button can be turned off by a click.
- (void)setAllowsToggleToOff:(BOOL)allowOff;
/// The font of the text.
- (NSFont *)font;
/// Changes the font of the text.
- (void)setFont:(NSFont *)font;
/// The color of the text.
- (NSColor *)fontColor;
/// Changes the color of the text.
- (void)setFontColor:(NSColor *)color;
/// The text on the button.
- (NSString *)caption;
/// Changes the text on the button.
- (void)setCaption:(NSString *)name;
/// The name of the field. Fields with the same name have the same value.
- (NSString *)fieldName;
/// Changes the name of the field.
- (void)setFieldName:(NSString *)name;
/// The value of the field while the button is on.
- (NSString *)onStateValue;
/// Changes the value of the field while the button is on.
- (void)setOnStateValue:(NSString *)name;
@end

#ifdef __cplusplus
}
#endif
