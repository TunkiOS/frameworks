#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVVideoSettings.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVMetadataItem;
@class AVCaptureVideoDataOutputInternal;
@protocol AVCaptureVideoDataOutputSampleBufferDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// An output of a session, for this: video data output. Nothing comes to it here.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureVideoDataOutput : AVCaptureOutput {
@private
    AVCaptureVideoDataOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// Sets who gets the samples, and the queue for it.
- (void)setSampleBufferDelegate:(nullable id<AVCaptureVideoDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(nullable dispatch_queue_t)sampleBufferCallbackQueue;
/// Who gets the samples. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureVideoDataOutputSampleBufferDelegate> sampleBufferDelegate;
/// The queue for that.
@property (readonly, nonatomic, nullable) dispatch_queue_t sampleBufferCallbackQueue;
/// What the pictures are like, or nil for what the device gives.
@property (copy, nonatomic, null_resettable) NSDictionary<NSString *,id> *videoSettings;
/// Settings for writing the pictures. Nil without a device.
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// The codecs for writing the pictures. None without a device.
- (nonnull NSArray<AVVideoCodecType> *)availableVideoCodecTypesForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(10.15), ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Settings for a codec. Nil without a device.
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(10.15), ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Settings for a codec and a file. Nil without a device.
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType outputFileURL:(nullable NSURL *)outputFileURL API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Metadata for the file. Nil without a device.
- (nullable NSArray<AVMetadataItem *> *)recommendedMovieMetadataForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
/// The time scale for writing the pictures.
@property (readonly, nonatomic) CMTimeScale recommendedMediaTimeScaleForAssetWriter API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// The pixel formats it can give.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull availableVideoCVPixelFormatTypes API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
/// The codecs it can give.
@property (readonly, nonatomic, nonnull) NSArray<AVVideoCodecType> *availableVideoCodecTypes API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (nonatomic) CMTime minFrameDuration API_DEPRECATED("No longer supported.", ios(4.0, 5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Whether pictures are left out while the delegate is busy.
@property (nonatomic) BOOL alwaysDiscardsLateVideoFrames;
@property (nonatomic) BOOL automaticallyConfiguresOutputBufferDimensions API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) BOOL deliversPreviewSizedOutputBuffers API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property BOOL preparesCellularRadioForNetworkConnection API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether each bright picture keeps what it says about itself.
@property BOOL preservesDynamicHDRMetadata API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

/// Gets the pictures of a session.
API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVCaptureVideoDataOutputSampleBufferDelegate <NSObject>
@optional
/// There is another sample.
- (void)captureOutput:(nonnull AVCaptureOutput *)output didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection;
/// A picture was left out.
- (void)captureOutput:(nonnull AVCaptureOutput *)output didDropSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
