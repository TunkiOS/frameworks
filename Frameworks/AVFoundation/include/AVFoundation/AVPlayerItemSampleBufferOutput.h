#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVPlayerItemOutput.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVPlayerItemSampleBufferOutput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private))
API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), watchos(27.0), visionos(27.0))
@protocol AVPlayerItemSampleBufferOutputDelegate <NSObject>
@optional
- (void)outputMediaDataAvailable:(nonnull AVPlayerItemSampleBufferOutput *)output;
- (void)outputSequenceWasRestarted:(nonnull AVPlayerItemSampleBufferOutput *)output;
@end

API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27))
@interface AVPlayerItemSampleBufferOutputConfiguration : NSObject
@end

API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27))
@interface AVPlayerItemSampleBufferOutputAudioConfiguration : AVPlayerItemSampleBufferOutputConfiguration
@property (nonatomic, nullable) CMFormatDescriptionRef requestedAudioFormat;
@end

API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27))
@interface AVPlayerItemSampleBufferOutput : AVPlayerItemOutput
- (nonnull instancetype)initWithConfiguration:(nullable AVPlayerItemSampleBufferOutputConfiguration *)configuration;
- (nullable CMSampleBufferRef)copyNextSampleBuffer __attribute__((cf_returns_retained)) __attribute__((swift_private));
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVPlayerItemSampleBufferOutputDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue __attribute__((swift_private));
/// Who is asked and told. Not kept alive.
@property (readonly, weak) id<AVPlayerItemSampleBufferOutputDelegate> delegate __attribute__((swift_private));
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
