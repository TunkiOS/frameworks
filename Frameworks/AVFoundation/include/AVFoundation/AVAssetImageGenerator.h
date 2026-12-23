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
/// Which part of a picture is taken.
typedef NSString *AVAssetImageGeneratorApertureMode __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// Without the edges, and with the right shape.
extern const AVAssetImageGeneratorApertureMode _Nonnull AVAssetImageGeneratorApertureModeCleanAperture API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// With the edges, and with the right shape.
extern const AVAssetImageGeneratorApertureMode _Nonnull AVAssetImageGeneratorApertureModeProductionAperture API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The pixels as they are stored.
extern const AVAssetImageGeneratorApertureMode _Nonnull AVAssetImageGeneratorApertureModeEncodedPixels API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether bright pictures stay so.
typedef NSString *AVAssetImageGeneratorDynamicRangePolicy __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Pictures get the usual range.
extern const AVAssetImageGeneratorDynamicRangePolicy _Nonnull AVAssetImageGeneratorDynamicRangePolicyForceSDR API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Pictures keep the range of the source.
extern const AVAssetImageGeneratorDynamicRangePolicy _Nonnull AVAssetImageGeneratorDynamicRangePolicyMatchSource API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) AVAssetImageGeneratorResult : NSInteger;
typedef enum AVAssetImageGeneratorResult AVAssetImageGeneratorResult;

/// What became of a picture.
enum AVAssetImageGeneratorResult : NSInteger {
    /// It is there.
    AVAssetImageGeneratorSucceeded = 0,
    /// It couldn't be made.
    AVAssetImageGeneratorFailed = 1,
    /// It isn't wanted any more.
    AVAssetImageGeneratorCancelled = 2
};
@class AVAssetImageGenerator;
/// Gets a picture, with the time it was asked for and the one it has.
typedef void (^AVAssetImageGeneratorCompletionHandler)(CMTime, CGImageRef _Nullable, CMTime, AVAssetImageGeneratorResult, NSError * _Nullable);

/// Makes still pictures of an asset at some times.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetImageGenerator : NSObject {
@private
    AVAssetImageGeneratorInternal *_priv;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The asset it belongs to.
@property (readonly, nonatomic, nonnull) AVAsset *asset API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether pictures are turned upright.
@property (nonatomic) BOOL appliesPreferredTrackTransform;
/// The largest size of a picture. Zero is no limit.
@property (nonatomic) CGSize maximumSize;
/// Which part of the picture is taken, and in which shape. Nil is the clean one.
@property (copy, nonatomic, nullable) AVAssetImageGeneratorApertureMode apertureMode;
/// Whether bright pictures stay so.
@property (copy, nonatomic, nonnull) AVAssetImageGeneratorDynamicRangePolicy dynamicRangePolicy API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// How several tracks of pictures become one. Not offered here.
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
/// The object that does this. Nil, as there is none.
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How much earlier than asked for a picture may be. Infinite at first.
@property (nonatomic) CMTime requestedTimeToleranceBefore API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How much later than asked for a picture may be. Infinite at first.
@property (nonatomic) CMTime requestedTimeToleranceAfter API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// One for an asset.
+ (nonnull instancetype)assetImageGeneratorWithAsset:(nonnull AVAsset *)asset;
/// Makes one for an asset.
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset __attribute__((objc_designated_initializer));
/// The picture at a time, and which time it really has. The caller waits for it and releases it.
- (nullable CGImageRef)copyCGImageAtTime:(CMTime)requestedTime actualTime:(nullable CMTime *)actualTime error:(NSError * _Nullable * _Nullable)outError __attribute__((cf_returns_retained)) API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// Makes the pictures at some times, and calls back for each.
- (void)generateCGImagesAsynchronouslyForTimes:(nonnull NSArray<NSValue *> *)requestedTimes completionHandler:(nonnull AVAssetImageGeneratorCompletionHandler)handler __attribute__((swift_async(none)));
/// Makes the picture at a time, and calls back with it.
- (void)generateCGImageAsynchronouslyForTime:(CMTime)requestedTime completionHandler:(nonnull void (^)(CGImageRef _Nullable, CMTime, NSError * _Nullable))handler __attribute__((swift_async(swift_private, 2))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stops making pictures. Those that weren't made are reported as cancelled.
- (void)cancelAllCGImageGeneration;
@end

#ifdef __cplusplus
}
#endif
