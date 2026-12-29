//
//  CAFilterPrivate.m
//  SwiftUI_SPI

#import "CAFilterPrivate.h"

#if __has_include(<QuartzCore/CoreAnimation.h>)

extern NSString * const kCAFilterAlphaThreshold;
extern NSString * const kCAFilterAverageColor;
extern NSString * const kCAFilterColorBrightness;
extern NSString * const kCAFilterColorContrast;
extern NSString * const kCAFilterColorHueRotate;
extern NSString * const kCAFilterColorInvert;
extern NSString * const kCAFilterColorMatrix;
extern NSString * const kCAFilterColorMonochrome;
extern NSString * const kCAFilterColorSaturate;
extern NSString * const kCAFilterCurves;
extern NSString * const kCAFilterGaussianBlur;
extern NSString * const kCAFilterLuminanceCurveMap;
extern NSString * const kCAFilterLuminanceToAlpha;
extern NSString * const kCAFilterMultiplyColor;
extern NSString * const kCAFilterVariableBlur;
extern NSString * const kCAFilterVibrantColorMatrix;

extern NSString * const kCAFilterClear;
extern NSString * const kCAFilterColorBlendMode;
extern NSString * const kCAFilterColorBurnBlendMode;
extern NSString * const kCAFilterColorDodgeBlendMode;
extern NSString * const kCAFilterCopy;
extern NSString * const kCAFilterDarkenBlendMode;
extern NSString * const kCAFilterDarkenSourceOver;
extern NSString * const kCAFilterDestAtop;
extern NSString * const kCAFilterDestIn;
extern NSString * const kCAFilterDestOut;
extern NSString * const kCAFilterDestOver;
extern NSString * const kCAFilterDifferenceBlendMode;
extern NSString * const kCAFilterDivideBlendMode;
extern NSString * const kCAFilterExclusionBlendMode;
extern NSString * const kCAFilterHardLightBlendMode;
extern NSString * const kCAFilterHueBlendMode;
extern NSString * const kCAFilterLightenBlendMode;
extern NSString * const kCAFilterLightenSourceOver;
extern NSString * const kCAFilterLinearBurnBlendMode;
extern NSString * const kCAFilterLinearDodgeBlendMode;
extern NSString * const kCAFilterLinearLightBlendMode;
extern NSString * const kCAFilterLuminosityBlendMode;
extern NSString * const kCAFilterMaximum;
extern NSString * const kCAFilterMultiplyBlendMode;
extern NSString * const kCAFilterOverlayBlendMode;
extern NSString * const kCAFilterPinLightBlendMode;
extern NSString * const kCAFilterPlusD;
extern NSString * const kCAFilterPlusL;
extern NSString * const kCAFilterSaturationBlendMode;
extern NSString * const kCAFilterScreenBlendMode;
extern NSString * const kCAFilterSoftLightBlendMode;
extern NSString * const kCAFilterSourceAtop;
extern NSString * const kCAFilterSourceIn;
extern NSString * const kCAFilterSourceOut;
extern NSString * const kCAFilterSubtractBlendMode;
extern NSString * const kCAFilterXor;

extern NSString * const kCAFilterInputAlphaValues;
extern NSString * const kCAFilterInputAmount;
extern NSString * const kCAFilterInputAngle;
extern NSString * const kCAFilterInputBias;
extern NSString * const kCAFilterInputBlueValues;
extern NSString * const kCAFilterInputColor;
extern NSString * const kCAFilterInputColorMatrix;
extern NSString * const kCAFilterInputDither;
extern NSString * const kCAFilterInputGreenValues;
extern NSString * const kCAFilterInputHardEdges;
extern NSString * const kCAFilterInputNormalizeEdges;
extern NSString * const kCAFilterInputPremultipliedValues;
extern NSString * const kCAFilterInputRadius;
extern NSString * const kCAFilterInputRedValues;
extern NSString * const kCAFilterInputValues;

static NSString *SwiftUICAFilterType(CAFilterType type) {
    static NSString * const * const types[] = {
        &kCAFilterAlphaThreshold,
        &kCAFilterAverageColor,
        &kCAFilterColorBrightness,
        &kCAFilterColorContrast,
        &kCAFilterColorHueRotate,
        &kCAFilterColorInvert,
        &kCAFilterColorMatrix,
        &kCAFilterColorMonochrome,
        &kCAFilterColorSaturate,
        &kCAFilterCurves,
        &kCAFilterGaussianBlur,
        &kCAFilterLuminanceCurveMap,
        &kCAFilterLuminanceToAlpha,
        &kCAFilterMultiplyColor,
        &kCAFilterVariableBlur,
        &kCAFilterVibrantColorMatrix,
    };
    return *types[type];
}

static NSString *_CAFilterInputKey(CAFilterInputKey key) __attribute__((noinline));

CAFilter *_CAFilterCreate(CAFilterType type) {
    NSString *filterType;
    if (type <= 15) {
        filterType = SwiftUICAFilterType(type);
    }
    return [CAFilter filterWithType:filterType];
}

id _CAFilterGetInput(CAFilter *filter, CAFilterInputKey key) {
    return [filter valueForKey:_CAFilterInputKey(key)];
}

static NSString *_CAFilterInputKey(CAFilterInputKey key) {
    switch (key) {
        case CAFilterInputKeyAlphaValues: return kCAFilterInputAlphaValues;
        case CAFilterInputKeyAmount: return kCAFilterInputAmount;
        case CAFilterInputKeyAngle: return kCAFilterInputAngle;
        case CAFilterInputKeyBias: return kCAFilterInputBias;
        case CAFilterInputKeyBlueValues: return kCAFilterInputBlueValues;
        case CAFilterInputKeyColor: return kCAFilterInputColor;
        case CAFilterInputKeyColorMatrix: return kCAFilterInputColorMatrix;
        case CAFilterInputKeyDither: return kCAFilterInputDither;
        case CAFilterInputKeyGreenValues: return kCAFilterInputGreenValues;
        case CAFilterInputKeyHardEdges: return kCAFilterInputHardEdges;
        case CAFilterInputKeyMaskImage: return @"inputMaskImage";
        case CAFilterInputKeyNormalizeEdges: return kCAFilterInputNormalizeEdges;
        case CAFilterInputKeyPremultipliedAlpha: return @"inputPremultipliedAlpha";
        case CAFilterInputKeyNormalizeEdgesTransparent: return @"inputNormalizeEdgesTransparent";
        case CAFilterInputKeyPremultipliedValues: return kCAFilterInputPremultipliedValues;
        case CAFilterInputKeyRadius: return kCAFilterInputRadius;
        case CAFilterInputKeyRedValues: return kCAFilterInputRedValues;
        case CAFilterInputKeyValues: return kCAFilterInputValues;
        default: return @"inputMaskImage";
    }
}

void _CAFilterSetInput(CAFilter *filter, id value, CAFilterInputKey key) {
    [filter setValue:value forKey:_CAFilterInputKey(key)];
}

#if __has_include(<QuartzCore/CAFilter.h>)
@implementation CAFilter (SwiftUI_SPI)
+ (instancetype)swiftUI_filterWithKey:(CAFilterType)type {
    return _CAFilterCreate(type);
}
- (void)swiftUI_setInput:(id)value key:(CAFilterInputKey)key {
    _CAFilterSetInput(self, value, key);
}
@end
#endif

NSMutableArray<CAFilter *> *_CAFilterArrayCreate(void) {
    return CFBridgingRelease(CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks));
}

void _CAFilterArrayAppend(NSMutableArray<CAFilter *> *array, CAFilter *filter) {
    CFArrayAppendValue((__bridge CFMutableArrayRef)array, (__bridge const void *)filter);
}

id _RBBlendModeGetCompositingFilter(RBBlendMode blendMode, bool compositingGroup) {
    switch (blendMode) {
        case RBBlendModeMultiply: return kCAFilterMultiplyBlendMode;
        case RBBlendModeScreen: return kCAFilterScreenBlendMode;
        case RBBlendModeOverlay: return kCAFilterOverlayBlendMode;
        case RBBlendModeDarken: return kCAFilterDarkenBlendMode;
        case RBBlendModeLighten: return kCAFilterLightenBlendMode;
        case RBBlendModeColorDodge: return kCAFilterColorDodgeBlendMode;
        case RBBlendModeColorBurn: return kCAFilterColorBurnBlendMode;
        case RBBlendModeSoftLight: return kCAFilterSoftLightBlendMode;
        case RBBlendModeHardLight: return kCAFilterHardLightBlendMode;
        case RBBlendModeDifference: return kCAFilterDifferenceBlendMode;
        case RBBlendModeExclusion: return kCAFilterExclusionBlendMode;
        case RBBlendModeHue: return kCAFilterHueBlendMode;
        case RBBlendModeSaturation: return kCAFilterSaturationBlendMode;
        case RBBlendModeColor: return kCAFilterColorBlendMode;
        case RBBlendModeLuminosity: return kCAFilterLuminosityBlendMode;
        case RBBlendModeClear: return kCAFilterClear;
        case RBBlendModeCopy: return kCAFilterCopy;
        case RBBlendModeSourceIn: return kCAFilterSourceIn;
        case RBBlendModeSourceOut: return kCAFilterSourceOut;
        case RBBlendModeSourceAtop: return kCAFilterSourceAtop;
        case RBBlendModeDestinationOver: return kCAFilterDestOver;
        case RBBlendModeDestinationIn: return kCAFilterDestIn;
        case RBBlendModeDestinationOut: return kCAFilterDestOut;
        case RBBlendModeDestinationAtop: return kCAFilterDestAtop;
        case RBBlendModeXOR: return kCAFilterXor;
        case RBBlendModePlusDarker: return kCAFilterPlusD;
        case RBBlendModePlusLighter: return kCAFilterPlusL;
        case RBBlendModeLinearDodge: return kCAFilterLinearDodgeBlendMode;
        case RBBlendModeLinearBurn: return kCAFilterLinearBurnBlendMode;
        case RBBlendModeLinearLight: return kCAFilterLinearLightBlendMode;
        case RBBlendModePinLight: return kCAFilterPinLightBlendMode;
        case RBBlendModeSubtract: return kCAFilterSubtractBlendMode;
        case RBBlendModeDivide: return kCAFilterDivideBlendMode;
        case RBBlendModeMaximum: return kCAFilterMaximum;
        case RBBlendModeDarkenSourceOver: return kCAFilterDarkenSourceOver;
        case RBBlendModeLightenSourceOver: return kCAFilterLightenSourceOver;
        default: return nil;
    }
}

RBBlendMode _CACompositingFilterGetORBBlendMode(id filter) {
    if (!filter) {
        return RBBlendModeNormal;
    }
    if ([filter isEqualToString:kCAFilterMultiplyBlendMode]) {
        return RBBlendModeMultiply;
    }
    if ([filter isEqualToString:kCAFilterScreenBlendMode]) {
        return RBBlendModeScreen;
    }
    if ([filter isEqualToString:kCAFilterOverlayBlendMode]) {
        return RBBlendModeOverlay;
    }
    if ([filter isEqualToString:kCAFilterDarkenBlendMode]) {
        return RBBlendModeDarken;
    }
    if ([filter isEqualToString:kCAFilterLightenBlendMode]) {
        return RBBlendModeLighten;
    }
    if ([filter isEqualToString:kCAFilterColorDodgeBlendMode]) {
        return RBBlendModeColorDodge;
    }
    if ([filter isEqualToString:kCAFilterColorBurnBlendMode]) {
        return RBBlendModeColorBurn;
    }
    if ([filter isEqualToString:kCAFilterSoftLightBlendMode]) {
        return RBBlendModeSoftLight;
    }
    if ([filter isEqualToString:kCAFilterHardLightBlendMode]) {
        return RBBlendModeHardLight;
    }
    if ([filter isEqualToString:kCAFilterDifferenceBlendMode]) {
        return RBBlendModeDifference;
    }
    if ([filter isEqualToString:kCAFilterExclusionBlendMode]) {
        return RBBlendModeExclusion;
    }
    if ([filter isEqualToString:kCAFilterHueBlendMode]) {
        return RBBlendModeHue;
    }
    if ([filter isEqualToString:kCAFilterSaturationBlendMode]) {
        return RBBlendModeSaturation;
    }
    if ([filter isEqualToString:kCAFilterColorBlendMode]) {
        return RBBlendModeColor;
    }
    if ([filter isEqualToString:kCAFilterLuminosityBlendMode]) {
        return RBBlendModeLuminosity;
    }
    if ([filter isEqualToString:kCAFilterClear]) {
        return RBBlendModeClear;
    }
    if ([filter isEqualToString:kCAFilterCopy]) {
        return RBBlendModeCopy;
    }
    if ([filter isEqualToString:kCAFilterSourceIn]) {
        return RBBlendModeSourceIn;
    }
    if ([filter isEqualToString:kCAFilterSourceOut]) {
        return RBBlendModeSourceOut;
    }
    if ([filter isEqualToString:kCAFilterSourceAtop]) {
        return RBBlendModeSourceAtop;
    }
    if ([filter isEqualToString:kCAFilterDestOver]) {
        return RBBlendModeDestinationOver;
    }
    if ([filter isEqualToString:kCAFilterDestIn]) {
        return RBBlendModeDestinationIn;
    }
    if ([filter isEqualToString:kCAFilterDestOut]) {
        return RBBlendModeDestinationOut;
    }
    if ([filter isEqualToString:kCAFilterDestAtop]) {
        return RBBlendModeDestinationAtop;
    }
    if ([filter isEqualToString:kCAFilterXor]) {
        return RBBlendModeXOR;
    }
    if ([filter isEqualToString:kCAFilterPlusD]) {
        return RBBlendModePlusDarker;
    }
    if ([filter isEqualToString:kCAFilterPlusL]) {
        return RBBlendModePlusLighter;
    }
    if ([filter isEqualToString:kCAFilterLinearDodgeBlendMode]) {
        return RBBlendModeLinearDodge;
    }
    if ([filter isEqualToString:kCAFilterLinearBurnBlendMode]) {
        return RBBlendModeLinearBurn;
    }
    if ([filter isEqualToString:kCAFilterLinearLightBlendMode]) {
        return RBBlendModeLinearLight;
    }
    if ([filter isEqualToString:kCAFilterPinLightBlendMode]) {
        return RBBlendModePinLight;
    }
    if ([filter isEqualToString:kCAFilterSubtractBlendMode]) {
        return RBBlendModeSubtract;
    }
    if ([filter isEqualToString:kCAFilterDivideBlendMode]) {
        return RBBlendModeDivide;
    }
    if ([filter isEqualToString:kCAFilterMaximum]) {
        return RBBlendModeMaximum;
    }
    if ([filter isEqualToString:kCAFilterDarkenSourceOver]) {
        return RBBlendModeDarkenSourceOver;
    }
    if ([filter isEqualToString:kCAFilterLightenSourceOver]) {
        return RBBlendModeLightenSourceOver;
    }
    return (RBBlendMode)-1;
}

#endif /* CoreAnimation.h */
