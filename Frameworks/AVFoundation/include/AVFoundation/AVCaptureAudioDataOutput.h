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

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureAudioDataOutput : AVCaptureOutput {
@private
    AVCaptureAudioDataOutputInternal *_internal;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
- (void)setSampleBufferDelegate:(nullable id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(nullable dispatch_queue_t)sampleBufferCallbackQueue;
@property (readonly, nonatomic, nullable) id<AVCaptureAudioDataOutputSampleBufferDelegate> sampleBufferDelegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t sampleBufferCallbackQueue;
@property (copy, nonatomic, null_resettable) NSDictionary<NSString *,id> *audioSettings API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (nonatomic) AudioChannelLayoutTag spatialAudioChannelLayoutTag API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (nullable NSDictionary<NSString *,id> *)recommendedAudioSettingsForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureAudioDataOutputSampleBufferDelegate <NSObject>
@optional
- (void)captureOutput:(nonnull AVCaptureOutput *)output didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection;
@end

#ifdef __cplusplus
}
#endif
