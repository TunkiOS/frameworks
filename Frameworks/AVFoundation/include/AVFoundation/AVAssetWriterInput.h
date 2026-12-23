#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreMedia/CMTaggedBufferGroup.h>

@class AVMetadataItem;
@class AVAssetWriterInputInternal;
@class AVCaption;
@class AVCaptionGroup;
@class AVAssetWriterInputCaptionAdaptorInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Takes the samples of one track.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput : NSObject {
@private
    AVAssetWriterInputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for a type of media. Without settings samples are written as they are.
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
/// One for a type of media, and the format its samples will have.
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Makes one for a type of media. Without settings samples are written as they are.
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
/// Makes one for a type of media, and the format its samples will have.
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
/// The type of the track.
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
/// How samples are coded, or nil if they are written as they are.
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *outputSettings;
/// The format the samples will have, or nil.
@property (readonly, nonatomic, nullable) CMFormatDescriptionRef sourceFormatHint API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What the track says about itself.
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
/// Whether there is room for more samples. Can be observed for a writer.
@property (readonly, getter=isReadyForMoreMediaData, nonatomic) BOOL readyForMoreMediaData API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether samples come as they are recorded, so that nobody may wait.
@property (nonatomic) BOOL expectsMediaDataInRealTime API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Calls a block on a queue whenever there is room for more samples. It adds samples as long as there is room.
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Adds a sample. NO if the writer has failed.
- (BOOL)appendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that there are no more samples.
- (void)markAsFinished;
@end

/// Its language.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputLanguageProperties)
/// Its language in three letters, as ISO 639-2 has them.
@property (copy, nonatomic, nullable) NSString *languageCode API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Its language as a BCP 47 tag. Nil if none was set.
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// What only pictures have.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputPropertiesForVisualCharacteristic)
/// The size of its pictures.
@property (nonatomic) CGSize naturalSize API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How the pictures have to be turned to be upright.
@property (nonatomic) CGAffineTransform transform;
@end

/// What only sound has.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputPropertiesForAudibleCharacteristic)
/// How loud it should be played, where 1 is as it is.
@property (nonatomic) float preferredVolume API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Where the samples of a track lie in a file.
typedef NSString *AVAssetWriterInputMediaDataLocation __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Among those of the other tracks.
extern const AVAssetWriterInputMediaDataLocation _Nonnull AVAssetWriterInputMediaDataLocationInterleavedWithMainMediaData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// All together, before those of the other tracks.
extern const AVAssetWriterInputMediaDataLocation _Nonnull AVAssetWriterInputMediaDataLocationBeforeMainMediaDataNotInterleaved API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Among those of the other tracks, in large pieces.
extern const AVAssetWriterInputMediaDataLocation _Nonnull AVAssetWriterInputMediaDataLocationSparselyInterleavedWithMainMediaData API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// What only some kinds of files have.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputFileTypeSpecificProperties)
/// Whether the track is played if nobody asks for something else.
@property (nonatomic) BOOL marksOutputTrackAsEnabled API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The time scale of the samples. Zero chooses one. The file may have a multiple of it.
@property (nonatomic) CMTimeScale mediaTimeScale API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How long samples of one track lie side by side. Kept, but not used here.
@property (nonatomic) CMTime preferredMediaChunkDuration API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// At which multiple of bytes they start. Kept, but not used here.
@property (nonatomic) NSInteger preferredMediaChunkAlignment API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The folder that references to other files start from. Kept, but not used here.
@property (copy, nonatomic, nullable) NSURL *sampleReferenceBaseURL API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Where the samples lie in the file.
@property (copy, nonatomic, nonnull) AVAssetWriterInputMediaDataLocation mediaDataLocation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// How its track belongs to others.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputTrackAssociations)
/// Whether the track can refer to that of another input in some way.
- (BOOL)canAddTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Lets the track refer to that of another input.
- (void)addTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputPassDescription;

/// Coding in several passes. There is always one here.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputMultiPass)
/// Whether several passes are wanted. Kept, but not done here.
@property (nonatomic) BOOL performsMultiPassEncodingIfSupported API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether several passes can be made. Never here.
@property (readonly, nonatomic) BOOL canPerformMultiplePasses API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What the pass is about, or nil when all are done.
@property (readonly, nullable) AVAssetWriterInputPassDescription *currentPassDescription API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Calls a block on a queue for the pass.
- (void)respondToEachPassDescriptionOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull dispatch_block_t)block API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that the pass has all its samples.
- (void)markCurrentPassAsFinished API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputPassDescriptionInternal;

/// What a pass needs.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputPassDescription : NSObject {
@private
    AVAssetWriterInputPassDescriptionInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The parts of the source to give.
@property (readonly, nonatomic) NSArray<NSValue *> * _Nonnull sourceTimeRanges;
@end

@class AVAssetWriterInputPixelBufferAdaptorInternal;

/// Gives pictures to an input without samples around them.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputPixelBufferAdaptor : NSObject {
@private
    AVAssetWriterInputPixelBufferAdaptorInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for an input, with what its pictures will be like.
+ (nonnull instancetype)assetWriterInputPixelBufferAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes;
/// Makes one for an input, with what its pictures will be like.
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes __attribute__((objc_designated_initializer));
/// The input.
@property (readonly, nonatomic) AVAssetWriterInput * _Nonnull assetWriterInput;
/// What the pictures will be like, or nil.
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *sourcePixelBufferAttributes;
/// Where fitting buffers come from. NULL until writing starts.
@property (readonly, nonatomic, nullable) CVPixelBufferPoolRef pixelBufferPool;
/// Adds a picture with its time. NO if the writer has failed.
- (BOOL)appendPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer withPresentationTime:(CMTime)presentationTime;
@end

API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVAssetWriterInputTaggedPixelBufferGroupAdaptor : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputTaggedPixelBufferGroupAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes;
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetWriterInput * _Nonnull assetWriterInput;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *sourcePixelBufferAttributes;
@property (readonly, nonatomic, nullable) CVPixelBufferPoolRef pixelBufferPool;
- (BOOL)appendTaggedPixelBufferGroup:(nonnull CMTaggedBufferGroupRef)taggedPixelBufferGroup withPresentationTime:(CMTime)presentationTime;
@end

@class AVTimedMetadataGroup;
@class AVAssetWriterInputMetadataAdaptorInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputMetadataAdaptor : NSObject {
@protected
    AVAssetWriterInputMetadataAdaptorInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputMetadataAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input;
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetWriterInput * _Nonnull assetWriterInput;
- (BOOL)appendTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)timedMetadataGroup;
@end

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVAssetWriterInputCaptionAdaptor : NSObject {
@private
    AVAssetWriterInputCaptionAdaptorInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputCaptionAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input;
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input;
@property (readonly, nonatomic) AVAssetWriterInput * _Nonnull assetWriterInput;
- (BOOL)appendCaption:(nonnull AVCaption *)caption;
- (BOOL)appendCaptionGroup:(nonnull AVCaptionGroup *)captionGroup;
@end

#ifdef __cplusplus
}
#endif
