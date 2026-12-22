#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationChoiceWidgetPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationChoiceWidget : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationChoiceWidgetPrivateVars *_private2;
}
- (NSString *)stringValue;
- (void)setStringValue:(NSString *)value;
- (NSColor *)backgroundColor;
- (void)setBackgroundColor:(NSColor *)color;
- (NSFont *)font;
- (void)setFont:(NSFont *)font;
- (NSColor *)fontColor;
- (void)setFontColor:(NSColor *)color;
- (NSString *)fieldName;
- (void)setFieldName:(NSString *)name;
- (BOOL)isListChoice;
- (void)setIsListChoice:(BOOL)isList;
- (NSArray *)choices;
- (void)setChoices:(NSArray *)options;
@end

#ifdef __cplusplus
}
#endif
