#import "Internal.h"
#include <stdio.h>
#include <stdlib.h>

// There are no devices, so nothing makes an instance of these classes. What only an instance could do stops the program.

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AVFoundation: %s is not implemented\n", name);
    abort();
}

@implementation AVCaptureDevice
+ (nonnull NSArray<AVCaptureDevice *> *)devices { return @[]; }
+ (nonnull NSArray<AVCaptureDevice *> *)devicesWithMediaType:(nonnull AVMediaType)mediaType { return @[]; }
+ (nullable AVCaptureDevice *)defaultDeviceWithMediaType:(nonnull AVMediaType)mediaType { return nil; }
+ (nullable AVCaptureDevice *)deviceWithUniqueID:(nonnull NSString *)deviceUniqueID { return nil; }
- (NSString *)uniqueID { Stop(__func__); }
- (NSString *)modelID { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)manufacturer { Stop(__func__); }
- (int32_t)transportType { Stop(__func__); }
- (BOOL)hasMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (BOOL)lockForConfiguration:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)unlockForConfiguration { Stop(__func__); }
- (BOOL)supportsAVCaptureSessionPreset:(nonnull AVCaptureSessionPreset)preset { Stop(__func__); }
- (BOOL)isConnected { Stop(__func__); }
- (BOOL)isInUseByAnotherApplication { Stop(__func__); }
- (BOOL)isSuspended { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)linkedDevices { Stop(__func__); }
- (NSArray<AVCaptureDeviceFormat *> *)formats { Stop(__func__); }
- (AVCaptureDeviceFormat *)activeFormat { Stop(__func__); }
- (void)setActiveFormat:(AVCaptureDeviceFormat *)value { Stop(__func__); }
- (CMTime)activeVideoMinFrameDuration { Stop(__func__); }
- (void)setActiveVideoMinFrameDuration:(CMTime)value { Stop(__func__); }
- (CMTime)activeVideoMaxFrameDuration { Stop(__func__); }
- (void)setActiveVideoMaxFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isVideoFrameDurationLocked { Stop(__func__); }
- (CMTime)minSupportedLockedVideoFrameDuration { Stop(__func__); }
- (BOOL)isFollowingExternalSyncDevice { Stop(__func__); }
- (CMTime)minSupportedExternalSyncFrameDuration { Stop(__func__); }
- (BOOL)isAdjustingSignalCompensationDelayWhileRunningSupported { Stop(__func__); }
- (BOOL)isAutoVideoFrameRateEnabled { Stop(__func__); }
- (void)setAutoVideoFrameRateEnabled:(BOOL)value { Stop(__func__); }
- (NSArray<AVCaptureDeviceInputSource *> *)inputSources { Stop(__func__); }
- (AVCaptureDeviceInputSource *)activeInputSource { Stop(__func__); }
- (void)setActiveInputSource:(AVCaptureDeviceInputSource *)value { Stop(__func__); }
- (AVCaptureDevicePosition)position { Stop(__func__); }
- (AVCaptureDeviceType)deviceType { Stop(__func__); }
+ (nullable AVCaptureDevice *)defaultDeviceWithDeviceType:(nonnull AVCaptureDeviceType)deviceType mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position { return nil; }
+ (AVCaptureDevice *)userPreferredCamera { return nil; }
+ (void)setUserPreferredCamera:(AVCaptureDevice *)value {}
+ (AVCaptureDevice *)systemPreferredCamera { return nil; }
- (BOOL)isPrimaryConstituentDeviceSwitchingBehaviorLockedWithDeviceSupported { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehaviorLockedWithDevice:(nonnull AVCaptureDevice *)device { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehavior:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)primaryConstituentDeviceSwitchingBehavior { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)primaryConstituentDeviceRestrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)activePrimaryConstituentDeviceSwitchingBehavior { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)activePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCaptureDevice *)activePrimaryConstituentDevice { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)supportedFallbackPrimaryConstituentDevices { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)fallbackPrimaryConstituentDevices { Stop(__func__); }
- (void)setFallbackPrimaryConstituentDevices:(NSArray<AVCaptureDevice *> *)value { Stop(__func__); }
- (BOOL)hasFlash { Stop(__func__); }
- (BOOL)isFlashAvailable { Stop(__func__); }
- (BOOL)isFlashModeSupported:(AVCaptureFlashMode)flashMode { Stop(__func__); }
- (AVCaptureFlashMode)flashMode { Stop(__func__); }
- (void)setFlashMode:(AVCaptureFlashMode)value { Stop(__func__); }
- (BOOL)hasTorch { Stop(__func__); }
- (BOOL)isTorchAvailable { Stop(__func__); }
- (BOOL)isTorchActive { Stop(__func__); }
- (float)torchLevel { Stop(__func__); }
- (BOOL)isTorchModeSupported:(AVCaptureTorchMode)torchMode { Stop(__func__); }
- (AVCaptureTorchMode)torchMode { Stop(__func__); }
- (void)setTorchMode:(AVCaptureTorchMode)value { Stop(__func__); }
- (BOOL)setTorchModeOnWithLevel:(float)torchLevel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)isFocusModeSupported:(AVCaptureFocusMode)focusMode { Stop(__func__); }
- (AVCaptureFocusMode)focusMode { Stop(__func__); }
- (void)setFocusMode:(AVCaptureFocusMode)value { Stop(__func__); }
- (BOOL)isFocusPointOfInterestSupported { Stop(__func__); }
- (CGPoint)focusPointOfInterest { Stop(__func__); }
- (void)setFocusPointOfInterest:(CGPoint)value { Stop(__func__); }
- (BOOL)isFocusRectOfInterestSupported { Stop(__func__); }
- (CGSize)minFocusRectOfInterestSize { Stop(__func__); }
- (CGRect)focusRectOfInterest { Stop(__func__); }
- (void)setFocusRectOfInterest:(CGRect)value { Stop(__func__); }
- (CGRect)defaultRectForFocusPointOfInterest:(CGPoint)pointOfInterest { Stop(__func__); }
- (BOOL)isAdjustingFocus { Stop(__func__); }
- (NSInteger)minimumFocusDistance { Stop(__func__); }
- (void)setCinematicVideoTrackingFocusWithDetectedObjectID:(NSInteger)detectedObjectID focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (void)setCinematicVideoTrackingFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (void)setCinematicVideoFixedFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (BOOL)isExposureModeSupported:(AVCaptureExposureMode)exposureMode { Stop(__func__); }
- (AVCaptureExposureMode)exposureMode { Stop(__func__); }
- (void)setExposureMode:(AVCaptureExposureMode)value { Stop(__func__); }
- (BOOL)isExposurePointOfInterestSupported { Stop(__func__); }
- (CGPoint)exposurePointOfInterest { Stop(__func__); }
- (void)setExposurePointOfInterest:(CGPoint)value { Stop(__func__); }
- (BOOL)isExposureRectOfInterestSupported { Stop(__func__); }
- (CGSize)minExposureRectOfInterestSize { Stop(__func__); }
- (CGRect)exposureRectOfInterest { Stop(__func__); }
- (void)setExposureRectOfInterest:(CGRect)value { Stop(__func__); }
- (CGRect)defaultRectForExposurePointOfInterest:(CGPoint)pointOfInterest { Stop(__func__); }
- (BOOL)isAdjustingExposure { Stop(__func__); }
- (BOOL)isWhiteBalanceModeSupported:(AVCaptureWhiteBalanceMode)whiteBalanceMode { Stop(__func__); }
- (AVCaptureWhiteBalanceMode)whiteBalanceMode { Stop(__func__); }
- (void)setWhiteBalanceMode:(AVCaptureWhiteBalanceMode)value { Stop(__func__); }
- (BOOL)isAdjustingWhiteBalance { Stop(__func__); }
- (CGFloat)displayVideoZoomFactorMultiplier { Stop(__func__); }
+ (AVAuthorizationStatus)authorizationStatusForMediaType:(nonnull AVMediaType)mediaType {
    if (![mediaType isEqual:AVMediaTypeVideo] && ![mediaType isEqual:AVMediaTypeAudio]) {
        [NSException raise:NSInvalidArgumentException format:@"*** +[%@ %@] The passed media type '%@' is not supported", self, NSStringFromSelector(_cmd), mediaType];
    }
    return AVAuthorizationStatusAuthorized;
}
+ (void)requestAccessForMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(BOOL))handler {
    BOOL isGiven = [self authorizationStatusForMediaType:mediaType] == AVAuthorizationStatusAuthorized;
    AVFXAsync(^{ handler(isGiven); });
}
- (BOOL)transportControlsSupported { Stop(__func__); }
- (AVCaptureDeviceTransportControlsPlaybackMode)transportControlsPlaybackMode { Stop(__func__); }
- (AVCaptureDeviceTransportControlsSpeed)transportControlsSpeed { Stop(__func__); }
- (void)setTransportControlsPlaybackMode:(AVCaptureDeviceTransportControlsPlaybackMode)mode speed:(AVCaptureDeviceTransportControlsSpeed)speed { Stop(__func__); }
- (AVCaptureColorSpace)activeColorSpace { Stop(__func__); }
- (void)setActiveColorSpace:(AVCaptureColorSpace)value { Stop(__func__); }
+ (AVCaptureCenterStageControlMode)centerStageControlMode { return AVCaptureCenterStageControlModeUser; }
+ (void)setCenterStageControlMode:(AVCaptureCenterStageControlMode)value {}
+ (BOOL)isCenterStageEnabled { return NO; }
+ (void)setCenterStageEnabled:(BOOL)value {}
- (BOOL)isCenterStageActive { Stop(__func__); }
- (CGRect)centerStageRectOfInterest { Stop(__func__); }
- (void)setCenterStageRectOfInterest:(CGRect)value { Stop(__func__); }
+ (BOOL)isPortraitEffectEnabled { return NO; }
- (BOOL)isPortraitEffectActive { Stop(__func__); }
+ (BOOL)reactionEffectsEnabled { return NO; }
+ (BOOL)reactionEffectGesturesEnabled { return NO; }
- (BOOL)canPerformReactionEffects { Stop(__func__); }
- (NSSet<AVCaptureReactionType> *)availableReactionTypes { Stop(__func__); }
- (void)performEffectForReaction:(nonnull AVCaptureReactionType)reactionType { Stop(__func__); }
- (NSArray<AVCaptureReactionEffectState *> *)reactionEffectsInProgress { Stop(__func__); }
+ (BOOL)isBackgroundReplacementEnabled { return NO; }
- (BOOL)isBackgroundReplacementActive { Stop(__func__); }
- (BOOL)isContinuityCamera { Stop(__func__); }
- (AVCaptureDevice *)companionDeskViewCamera { Stop(__func__); }
+ (AVCaptureMicrophoneMode)preferredMicrophoneMode { return AVCaptureMicrophoneModeStandard; }
+ (AVCaptureMicrophoneMode)activeMicrophoneMode { return AVCaptureMicrophoneModeStandard; }
+ (void)showSystemUserInterface:(AVCaptureSystemUserInterface)systemUserInterface {}
- (NSSet<AVSpatialCaptureDiscomfortReason> *)spatialCaptureDiscomfortReasons { Stop(__func__); }
- (NSSet<AVCaptureSceneMonitoringStatus> *)cinematicVideoCaptureSceneMonitoringStatuses { Stop(__func__); }
- (BOOL)isContinuousAutoFocusTrackingEnabled { Stop(__func__); }
- (void)setContinuousAutoFocusTrackingEnabled:(BOOL)value { Stop(__func__); }
- (float)continuousAutoFocusTrackingLensPositionBias { Stop(__func__); }
- (void)setContinuousAutoFocusTrackingLensPositionBias:(float)value { Stop(__func__); }
- (BOOL)isContinuousAutoFocusTrackingSubjectAcquired { Stop(__func__); }
+ (BOOL)isStudioLightEnabled { return NO; }
- (BOOL)isStudioLightActive { Stop(__func__); }
+ (BOOL)isEdgeLightEnabled { return NO; }
+ (BOOL)isEdgeLightActive { return NO; }
- (void)setCameraLensSmudgeDetectionEnabled:(BOOL)cameraLensSmudgeDetectionEnabled detectionInterval:(CMTime)detectionInterval { Stop(__func__); }
- (BOOL)isCameraLensSmudgeDetectionEnabled { Stop(__func__); }
- (CMTime)cameraLensSmudgeDetectionInterval { Stop(__func__); }
- (AVCaptureCameraLensSmudgeDetectionStatus)cameraLensSmudgeDetectionStatus { Stop(__func__); }
@end

@implementation AVCaptureDeviceInput
+ (nullable instancetype)deviceInputWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError { return [[self alloc] initWithDevice:device error:outError]; }
- (nullable instancetype)initWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError {
    // There is no device that could be given.
    if (outError) *outError = AVFXError(AVErrorDeviceNotConnected, 0, nil);
    return nil;
}
- (AVCaptureDevice *)device { Stop(__func__); }
- (BOOL)isLockedVideoFrameDurationSupported { Stop(__func__); }
- (CMTime)activeLockedVideoFrameDuration { Stop(__func__); }
- (void)setActiveLockedVideoFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isExternalSyncSupported { Stop(__func__); }
- (void)followExternalSyncDevice:(nonnull AVExternalSyncDevice *)externalSyncDevice videoFrameDuration:(CMTime)frameDuration delegate:(id<AVExternalSyncDeviceDelegate> _Nullable)delegate { Stop(__func__); }
- (CMTime)activeExternalSyncVideoFrameDuration { Stop(__func__); }
- (AVExternalSyncDevice *)externalSyncDevice { Stop(__func__); }
- (void)unfollowExternalSyncDevice { Stop(__func__); }
- (BOOL)isMultichannelAudioModeSupported:(AVCaptureMultichannelAudioMode)multichannelAudioMode { Stop(__func__); }
- (AVCaptureMultichannelAudioMode)multichannelAudioMode { Stop(__func__); }
- (void)setMultichannelAudioMode:(AVCaptureMultichannelAudioMode)value { Stop(__func__); }
- (BOOL)isWindNoiseRemovalSupported { Stop(__func__); }
- (BOOL)isWindNoiseRemovalEnabled { Stop(__func__); }
- (void)setWindNoiseRemovalEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isAudioZoomSupported { Stop(__func__); }
- (BOOL)isAudioZoomEnabled { Stop(__func__); }
- (void)setAudioZoomEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCinematicVideoCaptureSupported { Stop(__func__); }
- (BOOL)isCinematicVideoCaptureEnabled { Stop(__func__); }
- (void)setCinematicVideoCaptureEnabled:(BOOL)value { Stop(__func__); }
- (float)simulatedAperture { Stop(__func__); }
- (void)setSimulatedAperture:(float)value { Stop(__func__); }
@end

@implementation AVCaptureDeviceDiscoverySession
+ (nonnull instancetype)discoverySessionWithDeviceTypes:(nonnull NSArray<AVCaptureDeviceType> *)deviceTypes mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position { return [self new]; }
- (NSArray<AVCaptureDevice *> *)devices { return @[]; }
@end

