#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVCaptureDevice.h>
#import <AVFoundation/AVCaptureSessionPreset.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSync.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSNotificationName AVCaptureSessionRuntimeErrorNotification __attribute__((swift_name("AVCaptureSession.runtimeErrorNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVCaptureSessionErrorKey API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const NSNotificationName AVCaptureSessionDidStartRunningNotification __attribute__((swift_name("AVCaptureSession.didStartRunningNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const NSNotificationName AVCaptureSessionDidStopRunningNotification __attribute__((swift_name("AVCaptureSession.didStopRunningNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const NSNotificationName AVCaptureSessionWasInterruptedNotification __attribute__((swift_name("AVCaptureSession.wasInterruptedNotification"))) API_AVAILABLE(macos(10.14), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) AVCaptureSessionInterruptionReason : NSInteger;
typedef enum AVCaptureSessionInterruptionReason AVCaptureSessionInterruptionReason;

enum API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos) AVCaptureSessionInterruptionReason : NSInteger {
    AVCaptureSessionInterruptionReasonVideoDeviceNotAvailableInBackground = 1,
    AVCaptureSessionInterruptionReasonAudioDeviceInUseByAnotherClient = 2,
    AVCaptureSessionInterruptionReasonVideoDeviceInUseByAnotherClient = 3,
    AVCaptureSessionInterruptionReasonVideoDeviceNotAvailableWithMultipleForegroundApps = 4,
    AVCaptureSessionInterruptionReasonVideoDeviceNotAvailableDueToSystemPressure API_AVAILABLE(ios(11.1), macCatalyst(14.0), visionos(1.0)) = 5,
    AVCaptureSessionInterruptionReasonSensitiveContentMitigationActivated API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(macos) = 6
};
extern NSString *const AVCaptureSessionInterruptionReasonKey API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern NSString *const AVCaptureSessionInterruptionSystemPressureStateKey API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern const NSNotificationName AVCaptureSessionInterruptionEndedNotification __attribute__((swift_name("AVCaptureSession.interruptionEndedNotification"))) API_AVAILABLE(macos(10.14), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@class AVCaptureInput;
@class AVCaptureOutput;
@class AVCaptureConnection;
@class AVCaptureControl;
@class AVCaptureSessionInternal;
@protocol AVCaptureSessionControlsDelegate;
@protocol AVCaptureSessionDeferredStartDelegate;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureSession : NSObject {
@private
    AVCaptureSessionInternal *_internal;
}
- (BOOL)canSetSessionPreset:(nonnull AVCaptureSessionPreset)preset API_UNAVAILABLE(visionos);
@property (copy, nonatomic) AVCaptureSessionPreset sessionPreset API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<__kindof AVCaptureInput *> * _Nonnull inputs;
- (BOOL)canAddInput:(nonnull AVCaptureInput *)input;
- (void)addInput:(nonnull AVCaptureInput *)input;
- (void)removeInput:(nonnull AVCaptureInput *)input;
@property (readonly, nonatomic) NSArray<__kindof AVCaptureOutput *> * _Nonnull outputs;
- (BOOL)canAddOutput:(nonnull AVCaptureOutput *)output;
- (void)addOutput:(nonnull AVCaptureOutput *)output;
- (void)removeOutput:(nonnull AVCaptureOutput *)output;
- (void)addInputWithNoConnections:(nonnull AVCaptureInput *)input API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
- (void)addOutputWithNoConnections:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
@property (readonly, nonatomic) NSArray<AVCaptureConnection *> *connections API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(10.15), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)canAddConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
- (void)addConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
- (void)removeConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
@property (readonly, nonatomic) BOOL supportsControls API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSInteger maxControlsCount API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)setControlsDelegate:(nullable id<AVCaptureSessionControlsDelegate>)controlsDelegate queue:(nullable dispatch_queue_t)controlsDelegateCallbackQueue API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) id<AVCaptureSessionControlsDelegate> controlsDelegate API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) dispatch_queue_t controlsDelegateCallbackQueue API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<__kindof AVCaptureControl *> *controls API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
- (BOOL)canAddControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
- (void)addControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
- (void)removeControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
- (void)beginConfiguration;
- (void)commitConfiguration;
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (readonly, getter=isInterrupted, nonatomic) BOOL interrupted API_AVAILABLE(ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos);
@property (readonly, getter=isMultitaskingCameraAccessSupported, nonatomic) BOOL multitaskingCameraAccessSupported API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
@property (getter=isMultitaskingCameraAccessEnabled, nonatomic) BOOL multitaskingCameraAccessEnabled API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
@property (nonatomic) BOOL usesApplicationAudioSession API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL automaticallyConfiguresApplicationAudioSession API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL configuresApplicationAudioSessionToMixWithOthers API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL configuresApplicationAudioSessionForBluetoothHighQualityRecording API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos);
@property (nonatomic) BOOL automaticallyConfiguresCaptureDeviceForWideColor API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)startRunning;
- (void)stopRunning;
@property (readonly, nonatomic, nullable) CMClockRef synchronizationClock API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(12.3), tvos(17.0), visionos(1.0));
@property (readonly, nonatomic, nullable) CMClockRef masterClock API_DEPRECATED("No longer supported.", ios(7.0, 15.4), macCatalyst(14.0, 15.4), macos(10.9, 12.3)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, nonatomic) float hardwareCost API_AVAILABLE(ios(16.0), macCatalyst(16.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isManualDeferredStartSupported, nonatomic) BOOL manualDeferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) BOOL automaticallyRunsDeferredStart API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (void)runDeferredStartWhenNeeded API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic, nullable) id<AVCaptureSessionDeferredStartDelegate> deferredStartDelegate API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) dispatch_queue_t deferredStartDelegateCallbackQueue API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (void)setDeferredStartDelegate:(nullable id<AVCaptureSessionDeferredStartDelegate>)deferredStartDelegate deferredStartDelegateCallbackQueue:(nullable dispatch_queue_t)deferredStartDelegateCallbackQueue API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@end

API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureSessionControlsDelegate <NSObject>
- (void)sessionControlsDidBecomeActive:(nonnull AVCaptureSession *)session;
- (void)sessionControlsWillEnterFullscreenAppearance:(nonnull AVCaptureSession *)session;
- (void)sessionControlsWillExitFullscreenAppearance:(nonnull AVCaptureSession *)session;
- (void)sessionControlsDidBecomeInactive:(nonnull AVCaptureSession *)session;
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureSessionDeferredStartDelegate <NSObject>
- (void)sessionWillRunDeferredStart:(nonnull AVCaptureSession *)session;
- (void)sessionDidRunDeferredStart:(nonnull AVCaptureSession *)session;
@end

API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(macos, watchos)
@interface AVCaptureMultiCamSession : AVCaptureSession
@property (readonly, getter=isMultiCamSupported, nonatomic, class) BOOL multiCamSupported;
@property (readonly, nonatomic) float hardwareCost API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) float systemPressureCost API_UNAVAILABLE(visionos);
@end

enum __attribute__((enum_extensibility(open))) AVVideoFieldMode : NSInteger;
typedef enum AVVideoFieldMode AVVideoFieldMode;

enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(visionos, ios, macCatalyst, watchos, tvos) AVVideoFieldMode : NSInteger {
    AVVideoFieldModeBoth = 0,
    AVVideoFieldModeTopOnly = 1,
    AVVideoFieldModeBottomOnly = 2,
    AVVideoFieldModeDeinterlace = 3
};
@class AVCaptureAudioChannel;
@class AVCaptureVideoPreviewLayer;
@class AVCaptureInputPort;
@class AVCaptureConnectionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureConnection : NSObject {
@private
    AVCaptureConnectionInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)connectionWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
+ (nonnull instancetype)connectionWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nonnull instancetype)initWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
- (nonnull instancetype)initWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<AVCaptureInputPort *> *inputPorts API_AVAILABLE(visionos(2.1));
@property (readonly, nonatomic, nullable) AVCaptureOutput *output API_AVAILABLE(visionos(2.1));
@property (readonly, nonatomic, nullable) AVCaptureVideoPreviewLayer *videoPreviewLayer API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (getter=isEnabled, nonatomic) BOOL enabled API_UNAVAILABLE(visionos);
@property (readonly, getter=isActive, nonatomic) BOOL active API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<AVCaptureAudioChannel *> *audioChannels API_UNAVAILABLE(visionos);
@property (readonly, getter=isVideoMirroringSupported, nonatomic) BOOL supportsVideoMirroring;
@property (getter=isVideoMirrored, nonatomic) BOOL videoMirrored;
@property (nonatomic) BOOL automaticallyAdjustsVideoMirroring API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (BOOL)isVideoRotationAngleSupported:(CGFloat)videoRotationAngle API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (nonatomic) CGFloat videoRotationAngle API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isVideoOrientationSupported, nonatomic) BOOL supportsVideoOrientation API_DEPRECATED("No longer supported.", ios(4.0, 17.0), macCatalyst(14.0, 17.0), macos(10.7, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (nonatomic) AVCaptureVideoOrientation videoOrientation API_DEPRECATED("No longer supported.", ios(4.0, 17.0), macCatalyst(14.0, 17.0), macos(10.7, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, getter=isVideoFieldModeSupported, nonatomic) BOOL supportsVideoFieldMode API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (nonatomic) AVVideoFieldMode videoFieldMode API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (readonly, getter=isVideoMinFrameDurationSupported, nonatomic) BOOL supportsVideoMinFrameDuration API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (nonatomic) CMTime videoMinFrameDuration API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, getter=isVideoMaxFrameDurationSupported, nonatomic) BOOL supportsVideoMaxFrameDuration API_AVAILABLE(macos(10.9)) API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (nonatomic) CMTime videoMaxFrameDuration API_AVAILABLE(macos(10.9)) API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, nonatomic) CGFloat videoMaxScaleAndCropFactor API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) CGFloat videoScaleAndCropFactor API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) AVCaptureVideoStabilizationMode preferredVideoStabilizationMode API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) AVCaptureVideoStabilizationMode activeVideoStabilizationMode API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isVideoStabilizationSupported, nonatomic) BOOL supportsVideoStabilization API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isVideoStabilizationEnabled, nonatomic) BOOL videoStabilizationEnabled API_DEPRECATED("No longer supported.", ios(6.0, 8.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) BOOL enablesVideoStabilizationWhenAvailable API_DEPRECATED("No longer supported.", ios(6.0, 8.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isCameraIntrinsicMatrixDeliverySupported, nonatomic) BOOL cameraIntrinsicMatrixDeliverySupported API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isCameraIntrinsicMatrixDeliveryEnabled, nonatomic) BOOL cameraIntrinsicMatrixDeliveryEnabled API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isLowLightVideoNoiseReductionSupported, nonatomic) BOOL lowLightVideoNoiseReductionSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL automaticallyEnablesLowLightVideoNoiseReduction API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@property (getter=isLowLightVideoNoiseReductionEnabled, nonatomic) BOOL lowLightVideoNoiseReductionEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

@class AVCaptureAudioChannelInternal;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureAudioChannel : NSObject {
@private
    AVCaptureAudioChannelInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) float averagePowerLevel;
@property (readonly, nonatomic) float peakHoldLevel;
@property (nonatomic) float volume API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (getter=isEnabled, nonatomic) BOOL enabled API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
