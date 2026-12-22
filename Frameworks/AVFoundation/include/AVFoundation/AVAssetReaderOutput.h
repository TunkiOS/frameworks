#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVVideoComposition.h>
#import <AVFoundation/AVAudioProcessingSettings.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVAssetTrack;
@class AVAudioMixInputParameters;
@class AVAudioMix;
@class AVVideoComposition;
@class AVAssetReaderOutputInternal;
@class AVCaption;
@class AVCaptionGroup;
@class AVAssetReaderOutputCaptionAdaptorInternal;
@protocol AVAssetReaderCaptionValidationHandling;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutput : NSObject {
@private
    AVAssetReaderOutputInternal *_internal;
}
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (nonatomic) BOOL alwaysCopiesSampleData API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nullable CMSampleBufferRef)copyNextSampleBuffer __attribute__((cf_returns_retained));
@end

API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutput(AVAssetReaderOutputRandomAccess)
@property (nonatomic) BOOL supportsRandomAccess API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)resetForReadingTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)markConfigurationAsFinal API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderTrackOutputInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderTrackOutput : AVAssetReaderOutput {
@private
    AVAssetReaderTrackOutputInternal *_trackOutputInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderTrackOutputWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetTrack * _Nonnull track;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *outputSettings;
@property (copy, nonatomic) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderAudioMixOutputInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderAudioMixOutput : AVAssetReaderOutput {
@private
    AVAssetReaderAudioMixOutputInternal *_audioMixOutputInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderAudioMixOutputWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings;
- (nonnull instancetype)initWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull audioTracks;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
@property (copy, nonatomic) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderVideoCompositionOutputInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderVideoCompositionOutput : AVAssetReaderOutput {
@private
    AVAssetReaderVideoCompositionOutputInternal *_videoCompositionOutputInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderVideoCompositionOutputWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings;
- (nonnull instancetype)initWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull videoTracks;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *videoSettings;
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVTimedMetadataGroup;
@class AVAssetReaderOutputMetadataAdaptorInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutputMetadataAdaptor : NSObject {
@private
    AVAssetReaderOutputMetadataAdaptorInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderOutputMetadataAdaptorWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput;
- (nonnull instancetype)initWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetReaderTrackOutput * _Nonnull assetReaderTrackOutput;
- (nullable AVTimedMetadataGroup *)nextTimedMetadataGroup;
@end

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVAssetReaderOutputCaptionAdaptor : NSObject {
@private
    AVAssetReaderOutputCaptionAdaptorInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderOutputCaptionAdaptorWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput;
- (nonnull instancetype)initWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput;
@property (readonly, nonatomic) AVAssetReaderTrackOutput * _Nonnull assetReaderTrackOutput;
- (nullable AVCaptionGroup *)nextCaptionGroup;
- (nonnull NSArray<AVCaption *> *)captionsNotPresentInPreviousGroupsInCaptionGroup:(nonnull AVCaptionGroup *)captionGroup;
@end

API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVAssetReaderOutputCaptionAdaptor(AVAssetReaderCaptionValidation)
@property (weak) id<AVAssetReaderCaptionValidationHandling> _Nullable validationDelegate;
@end

API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol AVAssetReaderCaptionValidationHandling <NSObject>
@optional
- (void)captionAdaptor:(nonnull AVAssetReaderOutputCaptionAdaptor *)adaptor didVendCaption:(nonnull AVCaption *)caption skippingUnsupportedSourceSyntaxElements:(nonnull NSArray<NSString *> *)syntaxElements;
@end

@class AVAssetReaderSampleReferenceOutputInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderSampleReferenceOutput : AVAssetReaderOutput {
@private
    AVAssetReaderSampleReferenceOutputInternal *_sampleReferenceOutputInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderSampleReferenceOutputWithTrack:(nonnull AVAssetTrack *)track;
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetTrack * _Nonnull track;
@end

#ifdef __cplusplus
}
#endif
