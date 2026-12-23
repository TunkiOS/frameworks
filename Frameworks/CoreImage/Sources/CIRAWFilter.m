// Raw files: none is decoded here, so no filter for one can be made. The settings of an instance are kept, and do nothing.
#import "Internal.h"
#import <objc/runtime.h>

@implementation CIRAWFilter

/// The settings, by the names of their properties.
static NSMutableDictionary *Settings(CIRAWFilter *filter) {
    NSMutableDictionary *settings = objc_getAssociatedObject(filter, "settings");
    if (!settings) objc_setAssociatedObject(filter, "settings", settings = [NSMutableDictionary dictionary], OBJC_ASSOCIATION_RETAIN);
    return settings;
}

#define NUMBER(type, get, set, read) - (type)get { return [Settings(self)[@#get] read]; } - (void)set:(type)value { Settings(self)[@#get] = @(value); }
#define POINT(type, get, set) - (type)get { return [Settings(self)[@#get] pointValue]; } - (void)set:(type)value { Settings(self)[@#get] = [NSValue valueWithPoint:value]; }
#define OBJECT(type, get, set) - (type)get { return Settings(self)[@#get]; } - (void)set:(type)value { Settings(self)[@#get] = value; }
NUMBER(CGImagePropertyOrientation, orientation, setOrientation, unsignedIntValue)
NUMBER(BOOL, isDraftModeEnabled, setDraftModeEnabled, boolValue)
OBJECT(CIRAWDecoderVersion, decoderVersion, setDecoderVersion)
NUMBER(float, scaleFactor, setScaleFactor, floatValue)
NUMBER(float, exposure, setExposure, floatValue)
NUMBER(float, baselineExposure, setBaselineExposure, floatValue)
NUMBER(float, shadowBias, setShadowBias, floatValue)
NUMBER(float, boostAmount, setBoostAmount, floatValue)
NUMBER(float, boostShadowAmount, setBoostShadowAmount, floatValue)
NUMBER(BOOL, isHighlightRecoveryEnabled, setHighlightRecoveryEnabled, boolValue)
NUMBER(BOOL, isGamutMappingEnabled, setGamutMappingEnabled, boolValue)
NUMBER(BOOL, isLensCorrectionEnabled, setLensCorrectionEnabled, boolValue)
NUMBER(float, luminanceNoiseReductionAmount, setLuminanceNoiseReductionAmount, floatValue)
NUMBER(float, colorNoiseReductionAmount, setColorNoiseReductionAmount, floatValue)
NUMBER(float, sharpnessAmount, setSharpnessAmount, floatValue)
NUMBER(float, contrastAmount, setContrastAmount, floatValue)
NUMBER(float, detailAmount, setDetailAmount, floatValue)
NUMBER(float, moireReductionAmount, setMoireReductionAmount, floatValue)
NUMBER(float, despeckleAmount, setDespeckleAmount, floatValue)
NUMBER(float, localToneMapAmount, setLocalToneMapAmount, floatValue)
NUMBER(float, extendedDynamicRangeAmount, setExtendedDynamicRangeAmount, floatValue)
POINT(CGPoint, neutralChromaticity, setNeutralChromaticity)
POINT(CGPoint, neutralLocation, setNeutralLocation)
NUMBER(float, neutralTemperature, setNeutralTemperature, floatValue)
NUMBER(float, neutralTint, setNeutralTint, floatValue)
OBJECT(CIFilter *, linearSpaceFilter, setLinearSpaceFilter)

+ (NSArray<NSString *> *)supportedCameraModels { return @[]; }
+ (NSArray<NSString *> *)supportedCameraModelsWithVersion:(CIRAWDecoderVersion)version { return @[]; }
- (nonnull NSProgress *)downloadResourcesWithTimeout:(NSTimeInterval)timeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler {
    completionHandler(nil);
    return [NSProgress progressWithTotalUnitCount:0];
}
+ (nonnull NSProgress *)downloadAllResourcesWithTimeout:(NSTimeInterval)timeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler {
    completionHandler(nil);
    return [NSProgress progressWithTotalUnitCount:0];
}
- (NSArray<CIRAWDecoderVersion> *)supportedDecoderVersions { return @[]; }
- (CGSize)nativeSize { return CGSizeZero; }
- (NSDictionary *)properties { return @{}; }
- (BOOL)isHighlightRecoverySupported { return NO; }
- (BOOL)isLensCorrectionSupported { return NO; }
- (BOOL)isLuminanceNoiseReductionSupported { return NO; }
- (BOOL)isColorNoiseReductionSupported { return NO; }
- (BOOL)isSharpnessSupported { return NO; }
- (BOOL)isContrastSupported { return NO; }
- (BOOL)isDetailSupported { return NO; }
- (BOOL)isMoireReductionSupported { return NO; }
- (BOOL)isDespeckleSupported { return NO; }
- (BOOL)isLocalToneMapSupported { return NO; }
- (CIImage *)previewImage { return nil; }
- (CIImage *)portraitEffectsMatte { return nil; }
- (CIImage *)semanticSegmentationSkinMatte { return nil; }
- (CIImage *)semanticSegmentationHairMatte { return nil; }
- (CIImage *)semanticSegmentationGlassesMatte { return nil; }
- (CIImage *)semanticSegmentationSkyMatte { return nil; }
- (CIImage *)semanticSegmentationTeethMatte { return nil; }
+ (instancetype)filterWithImageURL:(NSURL *)url { return nil; }
+ (instancetype)filterWithImageData:(NSData *)data identifierHint:(NSString *)identifierHint { return nil; }
+ (instancetype)filterWithCVPixelBuffer:(CVPixelBufferRef)buffer properties:(NSDictionary *)properties { return nil; }

@end
