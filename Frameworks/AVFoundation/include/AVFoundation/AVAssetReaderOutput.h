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

/// Where samples of a reader come out.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutput : NSObject {
@private
    AVAssetReaderOutputInternal *_internal;
}
/// The type of its samples.
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
/// Whether the caller may change what it gets. If not, it may be shared.
@property (nonatomic) BOOL alwaysCopiesSampleData API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The next sample, or NULL when there is none. The caller releases it.
- (nullable CMSampleBufferRef)copyNextSampleBuffer __attribute__((cf_returns_retained));
@end

/// Reading some parts more than once.
API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutput(AVAssetReaderOutputRandomAccess)
/// Whether other parts can be read after the end. Can only be set before the start.
@property (nonatomic) BOOL supportsRandomAccess API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Begins again with other parts, once all samples were taken.
- (void)resetForReadingTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that no other parts will be asked for, so that the reader can end.
- (void)markConfigurationAsFinal API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderTrackOutputInternal;

/// The samples of one track.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderTrackOutput : AVAssetReaderOutput {
@private
    AVAssetReaderTrackOutputInternal *_trackOutputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for a track. Without settings samples stay coded.
+ (nonnull instancetype)assetReaderTrackOutputWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
/// Makes one for a track. Without settings samples stay coded.
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings __attribute__((objc_designated_initializer));
/// The track.
@property (readonly, nonatomic) AVAssetTrack * _Nonnull track;
/// What its samples become, or nil if they stay coded.
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *outputSettings;
/// How the pitch is kept when the rate isn't 1.
@property (copy, nonatomic, nonnull) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderAudioMixOutputInternal;

/// The sound of several tracks, mixed.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderAudioMixOutput : AVAssetReaderOutput {
@private
    AVAssetReaderAudioMixOutputInternal *_audioMixOutputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for some tracks, with the format of what comes out.
+ (nonnull instancetype)assetReaderAudioMixOutputWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings;
/// Makes one for some tracks, with the format of what comes out.
- (nonnull instancetype)initWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings __attribute__((objc_designated_initializer));
/// The tracks.
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull audioTracks;
/// The format of what comes out, or nil for one that fits.
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
/// How loud each track is. Nil leaves them as they are.
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
/// How the pitch is kept when the rate isn't 1.
@property (copy, nonatomic, nonnull) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetReaderVideoCompositionOutputInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderVideoCompositionOutput : AVAssetReaderOutput {
@private
    AVAssetReaderVideoCompositionOutputInternal *_videoCompositionOutputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderVideoCompositionOutputWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings;
- (nonnull instancetype)initWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull videoTracks;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *videoSettings;
/// How several tracks of pictures become one. Not offered here.
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
/// The object that does this. Nil, as there is none.
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVTimedMetadataGroup;
@class AVAssetReaderOutputMetadataAdaptorInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderOutputMetadataAdaptor : NSObject {
@private
    AVAssetReaderOutputMetadataAdaptorInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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

/// Is told about captions that couldn't be read whole.
API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol AVAssetReaderCaptionValidationHandling <NSObject>
@optional
/// A caption was given without some of what it had.
- (void)captionAdaptor:(nonnull AVAssetReaderOutputCaptionAdaptor *)adaptor didVendCaption:(nonnull AVCaption *)caption skippingUnsupportedSourceSyntaxElements:(nonnull NSArray<NSString *> *)syntaxElements;
@end

@class AVAssetReaderSampleReferenceOutputInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReaderSampleReferenceOutput : AVAssetReaderOutput {
@private
    AVAssetReaderSampleReferenceOutputInternal *_sampleReferenceOutputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetReaderSampleReferenceOutputWithTrack:(nonnull AVAssetTrack *)track;
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetTrack * _Nonnull track;
@end

#ifdef __cplusplus
}
#endif
