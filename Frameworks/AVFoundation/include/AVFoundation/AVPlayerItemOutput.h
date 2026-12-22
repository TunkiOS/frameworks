#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <CoreVideo/CVHostTime.h>

@class AVPlayerItemOutputInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemOutput : NSObject {
@private
    AVPlayerItemOutputInternal *_outputInternal;
}
- (CMTime)itemTimeForHostTime:(CFTimeInterval)hostTimeInSeconds;
- (CMTime)itemTimeForMachAbsoluteTime:(int64_t)machAbsoluteTime;
- (CMTime)itemTimeForCVTimeStamp:(CVTimeStamp)timestamp API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readwrite, nonatomic) BOOL suppressesPlayerRendering API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@protocol AVPlayerItemOutputPullDelegate;
@class AVPlayerItemVideoOutputInternal;

API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemVideoOutput : AVPlayerItemOutput {
@private
    AVPlayerItemVideoOutputInternal *_videoOutputInternal;
}
- (nonnull instancetype)initWithPixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)pixelBufferAttributes __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
- (BOOL)hasNewPixelBufferForItemTime:(CMTime)itemTime;
- (nullable CVPixelBufferRef)copyPixelBufferForItemTime:(CMTime)itemTime itemTimeForDisplay:(nullable CMTime *)outItemTimeForDisplay __attribute__((cf_returns_retained));
- (void)setDelegate:(nullable id<AVPlayerItemOutputPullDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
- (void)requestNotificationOfMediaDataChangeWithAdvanceInterval:(NSTimeInterval)interval;
@property (readonly, weak, nullable) id<AVPlayerItemOutputPullDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@end

@protocol AVPlayerItemOutputPullDelegate <NSObject>
@optional
- (void)outputMediaDataWillChange:(nonnull AVPlayerItemOutput *)sender API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)outputSequenceWasFlushed:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@protocol AVPlayerItemLegibleOutputPushDelegate;
@class AVPlayerItemLegibleOutputInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput : AVPlayerItemOutput {
@private
    AVPlayerItemLegibleOutputInternal *_legibleOutputInternal;
}
- (void)setDelegate:(nullable id<AVPlayerItemLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemLegibleOutputPushDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
@end

API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput(AVPlayerItemLegibleOutput_NativeRepresentation)
- (nonnull instancetype)initWithMediaSubtypesForNativeRepresentation:(nonnull NSArray<NSNumber *> *)subtypes;
@end

typedef NSString *AVPlayerItemLegibleOutputTextStylingResolution __attribute__((swift_wrapper(enum)));
extern const AVPlayerItemLegibleOutputTextStylingResolution AVPlayerItemLegibleOutputTextStylingResolutionDefault API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVPlayerItemLegibleOutputTextStylingResolution AVPlayerItemLegibleOutputTextStylingResolutionSourceAndRulesOnly API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput(AVPlayerItemLegibleOutput_TextStylingResolution)
@property (copy, nonatomic) AVPlayerItemLegibleOutputTextStylingResolution _Nonnull textStylingResolution;
@end

@protocol AVPlayerItemOutputPushDelegate;

@protocol AVPlayerItemLegibleOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
- (void)legibleOutput:(nonnull AVPlayerItemLegibleOutput *)output didOutputAttributedStrings:(nonnull NSArray<NSAttributedString *> *)strings nativeSampleBuffers:(nonnull NSArray *)nativeSamples forItemTime:(CMTime)itemTime API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@protocol AVPlayerItemOutputPushDelegate <NSObject>
@optional
- (void)outputSequenceWasFlushed:(nonnull AVPlayerItemOutput *)output;
@end

@protocol AVPlayerItemMetadataOutputPushDelegate;
@class AVPlayerItemMetadataOutputInternal;

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemMetadataOutput : AVPlayerItemOutput {
@private
    AVPlayerItemMetadataOutputInternal *_metadataOutputInternal;
}
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers __attribute__((objc_designated_initializer));
- (void)setDelegate:(nullable id<AVPlayerItemMetadataOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemMetadataOutputPushDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
@end

@class AVTimedMetadataGroup;
@class AVPlayerItemTrack;

@protocol AVPlayerItemMetadataOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
- (void)metadataOutput:(nonnull AVPlayerItemMetadataOutput *)output didOutputTimedMetadataGroups:(nonnull NSArray<AVTimedMetadataGroup *> *)groups fromPlayerItemTrack:(nullable AVPlayerItemTrack *)track API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@protocol AVPlayerItemRenderedLegibleOutputPushDelegate;
@class AVRenderedCaptionImage;

API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVPlayerItemRenderedLegibleOutput : AVPlayerItemOutput
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithVideoDisplaySize:(CGSize)videoDisplaySize;
- (void)setDelegate:(nullable id<AVPlayerItemRenderedLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemRenderedLegibleOutputPushDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
@property (assign, nonatomic) CGSize videoDisplaySize;
@end

API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol AVPlayerItemRenderedLegibleOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
- (void)renderedLegibleOutput:(nonnull AVPlayerItemRenderedLegibleOutput *)output didOutputRenderedCaptionImages:(nonnull NSArray<AVRenderedCaptionImage *> *)captionImages forItemTime:(CMTime)itemTime API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
