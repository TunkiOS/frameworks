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

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput : NSObject {
@private
    AVAssetWriterInputInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings;
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *outputSettings;
@property (readonly, nonatomic, nullable) CMFormatDescriptionRef sourceFormatHint API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@property (readonly, getter=isReadyForMoreMediaData, nonatomic) BOOL readyForMoreMediaData API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL expectsMediaDataInRealTime API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)appendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)markAsFinished;
@end

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputLanguageProperties)
@property (copy, nonatomic, nullable) NSString *languageCode API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputPropertiesForVisualCharacteristic)
@property (nonatomic) CGSize naturalSize API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CGAffineTransform transform;
@end

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputPropertiesForAudibleCharacteristic)
@property (nonatomic) float preferredVolume API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

typedef NSString *AVAssetWriterInputMediaDataLocation __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVAssetWriterInputMediaDataLocation AVAssetWriterInputMediaDataLocationInterleavedWithMainMediaData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVAssetWriterInputMediaDataLocation AVAssetWriterInputMediaDataLocationBeforeMainMediaDataNotInterleaved API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVAssetWriterInputMediaDataLocation AVAssetWriterInputMediaDataLocationSparselyInterleavedWithMainMediaData API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputFileTypeSpecificProperties)
@property (nonatomic) BOOL marksOutputTrackAsEnabled API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTimeScale mediaTimeScale API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime preferredMediaChunkDuration API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) NSInteger preferredMediaChunkAlignment API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSURL *sampleReferenceBaseURL API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic) AVAssetWriterInputMediaDataLocation mediaDataLocation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputTrackAssociations)
- (BOOL)canAddTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)addTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputPassDescription;

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInput(AVAssetWriterInputMultiPass)
@property (nonatomic) BOOL performsMultiPassEncodingIfSupported API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL canPerformMultiplePasses API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nullable) AVAssetWriterInputPassDescription *currentPassDescription API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)respondToEachPassDescriptionOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull dispatch_block_t)block API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)markCurrentPassAsFinished API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputPassDescriptionInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputPassDescription : NSObject {
@private
    AVAssetWriterInputPassDescriptionInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSArray<NSValue *> * _Nonnull sourceTimeRanges;
@end

@class AVAssetWriterInputPixelBufferAdaptorInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputPixelBufferAdaptor : NSObject {
@private
    AVAssetWriterInputPixelBufferAdaptorInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputPixelBufferAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes;
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVAssetWriterInput * _Nonnull assetWriterInput;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *sourcePixelBufferAttributes;
@property (readonly, nonatomic, nullable) CVPixelBufferPoolRef pixelBufferPool;
- (BOOL)appendPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer withPresentationTime:(CMTime)presentationTime;
@end

API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVAssetWriterInputTaggedPixelBufferGroupAdaptor : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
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
- (nonnull instancetype)init __attribute__((unavailable));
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
- (nonnull instancetype)init __attribute__((unavailable));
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
