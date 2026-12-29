//
//  CAFilterPrivate.h
//  SwiftUI_SPI

#ifndef CAFilterPrivate_h
#define CAFilterPrivate_h

#include "SwiftUIBase.h"

#if __has_include(<QuartzCore/CoreAnimation.h>)

#include <RenderBox/RenderBox.h>
#import <QuartzCore/CoreAnimation.h>

// A QuartzCore whose own headers declare the class gives it.
#if __has_include(<QuartzCore/CAFilter.h>)
#import <QuartzCore/CAFilter.h>
#endif

SWIFTUI_ASSUME_NONNULL_BEGIN

#if !__has_include(<QuartzCore/CAFilter.h>)
@interface CAFilter : NSObject

@property (nullable, readonly) NSString *type;

+ (NSArray<NSString *> *)filterTypes;
+ (instancetype)filterWithName:(NSString *)name;
+ (instancetype)filterWithType:(NSString *)type;

@end
#endif

typedef NS_ENUM(uint32_t, CAFilterInputKey) {
    CAFilterInputKeyAlphaValues = 0,
    CAFilterInputKeyAmount = 1,
    CAFilterInputKeyAngle = 2,
    CAFilterInputKeyBias = 3,
    CAFilterInputKeyBlueValues = 4,
    CAFilterInputKeyColor = 5,
    CAFilterInputKeyColorMatrix = 6,
    CAFilterInputKeyDither = 7,
    CAFilterInputKeyGreenValues = 8,
    CAFilterInputKeyHardEdges = 9,
    CAFilterInputKeyMaskImage = 10,
    CAFilterInputKeyNormalizeEdges = 11,
    CAFilterInputKeyPremultipliedAlpha = 12,
    CAFilterInputKeyNormalizeEdgesTransparent = 13,
    CAFilterInputKeyPremultipliedValues = 14,
    CAFilterInputKeyRadius = 15,
    CAFilterInputKeyRedValues = 16,
    CAFilterInputKeyValues = 17,
};

typedef NS_ENUM(uint32_t, CAFilterType) {
    CAFilterTypeAlphaThreshold = 0,
    CAFilterTypeAverageColor = 1,
    CAFilterTypeColorBrightness = 2,
    CAFilterTypeColorContrast = 3,
    CAFilterTypeColorHueRotate = 4,
    CAFilterTypeColorInvert = 5,
    CAFilterTypeColorMatrix = 6,
    CAFilterTypeColorMonochrome = 7,
    CAFilterTypeColorSaturate = 8,
    CAFilterTypeCurves = 9,
    CAFilterTypeGaussianBlur = 10,
    CAFilterTypeLuminanceCurveMap = 11,
    CAFilterTypeLuminanceToAlpha = 12,
    CAFilterTypeMultiplyColor = 13,
    CAFilterTypeVariableBlur = 14,
    CAFilterTypeVibrantColorMatrix = 15,
};

#if __has_include(<QuartzCore/CAFilter.h>)
// A function's Swift name can't make it a member of another module's class; a category can.
@interface CAFilter (SwiftUI_SPI)
+ (instancetype)swiftUI_filterWithKey:(CAFilterType)type SWIFTUI_SWIFT_NAME(init(key:));
- (void)swiftUI_setInput:(id _Nullable)value key:(CAFilterInputKey)key SWIFTUI_SWIFT_NAME(setInput(value:key:));
@end
SWIFTUI_EXPORT CAFilter *_CAFilterCreate(CAFilterType type);
SWIFTUI_EXPORT void _CAFilterSetInput(CAFilter * _Nullable filter, id _Nullable value, CAFilterInputKey key);
#else
SWIFTUI_EXPORT CAFilter *_CAFilterCreate(CAFilterType type) SWIFTUI_SWIFT_NAME(CAFilter.init(key:));
SWIFTUI_EXPORT id _Nullable _CAFilterGetInput(CAFilter *filter, CAFilterInputKey key) SWIFTUI_SWIFT_NAME(CAFilterGetInput(_:key:));
SWIFTUI_EXPORT void _CAFilterSetInput(CAFilter * _Nullable filter, id _Nullable value, CAFilterInputKey key) SWIFTUI_SWIFT_NAME(CAFilter.setInput(self:value:key:));
#endif
SWIFTUI_EXPORT NSMutableArray<CAFilter *> *_CAFilterArrayCreate(void) SWIFTUI_SWIFT_NAME(CAFilterArrayCreate());
SWIFTUI_EXPORT void _CAFilterArrayAppend(NSMutableArray<CAFilter *> *array, CAFilter *filter) SWIFTUI_SWIFT_NAME(CAFilterArrayAppend(_:_:));
SWIFTUI_EXPORT id _Nullable _RBBlendModeGetCompositingFilter(RBBlendMode blendMode, bool compositingGroup) SWIFTUI_SWIFT_NAME(RBBlendModeGetCompositingFilter(_:compositingGroup:));
// Returns normal for nil and -1 for an unrecognized filter name.
SWIFTUI_EXPORT RBBlendMode _CACompositingFilterGetORBBlendMode(id _Nullable filter) SWIFTUI_SWIFT_NAME(CACompositingFilterGetORBBlendMode(_:));

SWIFTUI_ASSUME_NONNULL_END

#endif /* CoreAnimation.h */

#endif /* CAFilterPrivate_h */
