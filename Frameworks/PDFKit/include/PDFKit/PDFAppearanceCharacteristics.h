#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotationUtilities.h>

typedef NSString *const PDFAppearanceCharacteristicsKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyBackgroundColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyBorderColor API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyRotation API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyCaption API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyRolloverCaption API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAppearanceCharacteristicsKey PDFAppearanceCharacteristicsKeyDownCaption API_AVAILABLE(macos(10.13));
@class PDFAppearanceCharacteristicsPrivate;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface PDFAppearanceCharacteristics : NSObject <NSCopying> {
@private
    PDFAppearanceCharacteristicsPrivate *_private;
}
@property (nonatomic) PDFWidgetControlType controlType;
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
@property (copy, nonatomic, nullable) NSColor *borderColor;
@property (nonatomic) NSInteger rotation;
@property (copy, nonatomic, nullable) NSString *caption;
@property (copy, nonatomic, nullable) NSString *rolloverCaption;
@property (copy, nonatomic, nullable) NSString *downCaption;
@property (readonly, copy, nonatomic) NSDictionary * _Nonnull appearanceCharacteristicsKeyValues;
@end

#ifdef __cplusplus
}
#endif
