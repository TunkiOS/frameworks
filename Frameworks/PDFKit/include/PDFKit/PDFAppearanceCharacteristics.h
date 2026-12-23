#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotationUtilities.h>

/// The name of a value in the dictionary of a field's look.
typedef NSString *const PDFAppearanceCharacteristicsKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The color behind the field (`BG`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyBackgroundColor API_AVAILABLE(macos(10.13));
/// The color of the border (`BC`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyBorderColor API_AVAILABLE(macos(10.13));
/// How far the field is turned (`R`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyRotation API_AVAILABLE(macos(10.13));
/// The text of a button (`CA`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyCaption API_AVAILABLE(macos(10.13));
/// The text of a button while the mouse is over it (`RC`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyRolloverCaption API_AVAILABLE(macos(10.13));
/// The text of a button while the mouse is down (`AC`).
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyDownCaption API_AVAILABLE(macos(10.13));
@class PDFAppearanceCharacteristicsPrivate;

/// The look of a field.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface PDFAppearanceCharacteristics : NSObject <NSCopying> {
@private
    PDFAppearanceCharacteristicsPrivate *_private;
}
/// What kind of button it is.
@property (nonatomic) PDFWidgetControlType controlType;
/// The color behind the field.
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
/// The color of the border.
@property (copy, nonatomic, nullable) NSColor *borderColor;
/// How far the field is turned, in degrees.
@property (nonatomic) NSInteger rotation;
/// The text of a button.
@property (copy, nonatomic, nullable) NSString *caption;
/// The text of a button while the mouse is over it.
@property (copy, nonatomic, nullable) NSString *rolloverCaption;
/// The text of a button while the mouse is down.
@property (copy, nonatomic, nullable) NSString *downCaption;
/// All values as they are in the file.
@property (readonly, copy, nonatomic) NSDictionary * _Nonnull appearanceCharacteristicsKeyValues;
@end

#ifdef __cplusplus
}
#endif
