#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVVideoCompositing.h>
#import <AVFoundation/AVSpatialVideoConfiguration.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CoreVideo.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>

@class AVVideoCompositionCoreAnimationTool;
@class AVVideoCompositionInternal;
@class AVVideoCompositionLayerInstruction;
@class AVVideoCompositionInstruction;
@class CIContext;
@class CIImage;
@class AVVideoComposition;
/// What each bright picture says about itself.
typedef NSString *AVVideoCompositionPerFrameHDRDisplayMetadataPolicy __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// What the source said.
extern const AVVideoCompositionPerFrameHDRDisplayMetadataPolicy _Nonnull AVVideoCompositionPerFrameHDRDisplayMetadataPolicyPropagate API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Something new.
extern const AVVideoCompositionPerFrameHDRDisplayMetadataPolicy _Nonnull AVVideoCompositionPerFrameHDRDisplayMetadataPolicyGenerate API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoComposition : NSObject <NSCopying, NSMutableCopying> {
@private
    AVVideoCompositionInternal *_videoComposition;
}
+ (nonnull AVVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(6.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(AVVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
+ (nonnull AVVideoComposition *)videoCompositionWithVideoComposition:(nonnull AVVideoComposition *)videoComposition API_UNAVAILABLE(macos, ios, tvos, visionos, watchos);
@property (readonly, nonatomic, nullable) Class<AVVideoCompositing> customVideoCompositorClass API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) CMTime frameDuration;
@property (readonly, nonatomic) CMPersistentTrackID sourceTrackIDForFrameTiming API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) CGSize renderSize;
@property (readonly, nonatomic) float renderScale API_AVAILABLE(ios(4.0), macos(10.14), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic) NSArray<id<AVVideoCompositionInstruction>> * _Nonnull instructions;
@property (readonly, retain, nonatomic, nullable) AVVideoCompositionCoreAnimationTool *animationTool;
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *sourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic, nullable) NSArray *outputBufferDescription __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic, nonnull) NSArray<AVSpatialVideoConfiguration *> *spatialVideoConfigurations __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoComposition(AVVideoCompositionColorimetery)
@property (readonly, nonatomic, nullable) NSString *colorPrimaries API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSString *colorYCbCrMatrix API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSString *colorTransferFunction API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) AVVideoCompositionPerFrameHDRDisplayMetadataPolicy _Nonnull perFrameHDRDisplayMetadataPolicy API_AVAILABLE(ios(17.0), macos(14.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

@interface AVVideoComposition(AVVideoCompositionFiltering)
+ (nonnull AVVideoComposition *)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier completionHandler:(nonnull void (^)(AVVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVMutableVideoCompositionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVMutableVideoComposition : AVVideoComposition {
@private
    AVMutableVideoCompositionInternal *_mutableVideoComposition;
}
+ (nonnull AVMutableVideoComposition *)videoComposition;
+ (nonnull AVMutableVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(6.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
+ (nonnull AVMutableVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset prototypeInstruction:(nonnull AVVideoCompositionInstruction *)prototypeInstruction API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), tvos(13.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset prototypeInstruction:(nonnull AVVideoCompositionInstruction *)prototypeInstruction completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (retain, nonatomic, nullable) Class<AVVideoCompositing> customVideoCompositorClass API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime frameDuration;
@property (nonatomic) CMPersistentTrackID sourceTrackIDForFrameTiming API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CGSize renderSize;
@property (nonatomic) float renderScale API_AVAILABLE(ios(4.0), macos(10.14), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic) NSArray<id<AVVideoCompositionInstruction>> * _Nonnull instructions;
@property (retain, nonatomic, nullable) AVVideoCompositionCoreAnimationTool *animationTool;
@property (copy, nonatomic, nonnull) NSArray<NSNumber *> *sourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSArray *outputBufferDescription __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVMutableVideoComposition(AVMutableVideoCompositionColorimetery)
@property (copy, nonatomic, nullable) NSString *colorPrimaries API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSString *colorYCbCrMatrix API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSString *colorTransferFunction API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic) AVVideoCompositionPerFrameHDRDisplayMetadataPolicy _Nonnull perFrameHDRDisplayMetadataPolicy API_AVAILABLE(ios(17.0), macos(14.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVMutableVideoComposition(AVMutableVideoCompositionFiltering)
+ (nonnull AVMutableVideoComposition *)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVVideoCompositionInstructionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoCompositionInstruction : NSObject <NSSecureCoding, NSCopying, NSMutableCopying, AVVideoCompositionInstruction> {
@private
    AVVideoCompositionInstructionInternal *_instruction;
}
+ (nonnull AVVideoCompositionInstruction *)videoCompositionInstructionWithInstruction:(nonnull AVVideoCompositionInstruction *)instruction API_UNAVAILABLE(macos, ios, tvos, watchos, visionos);
/// The part of the time that it is about.
@property (readonly, nonatomic) CMTimeRange timeRange;
@property (readonly, retain, nonatomic, nullable) __attribute__((NSObject)) CGColorRef backgroundColor;
@property (readonly, copy, nonatomic) NSArray<AVVideoCompositionLayerInstruction *> * _Nonnull layerInstructions;
@property (readonly, nonatomic) BOOL enablePostProcessing;
@property (readonly, nonatomic, nonnull) NSArray<NSValue *> *requiredSourceTrackIDs API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) CMPersistentTrackID passthroughTrackID API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *requiredSourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVMutableVideoCompositionInstructionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVMutableVideoCompositionInstruction : AVVideoCompositionInstruction {
@private
    AVMutableVideoCompositionInstructionInternal *_mutableInstruction;
}
+ (nonnull instancetype)videoCompositionInstruction;
/// The part of the time that it is about.
@property (assign, nonatomic) CMTimeRange timeRange;
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CGColorRef backgroundColor;
@property (copy, nonatomic) NSArray<AVVideoCompositionLayerInstruction *> * _Nonnull layerInstructions;
@property (assign, nonatomic) BOOL enablePostProcessing;
@property (copy, nonatomic, nonnull) NSArray<NSNumber *> *requiredSourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVVideoCompositionLayerInstructionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoCompositionLayerInstruction : NSObject <NSSecureCoding, NSCopying, NSMutableCopying> {
@private
    AVVideoCompositionLayerInstructionInternal *_layerInstruction;
}
+ (nonnull AVVideoCompositionLayerInstruction *)videoCompositionLayerInstructionWithLayerInstruction:(nonnull AVVideoCompositionLayerInstruction *)instruction API_UNAVAILABLE(macos, ios, tvos, watchos, visionos);
/// The number of the track, which no other one of the asset has.
@property (readonly, assign, nonatomic) CMPersistentTrackID trackID;
- (BOOL)getTransformRampForTime:(CMTime)time startTransform:(nullable CGAffineTransform *)startTransform endTransform:(nullable CGAffineTransform *)endTransform timeRange:(nullable CMTimeRange *)timeRange;
- (BOOL)getOpacityRampForTime:(CMTime)time startOpacity:(nullable float *)startOpacity endOpacity:(nullable float *)endOpacity timeRange:(nullable CMTimeRange *)timeRange;
- (BOOL)getCropRectangleRampForTime:(CMTime)time startCropRectangle:(nullable CGRect *)startCropRectangle endCropRectangle:(nullable CGRect *)endCropRectangle timeRange:(nullable CMTimeRange *)timeRange API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVMutableVideoCompositionLayerInstructionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVMutableVideoCompositionLayerInstruction : AVVideoCompositionLayerInstruction {
@private
    AVMutableVideoCompositionLayerInstructionInternal *_mutableLayerInstruction;
}
+ (nonnull instancetype)videoCompositionLayerInstructionWithAssetTrack:(nonnull AVAssetTrack *)track;
+ (nonnull instancetype)videoCompositionLayerInstruction;
/// The number of the track, which no other one of the asset has.
@property (assign, nonatomic) CMPersistentTrackID trackID;
- (void)setTransformRampFromStartTransform:(CGAffineTransform)startTransform toEndTransform:(CGAffineTransform)endTransform timeRange:(CMTimeRange)timeRange;
- (void)setTransform:(CGAffineTransform)transform atTime:(CMTime)time;
- (void)setOpacityRampFromStartOpacity:(float)startOpacity toEndOpacity:(float)endOpacity timeRange:(CMTimeRange)timeRange;
- (void)setOpacity:(float)opacity atTime:(CMTime)time;
- (void)setCropRectangleRampFromStartCropRectangle:(CGRect)startCropRectangle toEndCropRectangle:(CGRect)endCropRectangle timeRange:(CMTimeRange)timeRange API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)setCropRectangle:(CGRect)cropRectangle atTime:(CMTime)time API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class CALayer;
@class AVVideoCompositionCoreAnimationToolInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoCompositionCoreAnimationTool : NSObject {
@private
    AVVideoCompositionCoreAnimationToolInternal *_videoCompositionTool;
}
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithAdditionalLayer:(nonnull CALayer *)layer asTrackID:(CMPersistentTrackID)trackID;
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithPostProcessingAsVideoLayer:(nonnull CALayer *)videoLayer inLayer:(nonnull CALayer *)animationLayer;
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithPostProcessingAsVideoLayers:(nonnull NSArray<CALayer *> *)videoLayers inLayer:(nonnull CALayer *)animationLayer API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// What a composition of pictures needs.
@interface AVAsset(AVAssetVideoCompositionUtility)
/// A number that no track has.
- (CMPersistentTrackID)unusedTrackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds a number that no track has, without making anyone wait.
- (void)findUnusedTrackIDWithCompletionHandler:(nonnull void (^)(CMPersistentTrackID, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@protocol AVVideoCompositionValidationHandling;

@interface AVVideoComposition(AVVideoCompositionValidation)
- (BOOL)isValidForAsset:(nullable AVAsset *)asset timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(5.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)determineValidityForAsset:(nullable AVAsset *)asset timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_name("isValid(for:timeRange:validationDelegate:)"))) API_DEPRECATED("No longer supported.", macos(13.0, 15.0), ios(16.0, 18.0), tvos(16.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (BOOL)isValidForTracks:(nonnull NSArray<AVAssetTrack *> *)tracks assetDuration:(CMTime)duration timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVVideoCompositionValidationHandling <NSObject>
@optional
- (BOOL)videoComposition:(nonnull AVVideoComposition *)videoComposition shouldContinueValidatingAfterFindingInvalidValueForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)videoComposition:(nonnull AVVideoComposition *)videoComposition shouldContinueValidatingAfterFindingEmptyTimeRange:(CMTimeRange)timeRange API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)videoComposition:(nonnull AVVideoComposition *)videoComposition shouldContinueValidatingAfterFindingInvalidTimeRangeInInstruction:(nonnull id<AVVideoCompositionInstruction>)videoCompositionInstruction API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)videoComposition:(nonnull AVVideoComposition *)videoComposition shouldContinueValidatingAfterFindingInvalidTrackIDInInstruction:(nonnull id<AVVideoCompositionInstruction>)videoCompositionInstruction layerInstruction:(nonnull AVVideoCompositionLayerInstruction *)layerInstruction asset:(nonnull AVAsset *)asset API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
