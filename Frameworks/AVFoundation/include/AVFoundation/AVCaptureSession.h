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

/// Sent when a session stopped because of an error.
extern const NSNotificationName _Nonnull AVCaptureSessionRuntimeErrorNotification __attribute__((swift_name("AVCaptureSession.runtimeErrorNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The error, in that notification.
extern NSString *const _Nonnull AVCaptureSessionErrorKey API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when a session has started.
extern const NSNotificationName _Nonnull AVCaptureSessionDidStartRunningNotification __attribute__((swift_name("AVCaptureSession.didStartRunningNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when a session has stopped.
extern const NSNotificationName _Nonnull AVCaptureSessionDidStopRunningNotification __attribute__((swift_name("AVCaptureSession.didStopRunningNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when something else needs the devices.
extern const NSNotificationName _Nonnull AVCaptureSessionWasInterruptedNotification __attribute__((swift_name("AVCaptureSession.wasInterruptedNotification"))) API_AVAILABLE(macos(10.14), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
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
/// Why, in that notification.
extern NSString *const _Nonnull AVCaptureSessionInterruptionReasonKey API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// How hot the machine is, in that notification.
extern NSString *const _Nonnull AVCaptureSessionInterruptionSystemPressureStateKey API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// Sent when the devices are back.
extern const NSNotificationName _Nonnull AVCaptureSessionInterruptionEndedNotification __attribute__((swift_name("AVCaptureSession.interruptionEndedNotification"))) API_AVAILABLE(macos(10.14), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@class AVCaptureInput;
@class AVCaptureOutput;
@class AVCaptureConnection;
@class AVCaptureControl;
@class AVCaptureSessionInternal;
@protocol AVCaptureSessionControlsDelegate;
@protocol AVCaptureSessionDeferredStartDelegate;

/// Brings devices and outputs together. There are no devices here, so nothing comes out of it.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureSession : NSObject {
@private
    AVCaptureSessionInternal *_internal;
}
/// Whether a preset is known.
- (BOOL)canSetSessionPreset:(nonnull AVCaptureSessionPreset)preset API_UNAVAILABLE(visionos);
/// How good the media should be. One that isn't known throws.
@property (copy, nonatomic, nonnull) AVCaptureSessionPreset sessionPreset API_UNAVAILABLE(visionos);
/// Where media comes from.
@property (readonly, nonatomic) NSArray<__kindof AVCaptureInput *> * _Nonnull inputs;
/// Whether an input fits.
- (BOOL)canAddInput:(nonnull AVCaptureInput *)input;
/// Adds an input.
- (void)addInput:(nonnull AVCaptureInput *)input;
/// Takes out an input.
- (void)removeInput:(nonnull AVCaptureInput *)input;
/// Where media goes.
@property (readonly, nonatomic) NSArray<__kindof AVCaptureOutput *> * _Nonnull outputs;
/// Whether an output fits. One of another session doesn't.
- (BOOL)canAddOutput:(nonnull AVCaptureOutput *)output;
/// Adds an output.
- (void)addOutput:(nonnull AVCaptureOutput *)output;
/// Takes out an output.
- (void)removeOutput:(nonnull AVCaptureOutput *)output;
/// Adds an input, and connects it to nothing.
- (void)addInputWithNoConnections:(nonnull AVCaptureInput *)input API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// Adds an output, and connects it to nothing.
- (void)addOutputWithNoConnections:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// What is connected. Empty here.
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureConnection *> *connections API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(10.15), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether a connection fits. Never here.
- (BOOL)canAddConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// Adds a connection. Always throws here.
- (void)addConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// Takes out a connection.
- (void)removeConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// Whether there are controls on the camera. Never here.
@property (readonly, nonatomic) BOOL supportsControls API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// How many of them there can be.
@property (readonly, nonatomic) NSInteger maxControlsCount API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Sets who is told about controls, and the queue for it.
- (void)setControlsDelegate:(nullable id<AVCaptureSessionControlsDelegate>)controlsDelegate queue:(nullable dispatch_queue_t)controlsDelegateCallbackQueue API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// Who is told about controls. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureSessionControlsDelegate> controlsDelegate API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// The queue for that.
@property (readonly, nonatomic, nullable) dispatch_queue_t controlsDelegateCallbackQueue API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// The controls.
@property (readonly, nonatomic, nonnull) NSArray<__kindof AVCaptureControl *> *controls API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// Whether a control fits. Never here.
- (BOOL)canAddControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// Adds a control. Always throws here.
- (void)addControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// Takes out a control.
- (void)removeControl:(nonnull AVCaptureControl *)control API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos);
/// Begins some changes that happen together.
- (void)beginConfiguration;
/// Ends them.
- (void)commitConfiguration;
/// Whether it runs. Can be observed.
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (readonly, getter=isInterrupted, nonatomic) BOOL interrupted API_AVAILABLE(ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos);
@property (readonly, getter=isMultitaskingCameraAccessSupported, nonatomic) BOOL multitaskingCameraAccessSupported API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
@property (getter=isMultitaskingCameraAccessEnabled, nonatomic) BOOL multitaskingCameraAccessEnabled API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
@property (nonatomic) BOOL usesApplicationAudioSession API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL automaticallyConfiguresApplicationAudioSession API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL configuresApplicationAudioSessionToMixWithOthers API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL configuresApplicationAudioSessionForBluetoothHighQualityRecording API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos);
@property (nonatomic) BOOL automaticallyConfiguresCaptureDeviceForWideColor API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// Starts it.
- (void)startRunning;
/// Stops it.
- (void)stopRunning;
/// The clock of its devices. NULL, as there are none.
@property (readonly, nonatomic, nullable) CMClockRef synchronizationClock API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(12.3), tvos(17.0), visionos(1.0));
/// An older name for that clock.
@property (readonly, nonatomic, nullable) CMClockRef masterClock API_DEPRECATED("No longer supported.", ios(7.0, 15.4), macCatalyst(14.0, 15.4), macos(10.9, 12.3)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, nonatomic) float hardwareCost API_AVAILABLE(ios(16.0), macCatalyst(16.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether the program can say when the outputs start that start later. Never here.
@property (readonly, getter=isManualDeferredStartSupported, nonatomic) BOOL manualDeferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether they start by themselves.
@property (nonatomic) BOOL automaticallyRunsDeferredStart API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Starts them.
- (void)runDeferredStartWhenNeeded API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
/// Who is told about that. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureSessionDeferredStartDelegate> deferredStartDelegate API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// The queue for that.
@property (readonly, nonatomic, nullable) dispatch_queue_t deferredStartDelegateCallbackQueue API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Sets who is told about that, and the queue for it.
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

/// How pictures of two fields are given.
enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(visionos, ios, macCatalyst, watchos, tvos) AVVideoFieldMode : NSInteger {
    /// Both, one line after another.
    AVVideoFieldModeBoth = 0,
    /// Only the upper one.
    AVVideoFieldModeTopOnly = 1,
    /// Only the lower one.
    AVVideoFieldModeBottomOnly = 2,
    /// Joined to one picture.
    AVVideoFieldModeDeinterlace = 3
};
@class AVCaptureAudioChannel;
@class AVCaptureVideoPreviewLayer;
@class AVCaptureInputPort;
@class AVCaptureConnectionInternal;

/// Brings media from ports to an output or a layer.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureConnection : NSObject {
@private
    AVCaptureConnectionInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One from ports to an output.
+ (nonnull instancetype)connectionWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// One from a port to a layer.
+ (nonnull instancetype)connectionWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Makes one from ports to an output.
- (nonnull instancetype)initWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
/// Makes one from a port to a layer.
- (nonnull instancetype)initWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where the media comes from.
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureInputPort *> *inputPorts API_AVAILABLE(visionos(2.1));
/// Where it goes, or nil.
@property (readonly, nonatomic, nullable) AVCaptureOutput *output API_AVAILABLE(visionos(2.1));
/// The layer it goes to, or nil.
@property (readonly, nonatomic, nullable) AVCaptureVideoPreviewLayer *videoPreviewLayer API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Whether media may go through.
@property (getter=isEnabled, nonatomic) BOOL enabled API_UNAVAILABLE(visionos);
/// Whether media could go through now.
@property (readonly, getter=isActive, nonatomic) BOOL active API_UNAVAILABLE(visionos);
/// The channels of its sound. Empty here.
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureAudioChannel *> *audioChannels API_UNAVAILABLE(visionos);
/// Whether it can do this for pictures: mirroring. Never here.
@property (readonly, getter=isVideoMirroringSupported, nonatomic) BOOL supportsVideoMirroring;
/// How this is set for its pictures: video mirrored. It can't be changed here.
@property (getter=isVideoMirrored, nonatomic) BOOL videoMirrored;
/// How this is set for its pictures: automatically adjusts video mirroring. It can't be changed here.
@property (nonatomic) BOOL automaticallyAdjustsVideoMirroring API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Whether pictures can be turned by an angle. Never here.
- (BOOL)isVideoRotationAngleSupported:(CGFloat)videoRotationAngle API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// How this is set for its pictures: video rotation angle. It can't be changed here.
@property (nonatomic) CGFloat videoRotationAngle API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Whether it can do this for pictures: orientation. Never here.
@property (readonly, getter=isVideoOrientationSupported, nonatomic) BOOL supportsVideoOrientation API_DEPRECATED("No longer supported.", ios(4.0, 17.0), macCatalyst(14.0, 17.0), macos(10.7, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// How this is set for its pictures: video orientation. It can't be changed here.
@property (nonatomic) AVCaptureVideoOrientation videoOrientation API_DEPRECATED("No longer supported.", ios(4.0, 17.0), macCatalyst(14.0, 17.0), macos(10.7, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// Whether it can do this for pictures: field mode. Never here.
@property (readonly, getter=isVideoFieldModeSupported, nonatomic) BOOL supportsVideoFieldMode API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// How this is set for its pictures: video field mode. It can't be changed here.
@property (nonatomic) AVVideoFieldMode videoFieldMode API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// Whether it can do this for pictures: min frame duration. Never here.
@property (readonly, getter=isVideoMinFrameDurationSupported, nonatomic) BOOL supportsVideoMinFrameDuration API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// How this is set for its pictures: video min frame duration. It can't be changed here.
@property (nonatomic) CMTime videoMinFrameDuration API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// Whether it can do this for pictures: max frame duration. Never here.
@property (readonly, getter=isVideoMaxFrameDurationSupported, nonatomic) BOOL supportsVideoMaxFrameDuration API_AVAILABLE(macos(10.9)) API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// How this is set for its pictures: video max frame duration. It can't be changed here.
@property (nonatomic) CMTime videoMaxFrameDuration API_AVAILABLE(macos(10.9)) API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(tvos, visionos);
/// How this is set for its pictures: video max scale and crop factor. It can't be changed here.
@property (readonly, nonatomic) CGFloat videoMaxScaleAndCropFactor API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// How this is set for its pictures: video scale and crop factor. It can't be changed here.
@property (nonatomic) CGFloat videoScaleAndCropFactor API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) AVCaptureVideoStabilizationMode preferredVideoStabilizationMode API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) AVCaptureVideoStabilizationMode activeVideoStabilizationMode API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// Whether it can do this for pictures: stabilization. Never here.
@property (readonly, getter=isVideoStabilizationSupported, nonatomic) BOOL supportsVideoStabilization API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// How this is set for its pictures: video stabilization enabled. It can't be changed here.
@property (readonly, getter=isVideoStabilizationEnabled, nonatomic) BOOL videoStabilizationEnabled API_DEPRECATED("No longer supported.", ios(6.0, 8.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) BOOL enablesVideoStabilizationWhenAvailable API_DEPRECATED("No longer supported.", ios(6.0, 8.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isCameraIntrinsicMatrixDeliverySupported, nonatomic) BOOL cameraIntrinsicMatrixDeliverySupported API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isCameraIntrinsicMatrixDeliveryEnabled, nonatomic) BOOL cameraIntrinsicMatrixDeliveryEnabled API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// Whether noise can be taken out of dark pictures. Never here.
@property (readonly, getter=isLowLightVideoNoiseReductionSupported, nonatomic) BOOL lowLightVideoNoiseReductionSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether that is done. It can't be changed here.
@property (nonatomic) BOOL automaticallyEnablesLowLightVideoNoiseReduction API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether that is done. It can't be changed here.
@property (getter=isLowLightVideoNoiseReductionEnabled, nonatomic) BOOL lowLightVideoNoiseReductionEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

@class AVCaptureAudioChannelInternal;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureAudioChannel : NSObject {
@private
    AVCaptureAudioChannelInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) float averagePowerLevel;
@property (readonly, nonatomic) float peakHoldLevel;
/// How loud it is, from 0 to 1.
@property (nonatomic) float volume API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (getter=isEnabled, nonatomic) BOOL enabled API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
