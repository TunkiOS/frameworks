#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFPage.h>
#import <PDFKit/PDFAction.h>

typedef NSString *const PDFAnnotationSubtype __attribute__((swift_wrapper(enum)));
typedef NSString *const PDFAnnotationKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAppearanceDictionary API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAppearanceState API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyBorder API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyContents API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyFlags API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDate API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyName API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyPage API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyRect API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeySubtype API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAction API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAdditionalActions API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyBorderStyle API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDefaultAppearance API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDestination API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyHighlightingMode API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyInklist API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyInteriorColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyLinePoints API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyLineEndingStyles API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyIconName API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyOpen API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyParent API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyPopup API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyQuadding API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyQuadPoints API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyTextLabel API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetDownCaption API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetBorderColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetBackgroundColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetCaption API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetDefaultValue API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetFieldFlags API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetFieldType API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetAppearanceDictionary API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetMaxLen API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetOptions API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetRotation API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetRolloverCaption API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetTextLabelUI API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetValue API_AVAILABLE(macos(10.13));
@class PDFAction;
@class PDFBorder;
@class PDFPage;
@class PDFAnnotationPopup;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFAnnotation : NSObject <NSCopying, NSCoding>
- (nonnull instancetype)initWithBounds:(NSRect)bounds forType:(nonnull PDFAnnotationSubtype)annotationType withProperties:(nullable NSDictionary *)properties API_AVAILABLE(macos(10.13)) __attribute__((objc_designated_initializer));
@property (nonatomic, weak, nullable) PDFPage *page;
@property (copy, nonatomic, nullable) NSString *type;
@property (nonatomic) NSRect bounds;
@property (nonatomic) BOOL shouldDisplay;
@property (nonatomic) BOOL shouldPrint;
@property (copy, nonatomic, nullable) NSDate *modificationDate API_AVAILABLE(macos(10.5));
@property (copy, nonatomic, nullable) NSString *userName API_AVAILABLE(macos(10.5));
@property (nonatomic, strong, nullable) PDFAnnotation *popup API_AVAILABLE(macos(10.5));
@property (nonatomic, strong, nullable) PDFBorder *border API_AVAILABLE(macos(10.4));
@property (copy, nonatomic) NSColor *color API_AVAILABLE(macos(10.4));
@property (copy, nonatomic, nullable) NSString *contents API_AVAILABLE(macos(10.5));
@property (nonatomic, strong, nullable) PDFAction *action API_AVAILABLE(macos(10.5));
@property (readonly, nonatomic) BOOL hasAppearanceStream;
@property (getter=isHighlighted, nonatomic) BOOL highlighted API_AVAILABLE(macos(10.13));
- (void)drawWithBox:(PDFDisplayBox)box inContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
- (BOOL)setValue:(nonnull id)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
- (BOOL)setBoolean:(BOOL)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
- (BOOL)setRect:(NSRect)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
@property (readonly, copy, nonatomic) NSDictionary *annotationKeyValues API_AVAILABLE(macos(10.13));
- (nullable id)valueForAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
- (void)removeValueForAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
@end

@interface PDFAnnotation(PDFAnnotationDeprecated)
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary *)dictionary forPage:(nullable PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
- (nonnull instancetype)initWithBounds:(NSRect)bounds API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
@property (readonly, nonatomic, nullable) NSString *toolTip API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
@property (nonatomic, strong, nullable) PDFAction *mouseUpAction API_DEPRECATED("No longer supported.", macos(10.5, 10.13));
- (void)removeAllAppearanceStreams API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
- (void)drawWithBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
@end

__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AppearanceDictionary API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AppearanceState API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Border API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Color API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Contents API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Flags API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Date API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Name API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Page API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Rect API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Subtype API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Action API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AdditionalActions API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_BorderStyle API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_DefaultAppearance API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Destination API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_HighlightingMode API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Inklist API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_InteriorColor API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_LinePoints API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_LineEndingStyles API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_IconName API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Open API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Parent API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Popup API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Quadding API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_QuadPoints API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_TextLabel API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetDefaultValue API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetFieldFlags API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetFieldType API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetAppearanceDictionary API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetMaxLen API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetOptions API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetTextLabelUI API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetValue API_DEPRECATED("No longer supported.", macos(10.12, 10.13));

#ifdef __cplusplus
}
#endif
