#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreGraphics/CoreGraphics.h>

@class AVAsset;
@class AVVideoComposition;
@class AVAssetImageGeneratorInternal;
@protocol AVVideoCompositing;
typedef NSString *AVAssetImageGeneratorApertureMode __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
extern "C" {
#endif

extern const AVAssetImageGeneratorApertureMode AVAssetImageGeneratorApertureModeCleanAperture API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVAssetImageGeneratorApertureMode AVAssetImageGeneratorApertureModeProductionAperture API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVAssetImageGeneratorApertureMode AVAssetImageGeneratorApertureModeEncodedPixels API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
typedef NSString *AVAssetImageGeneratorDynamicRangePolicy __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
extern const AVAssetImageGeneratorDynamicRangePolicy AVAssetImageGeneratorDynamicRangePolicyForceSDR API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
extern const AVAssetImageGeneratorDynamicRangePolicy AVAssetImageGeneratorDynamicRangePolicyMatchSource API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) AVAssetImageGeneratorResult : NSInteger;
typedef enum AVAssetImageGeneratorResult AVAssetImageGeneratorResult;

enum AVAssetImageGeneratorResult : NSInteger {
    AVAssetImageGeneratorSucceeded = 0,
    AVAssetImageGeneratorFailed = 1,
    AVAssetImageGeneratorCancelled = 2
};
@class AVAssetImageGenerator;
typedef void (^AVAssetImageGeneratorCompletionHandler)(CMTime, CGImageRef _Nullable, CMTime, AVAssetImageGeneratorResult, NSError * _Nullable);

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetImageGenerator : NSObject {
@private
    AVAssetImageGeneratorInternal *_priv;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVAsset *asset API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL appliesPreferredTrackTransform;
@property (nonatomic) CGSize maximumSize;
@property (copy, nonatomic, nullable) AVAssetImageGeneratorApertureMode apertureMode;
@property (copy, nonatomic) AVAssetImageGeneratorDynamicRangePolicy dynamicRangePolicy API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime requestedTimeToleranceBefore API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime requestedTimeToleranceAfter API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
+ (nonnull instancetype)assetImageGeneratorWithAsset:(nonnull AVAsset *)asset;
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset __attribute__((objc_designated_initializer));
- (nullable CGImageRef)copyCGImageAtTime:(CMTime)requestedTime actualTime:(nullable CMTime *)actualTime error:(NSError * _Nullable * _Nullable)outError __attribute__((cf_returns_retained)) API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)generateCGImagesAsynchronouslyForTimes:(nonnull NSArray<NSValue *> *)requestedTimes completionHandler:(nonnull AVAssetImageGeneratorCompletionHandler)handler __attribute__((swift_async(none)));
- (void)generateCGImageAsynchronouslyForTime:(CMTime)requestedTime completionHandler:(nonnull void (^)(CGImageRef _Nullable, CMTime, NSError * _Nullable))handler __attribute__((swift_async(swift_private, 2))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)cancelAllCGImageGeneration;
@end

#ifdef __cplusplus
}
#endif
