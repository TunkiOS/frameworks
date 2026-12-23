#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVVideoSettings.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVCaptureStillImageOutputInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// An output of a session, for this: still image output. Nothing comes to it here.
API_DEPRECATED("No longer supported.", macos(10.7, 10.15), ios(4.0, 10.0)) API_UNAVAILABLE(visionos, tvos, watchos)
@interface AVCaptureStillImageOutput : AVCaptureOutput {
@private
    AVCaptureStillImageOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// How a photo is coded.
@property (copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull outputSettings;
/// The pixel formats it can give.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull availableImageDataCVPixelFormatTypes;
/// The codecs it can give.
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableImageDataCodecTypes;
@property (readonly, getter=isStillImageStabilizationSupported, nonatomic) BOOL stillImageStabilizationSupported API_AVAILABLE(ios(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL automaticallyEnablesStillImageStabilizationWhenAvailable API_AVAILABLE(ios(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isStillImageStabilizationActive, nonatomic) BOOL stillImageStabilizationActive API_AVAILABLE(ios(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, visionos);
/// Whether photos are as large as the camera can make them.
@property (getter=isHighResolutionStillImageOutputEnabled, nonatomic) BOOL highResolutionStillImageOutputEnabled API_AVAILABLE(ios(8.0), macCatalyst(14.0), macos(10.14)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isCameraSensorOrientationCompensationSupported, nonatomic) BOOL cameraSensorOrientationCompensationSupported API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (getter=isCameraSensorOrientationCompensationEnabled, nonatomic) BOOL cameraSensorOrientationCompensationEnabled API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
/// Whether a photo is being taken. Never here.
@property (readonly, getter=isCapturingStillImage) BOOL capturingStillImage API_AVAILABLE(ios(5.0), macCatalyst(14.0), macos(10.8)) API_UNAVAILABLE(visionos);
/// Takes a photo. Throws without a connection, so always here.
- (void)captureStillImageAsynchronouslyFromConnection:(nonnull AVCaptureConnection *)connection completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, NSError * _Nullable))handler __attribute__((swift_async(none)));
/// The bytes of a JPEG file from a sample with a photo.
+ (nullable NSData *)jpegStillImageNSDataRepresentation:(nonnull CMSampleBufferRef)jpegSampleBuffer;
@end

API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureBracketedStillImageSettings : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureManualExposureBracketedStillImageSettings : AVCaptureBracketedStillImageSettings
+ (nonnull instancetype)manualExposureSettingsWithExposureDuration:(CMTime)duration ISO:(float)ISO;
@property (readonly) CMTime exposureDuration;
@property (readonly) float ISO;
@end

API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureAutoExposureBracketedStillImageSettings : AVCaptureBracketedStillImageSettings
+ (nonnull instancetype)autoExposureSettingsWithExposureTargetBias:(float)exposureTargetBias;
@property (readonly) float exposureTargetBias;
@end

API_DEPRECATED("No longer supported.", ios(4.0, 10.0), macos(10.7, 10.15), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVCaptureStillImageOutput(AVCaptureStillImageOutputBracketedCapture)
@property (readonly, nonatomic) NSUInteger maxBracketedCaptureStillImageCount API_DEPRECATED("No longer supported.", ios(8.0, 10.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isLensStabilizationDuringBracketedCaptureSupported, nonatomic) BOOL lensStabilizationDuringBracketedCaptureSupported API_DEPRECATED("No longer supported.", ios(9.0, 10.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isLensStabilizationDuringBracketedCaptureEnabled, nonatomic) BOOL lensStabilizationDuringBracketedCaptureEnabled API_DEPRECATED("No longer supported.", ios(9.0, 10.0)) API_UNAVAILABLE(macos, visionos);
- (void)prepareToCaptureStillImageBracketFromConnection:(nonnull AVCaptureConnection *)connection withSettingsArray:(nonnull NSArray<__kindof AVCaptureBracketedStillImageSettings *> *)settings completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(8.0, 10.0)) API_UNAVAILABLE(macos, visionos) __attribute__((swift_async(none)));
- (void)captureStillImageBracketAsynchronouslyFromConnection:(nonnull AVCaptureConnection *)connection withSettingsArray:(nonnull NSArray<__kindof AVCaptureBracketedStillImageSettings *> *)settings completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, AVCaptureBracketedStillImageSettings * _Nullable __strong, NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(8.0, 10.0)) API_UNAVAILABLE(macos, visionos) __attribute__((swift_async(none)));
@end

#ifdef __cplusplus
}
#endif
