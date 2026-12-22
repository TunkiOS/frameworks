#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNSpatialAudioRenderingStyle : NSInteger;
typedef enum CNSpatialAudioRenderingStyle CNSpatialAudioRenderingStyle;

enum API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos) CNSpatialAudioRenderingStyle : NSInteger {
    CNSpatialAudioRenderingStyleCinematic = 0,
    CNSpatialAudioRenderingStyleStudio = 1,
    CNSpatialAudioRenderingStyleInFrame = 2,
    CNSpatialAudioRenderingStyleCinematicBackgroundStem = 3,
    CNSpatialAudioRenderingStyleCinematicForegroundStem = 4,
    CNSpatialAudioRenderingStyleStudioForegroundStem = 5,
    CNSpatialAudioRenderingStyleInFrameForegroundStem = 6,
    CNSpatialAudioRenderingStyleStandard = 7,
    CNSpatialAudioRenderingStyleStudioBackgroundStem = 8,
    CNSpatialAudioRenderingStyleInFrameBackgroundStem = 9
};
enum __attribute__((enum_extensibility(open))) CNSpatialAudioContentType : NSInteger;
typedef enum CNSpatialAudioContentType CNSpatialAudioContentType;

enum API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos) CNSpatialAudioContentType : NSInteger {
    CNSpatialAudioContentTypeStereo,
    CNSpatialAudioContentTypeSpatial
};

__attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos)
@interface CNAssetSpatialAudioInfo : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, class) BOOL isSupported;
+ (void)checkIfContainsSpatialAudio:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(BOOL))completionHandler;
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNAssetSpatialAudioInfo * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

@interface CNAssetSpatialAudioInfo(Properties)
@property (readonly, nonatomic) AVAssetTrack * _Nonnull defaultSpatialAudioTrack;
@property (readonly, nonatomic) float defaultEffectIntensity;
@property (readonly, nonatomic) CNSpatialAudioRenderingStyle defaultRenderingStyle;
@property (readonly, nonatomic) NSData * _Nonnull spatialAudioMixMetadata;
@end

@interface CNAssetSpatialAudioInfo(SynthesizeAVFoundationObjects)
- (nonnull AVAudioMix *)audioMixWithEffectIntensity:(float)effectIntensity renderingStyle:(CNSpatialAudioRenderingStyle)renderingStyle;
- (nonnull NSDictionary<NSString *,id> *)assetReaderOutputSettingsForContentType:(CNSpatialAudioContentType)contentType;
- (nonnull NSDictionary<NSString *,id> *)assetWriterInputSettingsForContentType:(CNSpatialAudioContentType)contentType;
@end

#ifdef __cplusplus
}
#endif
