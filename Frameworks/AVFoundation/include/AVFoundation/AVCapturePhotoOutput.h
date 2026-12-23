#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVVideoSettings.h>
#import <AVFoundation/AVSemanticSegmentationMatte.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMTimeRange.h>

@class AVCapturePhotoSettings;
@class AVCapturePhotoBracketSettings;
@class AVCaptureResolvedPhotoSettings;
@class AVCaptureBracketedStillImageSettings;
@class AVMetadataItem;
@class AVPortraitEffectsMatte;
@class AVCapturePhotoOutputInternal;
@protocol AVCapturePhotoCaptureDelegate;
@class AVCapturePhotoOutput;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCapturePhotoQualityPrioritization : NSInteger;
typedef enum AVCapturePhotoQualityPrioritization AVCapturePhotoQualityPrioritization;

/// Whether a photo should be good or quick.
enum API_AVAILABLE(macos(13.0), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCapturePhotoQualityPrioritization : NSInteger {
    /// Quick.
    AVCapturePhotoQualityPrioritizationSpeed = 1,
    /// Both.
    AVCapturePhotoQualityPrioritizationBalanced = 2,
    /// Good.
    AVCapturePhotoQualityPrioritizationQuality = 3
};
enum __attribute__((enum_extensibility(open))) AVCapturePhotoOutputCaptureReadiness : NSInteger;
typedef enum AVCapturePhotoOutputCaptureReadiness AVCapturePhotoOutputCaptureReadiness;

enum __attribute__((swift_name("AVCapturePhotoOutput.CaptureReadiness"))) API_AVAILABLE(ios(17.0), macos(14.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCapturePhotoOutputCaptureReadiness : NSInteger {
    AVCapturePhotoOutputCaptureReadinessSessionNotRunning = 0,
    AVCapturePhotoOutputCaptureReadinessReady = 1,
    AVCapturePhotoOutputCaptureReadinessNotReadyMomentarily = 2,
    AVCapturePhotoOutputCaptureReadinessNotReadyWaitingForCapture = 3,
    AVCapturePhotoOutputCaptureReadinessNotReadyWaitingForProcessing = 4
};

/// An output of a session, for this: photo output. Nothing comes to it here.
API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCapturePhotoOutput : AVCaptureOutput {
@private
    AVCapturePhotoOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// Takes a photo. Throws without a connection, so always here.
- (void)capturePhotoWithSettings:(nonnull AVCapturePhotoSettings *)settings delegate:(nonnull id<AVCapturePhotoCaptureDelegate>)delegate;
@property (readonly, nonatomic, nonnull) NSArray<AVCapturePhotoSettings *> *preparedPhotoSettingsArray API_UNAVAILABLE(macos);
- (void)setPreparedPhotoSettingsArray:(nonnull NSArray<AVCapturePhotoSettings *> *)preparedPhotoSettingsArray completionHandler:(nullable void (^)(BOOL, NSError * _Nullable))completionHandler API_UNAVAILABLE(macos) __attribute__((swift_async_error(zero_argument, 1)));
/// The pixel formats of photos. None without a camera.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull availablePhotoPixelFormatTypes;
/// The codecs of photos. None without a camera.
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availablePhotoCodecTypes;
@property (readonly, nonatomic, nonnull) NSArray<AVVideoCodecType> *availableRawPhotoCodecTypes API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isAppleProRAWSupported, nonatomic) BOOL appleProRAWSupported API_AVAILABLE(ios(14.3), macCatalyst(14.3), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isAppleProRAWEnabled, nonatomic) BOOL appleProRAWEnabled API_AVAILABLE(ios(14.3), macCatalyst(14.3), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
+ (BOOL)isBayerRAWPixelFormat:(OSType)pixelFormat API_AVAILABLE(ios(14.3), macCatalyst(14.3), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
+ (BOOL)isAppleProRAWPixelFormat:(OSType)pixelFormat API_AVAILABLE(ios(14.3), macCatalyst(14.3), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *availableRawPhotoPixelFormatTypes API_UNAVAILABLE(macos);
/// The kinds of files for photos. None without a camera.
@property (readonly, nonatomic, nonnull) NSArray<AVFileType> *availablePhotoFileTypes API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<AVFileType> * _Nonnull availableRawPhotoFileTypes API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// The pixel formats for a kind of file. None here.
- (nonnull NSArray<NSNumber *> *)supportedPhotoPixelFormatTypesForFileType:(nonnull AVFileType)fileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// The codecs for a kind of file. None here.
- (nonnull NSArray<AVVideoCodecType> *)supportedPhotoCodecTypesForFileType:(nonnull AVFileType)fileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nonnull NSArray<AVVideoCodecType> *)supportedRawPhotoCodecTypesForRawPhotoPixelFormatType:(OSType)pixelFormatType fileType:(nonnull AVFileType)fileType API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, visionos, watchos);
- (nonnull NSArray<NSNumber *> *)supportedRawPhotoPixelFormatTypesForFileType:(nonnull AVFileType)fileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// How much photos may cost time for quality.
@property (nonatomic) AVCapturePhotoQualityPrioritization maxPhotoQualityPrioritization API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether photos in quick succession can be taken faster.
@property (getter=isFastCapturePrioritizationSupported, nonatomic) BOOL fastCapturePrioritizationSupported API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is done.
@property (getter=isFastCapturePrioritizationEnabled, nonatomic) BOOL fastCapturePrioritizationEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isAutoDeferredPhotoDeliverySupported, nonatomic) BOOL autoDeferredPhotoDeliverySupported API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (getter=isAutoDeferredPhotoDeliveryEnabled, nonatomic) BOOL autoDeferredPhotoDeliveryEnabled API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, getter=isStillImageStabilizationSupported, nonatomic) BOOL stillImageStabilizationSupported API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nonatomic) BOOL isStillImageStabilizationScene API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isVirtualDeviceFusionSupported, nonatomic) BOOL virtualDeviceFusionSupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isDualCameraFusionSupported, nonatomic) BOOL dualCameraFusionSupported API_DEPRECATED("No longer supported.", ios(10.2, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isVirtualDeviceConstituentPhotoDeliverySupported, nonatomic) BOOL virtualDeviceConstituentPhotoDeliverySupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isDualCameraDualPhotoDeliverySupported, nonatomic) BOOL dualCameraDualPhotoDeliverySupported API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (getter=isVirtualDeviceConstituentPhotoDeliveryEnabled, nonatomic) BOOL virtualDeviceConstituentPhotoDeliveryEnabled API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isDualCameraDualPhotoDeliveryEnabled, nonatomic) BOOL dualCameraDualPhotoDeliveryEnabled API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isCameraCalibrationDataDeliverySupported, nonatomic) BOOL cameraCalibrationDataDeliverySupported API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// What the flash can do. Nothing here.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull supportedFlashModes API_AVAILABLE(macCatalyst(14.0), macos(13.0));
@property (readonly, getter=isAutoRedEyeReductionSupported, nonatomic) BOOL autoRedEyeReductionSupported API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) BOOL isFlashScene API_UNAVAILABLE(macos);
@property (copy, nonatomic, nullable) AVCapturePhotoSettings *photoSettingsForSceneMonitoring API_UNAVAILABLE(macos);
/// Whether photos may be as large as the camera can make them.
@property (getter=isHighResolutionCaptureEnabled, nonatomic) BOOL highResolutionCaptureEnabled API_DEPRECATED("No longer supported.", ios(10.0, 16.0), macCatalyst(14.0, 16.0), macos(10.15, 13.0)) API_UNAVAILABLE(tvos, visionos);
/// The largest photos that will be asked for.
@property (nonatomic) CMVideoDimensions maxPhotoDimensions API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) NSUInteger maxBracketedCapturePhotoCount API_UNAVAILABLE(macos);
@property (readonly, getter=isLensStabilizationDuringBracketedCaptureSupported, nonatomic) BOOL lensStabilizationDuringBracketedCaptureSupported API_UNAVAILABLE(macos);
@property (readonly, getter=isLivePhotoCaptureSupported, nonatomic) BOOL livePhotoCaptureSupported API_UNAVAILABLE(macos);
@property (getter=isLivePhotoCaptureEnabled, nonatomic) BOOL livePhotoCaptureEnabled API_UNAVAILABLE(macos);
@property (getter=isLivePhotoCaptureSuspended, nonatomic) BOOL livePhotoCaptureSuspended API_UNAVAILABLE(macos);
/// Whether a pause of moving photos outlasts the session's.
@property (nonatomic) BOOL preservesLivePhotoCaptureSuspendedOnSessionStop API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isLivePhotoAutoTrimmingEnabled, nonatomic) BOOL livePhotoAutoTrimmingEnabled API_UNAVAILABLE(macos);
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableLivePhotoVideoCodecTypes API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
+ (nullable NSData *)JPEGPhotoDataRepresentationForJPEGSampleBuffer:(nonnull CMSampleBufferRef)JPEGSampleBuffer previewPhotoSampleBuffer:(nullable CMSampleBufferRef)previewPhotoSampleBuffer API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(macos, visionos, tvos);
+ (nullable NSData *)DNGPhotoDataRepresentationForRawSampleBuffer:(nonnull CMSampleBufferRef)rawSampleBuffer previewPhotoSampleBuffer:(nullable CMSampleBufferRef)previewPhotoSampleBuffer API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(macos, visionos, tvos);
@property (readonly, getter=isContentAwareDistortionCorrectionSupported, nonatomic) BOOL contentAwareDistortionCorrectionSupported API_AVAILABLE(ios(14.1), macCatalyst(14.1), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isContentAwareDistortionCorrectionEnabled, nonatomic) BOOL contentAwareDistortionCorrectionEnabled API_AVAILABLE(ios(14.1), macCatalyst(14.1), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether a photo can be of the moment the button is pressed. Never here.
@property (readonly, getter=isZeroShutterLagSupported, nonatomic) BOOL zeroShutterLagSupported API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is done.
@property (getter=isZeroShutterLagEnabled, nonatomic) BOOL zeroShutterLagEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether photos can overlap. Never here.
@property (readonly, getter=isResponsiveCaptureSupported, nonatomic) BOOL responsiveCaptureSupported API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is done.
@property (getter=isResponsiveCaptureEnabled, nonatomic) BOOL responsiveCaptureEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether the next photo can be taken.
@property (readonly, nonatomic) AVCapturePhotoOutputCaptureReadiness captureReadiness API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether colours can be made not to depend on the light. Never here.
@property (readonly, getter=isConstantColorSupported, nonatomic) BOOL constantColorSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is done.
@property (getter=isConstantColorEnabled, nonatomic) BOOL constantColorEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether the sound of a photo can be left out. Never here.
@property (readonly, getter=isShutterSoundSuppressionSupported, nonatomic) BOOL shutterSoundSuppressionSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCameraSensorOrientationCompensationSupported, nonatomic) BOOL cameraSensorOrientationCompensationSupported API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (getter=isCameraSensorOrientationCompensationEnabled, nonatomic) BOOL cameraSensorOrientationCompensationEnabled API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@end

@protocol AVCapturePhotoOutputReadinessCoordinatorDelegate;

API_AVAILABLE(ios(17.0), macos(14.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCapturePhotoOutputReadinessCoordinator : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithPhotoOutput:(nonnull AVCapturePhotoOutput *)photoOutput;
/// Who is asked and told. Not kept alive.
@property (atomic, weak, nullable) id<AVCapturePhotoOutputReadinessCoordinatorDelegate> delegate;
@property (readonly, nonatomic) AVCapturePhotoOutputCaptureReadiness captureReadiness;
- (void)startTrackingCaptureRequestUsingPhotoSettings:(nonnull AVCapturePhotoSettings *)settings;
- (void)stopTrackingCaptureRequestUsingPhotoSettingsUniqueID:(int64_t)settingsUniqueID __attribute__((swift_name("stopTrackingCaptureRequest(using:)")));
@end

API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCapturePhotoOutputReadinessCoordinatorDelegate <NSObject>
@optional
- (void)readinessCoordinator:(nonnull AVCapturePhotoOutputReadinessCoordinator *)coordinator captureReadinessDidChange:(AVCapturePhotoOutputCaptureReadiness)captureReadiness;
@end

@class AVCapturePhoto;
@class AVCaptureDeferredPhotoProxy;

API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCapturePhotoOutput(AVCapturePhotoOutputDepthDataDeliverySupport)
@property (readonly, getter=isDepthDataDeliverySupported, nonatomic) BOOL depthDataDeliverySupported API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isDepthDataDeliveryEnabled, nonatomic) BOOL depthDataDeliveryEnabled API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isPortraitEffectsMatteDeliverySupported, nonatomic) BOOL portraitEffectsMatteDeliverySupported API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isPortraitEffectsMatteDeliveryEnabled, nonatomic) BOOL portraitEffectsMatteDeliveryEnabled API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<AVSemanticSegmentationMatteType> *availableSemanticSegmentationMatteTypes API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic, nonnull) NSArray<AVSemanticSegmentationMatteType> *enabledSemanticSegmentationMatteTypes API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCapturePhotoCaptureDelegate <NSObject>
@optional
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output willBeginCaptureForResolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings;
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output willCapturePhotoForResolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings;
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didCapturePhotoForResolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings;
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishProcessingPhoto:(nonnull AVCapturePhoto *)photo error:(nullable NSError *)error API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishCapturingDeferredPhotoProxy:(nullable AVCaptureDeferredPhotoProxy *)deferredPhotoProxy error:(nullable NSError *)error __attribute__((swift_name("photoOutput(_:didFinishCapturingDeferredPhotoProxy:error:)"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishProcessingPhotoSampleBuffer:(nullable CMSampleBufferRef)photoSampleBuffer previewPhotoSampleBuffer:(nullable CMSampleBufferRef)previewPhotoSampleBuffer resolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings bracketSettings:(nullable AVCaptureBracketedStillImageSettings *)bracketSettings error:(nullable NSError *)error API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(macos, visionos, tvos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishProcessingRawPhotoSampleBuffer:(nullable CMSampleBufferRef)rawSampleBuffer previewPhotoSampleBuffer:(nullable CMSampleBufferRef)previewPhotoSampleBuffer resolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings bracketSettings:(nullable AVCaptureBracketedStillImageSettings *)bracketSettings error:(nullable NSError *)error API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(macos, visionos, tvos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishRecordingLivePhotoMovieForEventualFileAtURL:(nonnull NSURL *)outputFileURL resolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings API_UNAVAILABLE(macos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishProcessingLivePhotoToMovieFileAtURL:(nonnull NSURL *)outputFileURL duration:(CMTime)duration photoDisplayTime:(CMTime)photoDisplayTime resolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings error:(nullable NSError *)error API_UNAVAILABLE(macos);
- (void)captureOutput:(nonnull AVCapturePhotoOutput *)output didFinishCaptureForResolvedSettings:(nonnull AVCaptureResolvedPhotoSettings *)resolvedSettings error:(nullable NSError *)error;
@end

@class AVCapturePhotoSettingsInternal;

/// What one photo should be like.
API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCapturePhotoSettings : NSObject <NSCopying> {
@private
    AVCapturePhotoSettingsInternal *_internal;
}
/// Those of a JPEG photo.
+ (nonnull instancetype)photoSettings;
/// Those with a format. An empty one throws.
+ (nonnull instancetype)photoSettingsWithFormat:(nullable NSDictionary<NSString *,id> *)format;
+ (nonnull instancetype)photoSettingsWithRawPixelFormatType:(OSType)rawPixelFormatType API_UNAVAILABLE(macos);
+ (nonnull instancetype)photoSettingsWithRawPixelFormatType:(OSType)rawPixelFormatType processedFormat:(nullable NSDictionary<NSString *,id> *)processedFormat API_UNAVAILABLE(macos);
+ (nonnull instancetype)photoSettingsWithRawPixelFormatType:(OSType)rawPixelFormatType rawFileType:(nullable AVFileType)rawFileType processedFormat:(nullable NSDictionary<NSString *,id> *)processedFormat processedFileType:(nullable AVFileType)processedFileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// The same as others, for another photo.
+ (nonnull instancetype)photoSettingsFromPhotoSettings:(nonnull AVCapturePhotoSettings *)photoSettings;
/// The number of the photo. A copy has the same.
@property (readonly) int64_t uniqueID;
/// How the photo is coded.
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *format;
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *rawFileFormat API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// The kind of file that this goes into.
@property (readonly, nullable) AVFileType processedFileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly) OSType rawPhotoPixelFormatType API_UNAVAILABLE(macos);
@property (readonly, nullable) AVFileType rawFileType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// Whether the flash is used.
@property (nonatomic) AVCaptureFlashMode flashMode API_AVAILABLE(macCatalyst(14.0), macos(13.0));
@property (getter=isAutoRedEyeReductionEnabled, nonatomic) BOOL autoRedEyeReductionEnabled API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether it should be good or quick.
@property (nonatomic) AVCapturePhotoQualityPrioritization photoQualityPrioritization API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isAutoStillImageStabilizationEnabled, nonatomic) BOOL autoStillImageStabilizationEnabled API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (getter=isAutoVirtualDeviceFusionEnabled, nonatomic) BOOL autoVirtualDeviceFusionEnabled API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isAutoDualCameraFusionEnabled, nonatomic) BOOL autoDualCameraFusionEnabled API_DEPRECATED("No longer supported.", ios(10.2, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (copy, nonatomic, nonnull) NSArray<AVCaptureDevice *> *virtualDeviceConstituentPhotoDeliveryEnabledDevices API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isDualCameraDualPhotoDeliveryEnabled, nonatomic) BOOL dualCameraDualPhotoDeliveryEnabled API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Whether it is as large as the camera can make it.
@property (getter=isHighResolutionPhotoEnabled, nonatomic) BOOL highResolutionPhotoEnabled API_DEPRECATED("No longer supported.", ios(10.0, 16.0), macCatalyst(14.0, 16.0), macos(10.15, 13.0)) API_UNAVAILABLE(tvos, visionos);
/// The largest it may be.
@property (nonatomic) CMVideoDimensions maxPhotoDimensions API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isDepthDataDeliveryEnabled, nonatomic) BOOL depthDataDeliveryEnabled API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL embedsDepthDataInPhoto API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isDepthDataFiltered, nonatomic) BOOL depthDataFiltered API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isCameraCalibrationDataDeliveryEnabled, nonatomic) BOOL cameraCalibrationDataDeliveryEnabled API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isPortraitEffectsMatteDeliveryEnabled, nonatomic) BOOL portraitEffectsMatteDeliveryEnabled API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) BOOL embedsPortraitEffectsMatteInPhoto API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (copy, nonatomic, nonnull) NSArray<AVSemanticSegmentationMatteType> *enabledSemanticSegmentationMatteTypes API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) BOOL embedsSemanticSegmentationMattesInPhoto API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// What is known about it: its title, who made it and so on.
@property (copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull metadata API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (copy, nonatomic, nullable) NSURL *livePhotoMovieFileURL API_UNAVAILABLE(macos);
@property (copy, nonatomic) AVVideoCodecType _Nonnull livePhotoVideoCodecType API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (copy, nonatomic, null_resettable) NSArray<AVMetadataItem *> *livePhotoMovieMetadata API_UNAVAILABLE(macos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *availablePreviewPhotoPixelFormatTypes API_UNAVAILABLE(macos);
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *previewPhotoFormat API_UNAVAILABLE(macos);
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableEmbeddedThumbnailPhotoCodecTypes API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *embeddedThumbnailPhotoFormat API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<AVVideoCodecType> *availableRawEmbeddedThumbnailPhotoCodecTypes API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *rawEmbeddedThumbnailPhotoFormat API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isAutoContentAwareDistortionCorrectionEnabled, nonatomic) BOOL autoContentAwareDistortionCorrectionEnabled API_AVAILABLE(ios(14.1), macCatalyst(14.1), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether its colours should not depend on the light.
@property (getter=isConstantColorEnabled, nonatomic) BOOL constantColorEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether a usual photo is given too.
@property (getter=isConstantColorFallbackPhotoDeliveryEnabled, nonatomic) BOOL constantColorFallbackPhotoDeliveryEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it is taken without a sound.
@property (getter=isShutterSoundSuppressionEnabled, nonatomic) BOOL shutterSoundSuppressionEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVCapturePhotoBracketSettingsInternal;

API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCapturePhotoBracketSettings : AVCapturePhotoSettings {
@private
    AVCapturePhotoBracketSettingsInternal *_bracketSettingsInternal;
}
+ (nonnull instancetype)photoBracketSettingsWithRawPixelFormatType:(OSType)rawPixelFormatType processedFormat:(nullable NSDictionary<NSString *,id> *)processedFormat bracketedSettings:(nonnull NSArray<__kindof AVCaptureBracketedStillImageSettings *> *)bracketedSettings;
+ (nonnull instancetype)photoBracketSettingsWithRawPixelFormatType:(OSType)rawPixelFormatType rawFileType:(nullable AVFileType)rawFileType processedFormat:(nullable NSDictionary<NSString *,id> *)processedFormat processedFileType:(nullable AVFileType)processedFileType bracketedSettings:(nonnull NSArray<AVCaptureBracketedStillImageSettings *> *)bracketedSettings API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<__kindof AVCaptureBracketedStillImageSettings *> * _Nonnull bracketedSettings;
@property (getter=isLensStabilizationEnabled, nonatomic) BOOL lensStabilizationEnabled;
@end

@class AVCaptureResolvedPhotoSettingsInternal;

API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureResolvedPhotoSettings : NSObject {
@private
    AVCaptureResolvedPhotoSettingsInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) int64_t uniqueID;
@property (readonly) CMVideoDimensions photoDimensions;
@property (readonly) CMVideoDimensions rawPhotoDimensions API_UNAVAILABLE(macos);
@property (readonly) CMVideoDimensions previewDimensions API_UNAVAILABLE(macos);
@property (readonly) CMVideoDimensions embeddedThumbnailDimensions API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly) CMVideoDimensions rawEmbeddedThumbnailDimensions API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly) CMVideoDimensions portraitEffectsMatteDimensions API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (CMVideoDimensions)dimensionsForSemanticSegmentationMatteOfType:(nonnull AVSemanticSegmentationMatteType)semanticSegmentationMatteType API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
@property (readonly) CMVideoDimensions livePhotoMovieDimensions API_UNAVAILABLE(macos);
@property (readonly, getter=isFlashEnabled) BOOL flashEnabled API_UNAVAILABLE(macos);
@property (readonly, getter=isRedEyeReductionEnabled) BOOL redEyeReductionEnabled API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly) CMVideoDimensions deferredPhotoProxyDimensions API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, getter=isStillImageStabilizationEnabled) BOOL stillImageStabilizationEnabled API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isVirtualDeviceFusionEnabled) BOOL virtualDeviceFusionEnabled API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isDualCameraFusionEnabled) BOOL dualCameraFusionEnabled API_DEPRECATED("No longer supported.", ios(10.2, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly) NSUInteger expectedPhotoCount API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly) CMTimeRange photoProcessingTimeRange API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isContentAwareDistortionCorrectionEnabled) BOOL contentAwareDistortionCorrectionEnabled API_AVAILABLE(ios(14.1), macCatalyst(14.1), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isFastCapturePrioritizationEnabled) BOOL fastCapturePrioritizationEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVCapturePhotoInternal;
@class AVDepthData;
@class AVCameraCalibrationData;

API_AVAILABLE(macos(10.15), ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCapturePhoto : NSObject {
@private
    AVCapturePhotoInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) CMTime timestamp;
@property (readonly, getter=isRawPhoto) BOOL rawPhoto API_UNAVAILABLE(macos);
@property (readonly, nullable) CVPixelBufferRef pixelBuffer __attribute__((objc_returns_inner_pointer));
@property (readonly, nullable) CVPixelBufferRef previewPixelBuffer __attribute__((objc_returns_inner_pointer)) API_UNAVAILABLE(macos);
@property (readonly, nullable) NSDictionary<NSString *,id> *embeddedThumbnailPhotoFormat API_UNAVAILABLE(macos);
@property (readonly, nullable) AVDepthData *depthData API_UNAVAILABLE(macos);
@property (readonly, nullable) AVPortraitEffectsMatte *portraitEffectsMatte API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (nullable AVSemanticSegmentationMatte *)semanticSegmentationMatteForType:(nonnull AVSemanticSegmentationMatteType)semanticSegmentationMatteType API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// What is known about it: its title, who made it and so on.
@property (readonly, nonnull) NSDictionary<NSString *,id> *metadata API_UNAVAILABLE(macos);
@property (readonly, nullable) AVCameraCalibrationData *cameraCalibrationData API_UNAVAILABLE(macos);
@property (readonly) AVCaptureResolvedPhotoSettings * _Nonnull resolvedSettings;
@property (readonly) NSInteger photoCount;
@property (readonly, nullable) AVCaptureDeviceType sourceDeviceType API_UNAVAILABLE(macos);
@property (readonly, nullable) CVPixelBufferRef constantColorConfidenceMap API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly) float constantColorCenterWeightedMeanConfidenceLevel API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isConstantColorFallbackPhoto) BOOL constantColorFallbackPhoto API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

@protocol AVCapturePhotoFileDataRepresentationCustomizer;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCapturePhoto(AVCapturePhotoConversions)
- (nullable NSData *)fileDataRepresentation API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nullable NSData *)fileDataRepresentationWithCustomizer:(nonnull id<AVCapturePhotoFileDataRepresentationCustomizer>)customizer API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
- (nullable NSData *)fileDataRepresentationWithReplacementMetadata:(nullable NSDictionary<NSString *,id> *)replacementMetadata replacementEmbeddedThumbnailPhotoFormat:(nullable NSDictionary<NSString *,id> *)replacementEmbeddedThumbnailPhotoFormat replacementEmbeddedThumbnailPixelBuffer:(nullable CVPixelBufferRef)replacementEmbeddedThumbnailPixelBuffer replacementDepthData:(nullable AVDepthData *)replacementDepthData API_DEPRECATED("No longer supported.", ios(11.0, 12.0)) API_UNAVAILABLE(macos, visionos, tvos);
- (nullable CGImageRef)CGImageRepresentation API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos) __attribute__((cf_returns_not_retained));
- (nullable CGImageRef)previewCGImageRepresentation API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos) __attribute__((cf_returns_not_retained));
@end

enum __attribute__((enum_extensibility(open))) AVCaptureLensStabilizationStatus : NSInteger;
typedef enum AVCaptureLensStabilizationStatus AVCaptureLensStabilizationStatus;

enum API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos) AVCaptureLensStabilizationStatus : NSInteger {
    AVCaptureLensStabilizationStatusUnsupported = 0,
    AVCaptureLensStabilizationStatusOff = 1,
    AVCaptureLensStabilizationStatusActive = 2,
    AVCaptureLensStabilizationStatusOutOfRange = 3,
    AVCaptureLensStabilizationStatusUnavailable = 4
};

API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCapturePhoto(AVCapturePhotoBracketedCapture)
@property (readonly, nullable) AVCaptureBracketedStillImageSettings *bracketSettings API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly) NSInteger sequenceCount API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly) AVCaptureLensStabilizationStatus lensStabilizationStatus API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos)
@interface AVCaptureDeferredPhotoProxy : AVCapturePhoto
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos)
@protocol AVCapturePhotoFileDataRepresentationCustomizer <NSObject>
@optional
- (nullable NSDictionary<NSString *,id> *)replacementMetadataForPhoto:(nonnull AVCapturePhoto *)photo;
- (nullable CVPixelBufferRef)replacementEmbeddedThumbnailPixelBufferWithPhotoFormat:(NSDictionary<NSString *,id> * _Nullable * _Nonnull)replacementEmbeddedThumbnailPhotoFormatOut forPhoto:(nonnull AVCapturePhoto *)photo;
- (nullable AVDepthData *)replacementDepthDataForPhoto:(nonnull AVCapturePhoto *)photo;
- (nullable AVPortraitEffectsMatte *)replacementPortraitEffectsMatteForPhoto:(nonnull AVCapturePhoto *)photo;
- (nullable AVSemanticSegmentationMatte *)replacementSemanticSegmentationMatteOfType:(nonnull AVSemanticSegmentationMatteType)semanticSegmentationMatteType forPhoto:(nonnull AVCapturePhoto *)photo API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nonnull NSDictionary<NSString *,id> *)replacementAppleProRAWCompressionSettingsForPhoto:(nonnull AVCapturePhoto *)photo defaultSettings:(nonnull NSDictionary<NSString *,id> *)defaultSettings maximumBitDepth:(NSInteger)maximumBitDepth API_AVAILABLE(ios(14.3), macCatalyst(14.3), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
@end

#ifdef __cplusplus
}
#endif
