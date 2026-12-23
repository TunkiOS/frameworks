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

/// Gives media of an item to the program. Has kinds for pictures, text and metadata.
API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemOutput : NSObject {
@private
    AVPlayerItemOutputInternal *_outputInternal;
}
/// The time of the item at a time of CACurrentMediaTime.
- (CMTime)itemTimeForHostTime:(CFTimeInterval)hostTimeInSeconds;
/// The time of the item at a time of mach_absolute_time.
- (CMTime)itemTimeForMachAbsoluteTime:(int64_t)machAbsoluteTime;
/// The time of the item at the time of a display link.
- (CMTime)itemTimeForCVTimeStamp:(CVTimeStamp)timestamp API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Whether the player doesn't show this media itself.
@property (readwrite, nonatomic) BOOL suppressesPlayerRendering API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@protocol AVPlayerItemOutputPullDelegate;
@class AVPlayerItemVideoOutputInternal;

/// Gives the pictures of an item.
API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemVideoOutput : AVPlayerItemOutput {
@private
    AVPlayerItemVideoOutputInternal *_videoOutputInternal;
}
/// Makes one, with what its pictures should be like. Nil leaves that open.
- (nonnull instancetype)initWithPixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)pixelBufferAttributes __attribute__((objc_designated_initializer));
/// Makes one, with settings for its pictures.
- (nonnull instancetype)initWithOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
/// Whether there is another picture for a time than the one taken last.
- (BOOL)hasNewPixelBufferForItemTime:(CMTime)itemTime;
/// The picture for a time and when it should be shown, or NULL. The caller releases it.
- (nullable CVPixelBufferRef)copyPixelBufferForItemTime:(CMTime)itemTime itemTimeForDisplay:(nullable CMTime *)outItemTimeForDisplay __attribute__((cf_returns_retained));
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVPlayerItemOutputPullDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Tells the delegate once when there are pictures again.
- (void)requestNotificationOfMediaDataChangeWithAdvanceInterval:(NSTimeInterval)interval;
/// Who is asked and told. Not kept alive.
@property (readonly, weak, nullable) id<AVPlayerItemOutputPullDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@end

/// Is told about an output with pictures.
@protocol AVPlayerItemOutputPullDelegate <NSObject>
@optional
/// There will be new pictures soon.
- (void)outputMediaDataWillChange:(nonnull AVPlayerItemOutput *)sender API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The time has jumped, and what was given before doesn't hold any more.
- (void)outputSequenceWasFlushed:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@protocol AVPlayerItemLegibleOutputPushDelegate;
@class AVPlayerItemLegibleOutputInternal;

/// Gives the text of an item. Nothing comes out here.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput : AVPlayerItemOutput {
@private
    AVPlayerItemLegibleOutputInternal *_legibleOutputInternal;
}
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVPlayerItemLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemLegibleOutputPushDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
/// How many seconds before its time something is given to the delegate.
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
@end

/// Text as it is stored.
API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput(AVPlayerItemLegibleOutput_NativeRepresentation)
/// Makes one that also gives samples of some formats.
- (nonnull instancetype)initWithMediaSubtypesForNativeRepresentation:(nonnull NSArray<NSNumber *> *)subtypes;
@end

/// Whose wishes for the text are kept.
typedef NSString *AVPlayerItemLegibleOutputTextStylingResolution __attribute__((swift_wrapper(enum)));
/// Everybody's, the person's last.
extern const AVPlayerItemLegibleOutputTextStylingResolution _Nonnull AVPlayerItemLegibleOutputTextStylingResolutionDefault API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Those of the media and of the program.
extern const AVPlayerItemLegibleOutputTextStylingResolution _Nonnull AVPlayerItemLegibleOutputTextStylingResolutionSourceAndRulesOnly API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// What the text looks like.
API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerItemLegibleOutput(AVPlayerItemLegibleOutput_TextStylingResolution)
/// Whose wishes for the text are kept.
@property (copy, nonatomic) AVPlayerItemLegibleOutputTextStylingResolution _Nonnull textStylingResolution;
@end

@protocol AVPlayerItemOutputPushDelegate;

/// Gets text.
@protocol AVPlayerItemLegibleOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
/// There is text for a time.
- (void)legibleOutput:(nonnull AVPlayerItemLegibleOutput *)output didOutputAttributedStrings:(nonnull NSArray<NSAttributedString *> *)strings nativeSampleBuffers:(nonnull NSArray *)nativeSamples forItemTime:(CMTime)itemTime API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Is told about an output that gives by itself.
@protocol AVPlayerItemOutputPushDelegate <NSObject>
@optional
/// The time has jumped, and what was given before doesn't hold any more.
- (void)outputSequenceWasFlushed:(nonnull AVPlayerItemOutput *)output;
@end

@protocol AVPlayerItemMetadataOutputPushDelegate;
@class AVPlayerItemMetadataOutputInternal;

/// Gives the metadata of an item. Nothing comes out here.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemMetadataOutput : AVPlayerItemOutput {
@private
    AVPlayerItemMetadataOutputInternal *_metadataOutputInternal;
}
/// Makes one for some identifiers, or for all with nil.
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers __attribute__((objc_designated_initializer));
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVPlayerItemMetadataOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemMetadataOutputPushDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
/// How many seconds before its time something is given to the delegate.
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
@end

@class AVTimedMetadataGroup;
@class AVPlayerItemTrack;

/// Gets metadata.
@protocol AVPlayerItemMetadataOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
/// There is metadata from a track.
- (void)metadataOutput:(nonnull AVPlayerItemMetadataOutput *)output didOutputTimedMetadataGroups:(nonnull NSArray<AVTimedMetadataGroup *> *)groups fromPlayerItemTrack:(nullable AVPlayerItemTrack *)track API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@protocol AVPlayerItemRenderedLegibleOutputPushDelegate;
@class AVRenderedCaptionImage;

/// Gives the text of an item as pictures. Nothing comes out here.
API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVPlayerItemRenderedLegibleOutput : AVPlayerItemOutput
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes one for pictures that are shown at a size.
- (nonnull instancetype)initWithVideoDisplaySize:(CGSize)videoDisplaySize;
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVPlayerItemRenderedLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, weak, nullable) id<AVPlayerItemRenderedLegibleOutputPushDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
/// How many seconds before its time something is given to the delegate.
@property (readwrite, nonatomic) NSTimeInterval advanceIntervalForDelegateInvocation;
/// The size the pictures are shown at.
@property (assign, nonatomic) CGSize videoDisplaySize;
@end

/// Gets pictures of text.
API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol AVPlayerItemRenderedLegibleOutputPushDelegate <AVPlayerItemOutputPushDelegate>
@optional
/// There are pictures for a time.
- (void)renderedLegibleOutput:(nonnull AVPlayerItemRenderedLegibleOutput *)output didOutputRenderedCaptionImages:(nonnull NSArray<AVRenderedCaptionImage *> *)captionImages forItemTime:(CMTime)itemTime API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
