#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVCaptureAudioDataOutputInternal;
@protocol AVCaptureAudioDataOutputSampleBufferDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// An output of a session, for this: audio data output. Nothing comes to it here.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureAudioDataOutput : AVCaptureOutput {
@private
    AVCaptureAudioDataOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// Sets who gets the samples, and the queue for it.
- (void)setSampleBufferDelegate:(nullable id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(nullable dispatch_queue_t)sampleBufferCallbackQueue;
/// Who gets the samples. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureAudioDataOutputSampleBufferDelegate> sampleBufferDelegate;
/// The queue for that.
@property (readonly, nonatomic, nullable) dispatch_queue_t sampleBufferCallbackQueue;
/// What the sound is like.
@property (copy, nonatomic, null_resettable) NSDictionary<NSString *,id> *audioSettings API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// Which channels spatial sound has.
@property (nonatomic) AudioChannelLayoutTag spatialAudioChannelLayoutTag API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Settings for writing the sound. Nil without a device.
- (nullable NSDictionary<NSString *,id> *)recommendedAudioSettingsForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@end

/// Gets the sound of a session.
API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureAudioDataOutputSampleBufferDelegate <NSObject>
@optional
/// There is another sample.
- (void)captureOutput:(nonnull AVCaptureOutput *)output didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection;
@end

#ifdef __cplusplus
}
#endif
