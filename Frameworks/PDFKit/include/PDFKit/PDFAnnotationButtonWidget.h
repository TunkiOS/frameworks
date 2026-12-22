#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

@class PDFAnnotationButtonWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationButtonWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationButtonWidgetPrivateVars *_private2;
}
- (PDFWidgetControlType)controlType;
- (void)setControlType:(PDFWidgetControlType)type;
- (NSInteger)state;
- (void)setState:(NSInteger)value;
- (NSColor *)backgroundColor;
- (void)setBackgroundColor:(NSColor *)color;
- (BOOL)allowsToggleToOff;
- (void)setAllowsToggleToOff:(BOOL)allowOff;
- (NSFont *)font;
- (void)setFont:(NSFont *)font;
- (NSColor *)fontColor;
- (void)setFontColor:(NSColor *)color;
- (NSString *)caption;
- (void)setCaption:(NSString *)name;
- (NSString *)fieldName;
- (void)setFieldName:(NSString *)name;
- (NSString *)onStateValue;
- (void)setOnStateValue:(NSString *)name;
@end

#ifdef __cplusplus
}
#endif
