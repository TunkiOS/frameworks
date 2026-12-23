#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVCaptureSessionPreset.h>
#import <AVFoundation/AVCaptureReactions.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreGraphics/CGBase.h>
#import <CoreGraphics/CGGeometry.h>

@class CALayer;

#ifdef __cplusplus
extern "C" {
#endif

/// Sent when there is another device.
extern const NSNotificationName _Nonnull AVCaptureDeviceWasConnectedNotification __attribute__((swift_name("AVCaptureDevice.wasConnectedNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
/// Sent when a device is gone.
extern const NSNotificationName _Nonnull AVCaptureDeviceWasDisconnectedNotification __attribute__((swift_name("AVCaptureDevice.wasDisconnectedNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
/// Sent when a camera sees something else.
extern const NSNotificationName _Nonnull AVCaptureDeviceSubjectAreaDidChangeNotification __attribute__((swift_name("AVCaptureDevice.subjectAreaDidChangeNotification"))) API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the current value of this: lens aperture.
extern const float AVCaptureLensApertureCurrent __attribute__((swift_name("AVCaptureDevice.currentLensAperture"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the current value of the exposure's duration.
extern const CMTime AVCaptureExposureDurationCurrent API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the current value of this: ISO.
extern const float AVCaptureISOCurrent API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the auto value of this: lens aperture.
extern const float AVCaptureLensApertureAuto __attribute__((swift_name("AVCaptureDevice.autoLensAperture"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the auto value of the exposure's duration.
extern const CMTime AVCaptureExposureDurationAuto __attribute__((swift_name("AVCaptureDevice.autoExposureDuration"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the auto value of this: ISO.
extern const float AVCaptureISOAuto __attribute__((swift_name("AVCaptureDevice.autoISO"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// What a camera takes into account for the exposure.
typedef NSString *AVCaptureDeviceExposureSignal __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Takes this into account: subject motion.
extern const AVCaptureDeviceExposureSignal _Nonnull AVCaptureDeviceExposureSignalSubjectMotion API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Takes this into account: group photo.
extern const AVCaptureDeviceExposureSignal _Nonnull AVCaptureDeviceExposureSignalGroupPhoto API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Takes this into account: document.
extern const AVCaptureDeviceExposureSignal _Nonnull AVCaptureDeviceExposureSignalDocument API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Takes this into account: starburst.
extern const AVCaptureDeviceExposureSignal _Nonnull AVCaptureDeviceExposureSignalStarburst API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Takes this into account: flicker.
extern const AVCaptureDeviceExposureSignal _Nonnull AVCaptureDeviceExposureSignalFlicker API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos, watchos);
enum __attribute__((enum_extensibility(open))) AVCaptureVideoOrientation : NSInteger;
typedef enum AVCaptureVideoOrientation AVCaptureVideoOrientation;

/// Which way is up.
enum API_AVAILABLE(ios(4.0)) API_DEPRECATED("No longer supported.", macos(10.7, 14.0), macCatalyst(14.0, 17.0)) API_UNAVAILABLE(tvos, visionos, watchos) AVCaptureVideoOrientation : NSInteger {
    /// Upright, with the button below.
    AVCaptureVideoOrientationPortrait = 1,
    /// Upright, with the button above.
    AVCaptureVideoOrientationPortraitUpsideDown = 2,
    /// On its side, with the button on the right.
    AVCaptureVideoOrientationLandscapeRight = 3,
    /// On its side, with the button on the left.
    AVCaptureVideoOrientationLandscapeLeft = 4
};
@class AVCaptureDeviceFormat;
@class AVCaptureDeviceInputSource;
@class AVCaptureSystemPressureState;
@class AVCaptureDeviceInternal;
@class AVZoomRange;

/// A camera or a microphone. There are none here, so only what the class itself answers does something.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDevice : NSObject {
@private
    AVCaptureDeviceInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// All devices. Empty here.
+ (nonnull NSArray<AVCaptureDevice *> *)devices API_DEPRECATED("No longer supported.", ios(4.0, 10.0), macos(10.7, 10.15)) API_UNAVAILABLE(visionos, tvos);
/// The devices for a type of media. Empty here.
+ (nonnull NSArray<AVCaptureDevice *> *)devicesWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", ios(4.0, 10.0), macos(10.7, 10.15)) API_UNAVAILABLE(visionos, tvos);
/// The usual device for a type of media. Nil here.
+ (nullable AVCaptureDevice *)defaultDeviceWithMediaType:(nonnull AVMediaType)mediaType API_AVAILABLE(visionos(2.1));
/// The device with an identifier. Nil here.
+ (nullable AVCaptureDevice *)deviceWithUniqueID:(nonnull NSString *)deviceUniqueID API_AVAILABLE(visionos(2.1));
@property (readonly, nonatomic) NSString * _Nonnull uniqueID;
@property (readonly, nonatomic, nonnull) NSString *modelID API_AVAILABLE(visionos(2.1));
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@property (readonly, nonatomic, nonnull) NSString *manufacturer API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(10.9), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) int32_t transportType API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
- (BOOL)hasMediaType:(nonnull AVMediaType)mediaType;
- (BOOL)lockForConfiguration:(NSError * _Nullable * _Nullable)outError;
- (void)unlockForConfiguration;
- (BOOL)supportsAVCaptureSessionPreset:(nonnull AVCaptureSessionPreset)preset API_UNAVAILABLE(visionos);
@property (readonly, getter=isConnected, nonatomic) BOOL connected API_AVAILABLE(visionos(2.1));
@property (readonly, getter=isInUseByAnotherApplication, nonatomic) BOOL inUseByAnotherApplication API_AVAILABLE(macCatalyst(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, getter=isSuspended, nonatomic) BOOL suspended API_AVAILABLE(ios(14.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSArray<AVCaptureDevice *> * _Nonnull linkedDevices API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (readonly, nonatomic) NSArray<AVCaptureDeviceFormat *> * _Nonnull formats API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
@property (retain, nonatomic) AVCaptureDeviceFormat * _Nonnull activeFormat API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
@property (nonatomic) CMTime activeVideoMinFrameDuration API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
@property (nonatomic) CMTime activeVideoMaxFrameDuration API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.9), tvos(17.0), visionos(1.0));
@property (readonly, getter=isVideoFrameDurationLocked, nonatomic) BOOL videoFrameDurationLocked API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CMTime minSupportedLockedVideoFrameDuration API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isFollowingExternalSyncDevice, nonatomic) BOOL followingExternalSyncDevice API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CMTime minSupportedExternalSyncFrameDuration API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isAdjustingSignalCompensationDelayWhileRunningSupported, nonatomic) BOOL adjustingSignalCompensationDelayWhileRunningSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isAutoVideoFrameRateEnabled, nonatomic) BOOL autoVideoFrameRateEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) NSArray<AVCaptureDeviceInputSource *> * _Nonnull inputSources API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (retain, nonatomic, nullable) AVCaptureDeviceInputSource *activeInputSource API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureDevicePosition : NSInteger;
typedef enum AVCaptureDevicePosition AVCaptureDevicePosition;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVCaptureDevicePosition : NSInteger {
    AVCaptureDevicePositionUnspecified = 0,
    AVCaptureDevicePositionBack = 1,
    AVCaptureDevicePositionFront = 2
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDevice(AVCaptureDevicePosition)
@property (readonly, nonatomic) AVCaptureDevicePosition position;
@end

/// A kind of device.
typedef NSString *AVCaptureDeviceType __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
/// A device of this kind: external.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeExternal API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
/// A device of this kind: microphone.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeMicrophone API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// A device of this kind: built in wide angle camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInWideAngleCamera API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos);
/// A device of this kind: built in telephoto camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInTelephotoCamera API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in ultra wide camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInUltraWideCamera API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in outer ultra wide camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInOuterUltraWideCamera API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// A device of this kind: built in inner ultra wide camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInInnerUltraWideCamera API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// A device of this kind: built in dual camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInDualCamera API_AVAILABLE(ios(10.2), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in dual wide camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInDualWideCamera API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in triple camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInTripleCamera API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in true depth camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInTrueDepthCamera API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: built in li DAR depth camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInLiDARDepthCamera API_AVAILABLE(ios(15.4), macCatalyst(15.4), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// A device of this kind: continuity camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeContinuityCamera API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// A device of this kind: desk view camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeDeskViewCamera API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, visionos, watchos);
/// A device of this kind: external unknown.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeExternalUnknown API_DEPRECATED("No longer supported.", macos(10.15, 14.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, visionos, watchos);
/// A device of this kind: built in duo camera.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInDuoCamera API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(macos, visionos, tvos, watchos);
/// A device of this kind: built in microphone.
extern const AVCaptureDeviceType _Nonnull AVCaptureDeviceTypeBuiltInMicrophone API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(10.0, 17.0), macCatalyst(14.0, 17.0)) API_UNAVAILABLE(tvos, visionos, watchos);

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceType)
@property (readonly, nonatomic) AVCaptureDeviceType _Nonnull deviceType API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0), visionos(2.1));
@end

/// Finding the usual device.
API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos)
@interface AVCaptureDevice(AVCaptureDefaultDevice)
/// The usual device of a type. Nil here.
+ (nullable AVCaptureDevice *)defaultDeviceWithDeviceType:(nonnull AVCaptureDeviceType)deviceType mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0), visionos(2.1));
@end

/// The camera that people like best.
API_AVAILABLE(ios(17.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDevicePreferredCamera)
/// The one a person chose. Nil here.
@property (readwrite, class, nullable) AVCaptureDevice *userPreferredCamera API_AVAILABLE(ios(17.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// The one the system suggests. Nil here.
@property (readonly, class, nullable) AVCaptureDevice *systemPreferredCamera API_AVAILABLE(ios(17.0), macCatalyst(16.0), macos(13.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceSystemPressure)
@property (readonly, nonatomic, nonnull) AVCaptureSystemPressureState *systemPressureState API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCapturePrimaryConstituentDeviceSwitchingBehavior : NSInteger;
typedef enum AVCapturePrimaryConstituentDeviceSwitchingBehavior AVCapturePrimaryConstituentDeviceSwitchingBehavior;

enum __attribute__((swift_name("AVCaptureDevice.PrimaryConstituentDeviceSwitchingBehavior"))) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCapturePrimaryConstituentDeviceSwitchingBehavior : NSInteger {
    AVCapturePrimaryConstituentDeviceSwitchingBehaviorUnsupported = 0,
    AVCapturePrimaryConstituentDeviceSwitchingBehaviorAuto = 1,
    AVCapturePrimaryConstituentDeviceSwitchingBehaviorRestricted = 2,
    AVCapturePrimaryConstituentDeviceSwitchingBehaviorLocked = 3
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions : NSUInteger;
typedef enum AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions;

enum __attribute__((swift_name("AVCaptureDevice.PrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions"))) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions : NSUInteger {
    AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditionNone = 0,
    AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditionVideoZoomChanged = 1 << 0,
    AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditionFocusModeChanged = 1 << 1,
    AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditionExposureModeChanged = 1 << 2
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceVirtual)
@property (readonly, getter=isVirtualDevice, nonatomic) BOOL virtualDevice API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureDevice *> *constituentDevices API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *virtualDeviceSwitchOverVideoZoomFactors API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isPrimaryConstituentDeviceSwitchingBehaviorLockedWithDeviceSupported, nonatomic) BOOL primaryConstituentDeviceSwitchingBehaviorLockedWithDeviceSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
- (void)setPrimaryConstituentDeviceSwitchingBehaviorLockedWithDevice:(nonnull AVCaptureDevice *)device API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
- (void)setPrimaryConstituentDeviceSwitchingBehavior:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceSwitchingBehavior primaryConstituentDeviceSwitchingBehavior API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions primaryConstituentDeviceRestrictedSwitchingBehaviorConditions API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceSwitchingBehavior activePrimaryConstituentDeviceSwitchingBehavior API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions activePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVCaptureDevice *activePrimaryConstituentDevice API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureDevice *> *supportedFallbackPrimaryConstituentDevices API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic, nonnull) NSArray<AVCaptureDevice *> *fallbackPrimaryConstituentDevices API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureFlashMode : NSInteger;
typedef enum AVCaptureFlashMode AVCaptureFlashMode;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureFlashMode : NSInteger {
    AVCaptureFlashModeOff = 0,
    AVCaptureFlashModeOn = 1,
    AVCaptureFlashModeAuto = 2
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceFlash)
@property (readonly, nonatomic) BOOL hasFlash;
@property (readonly, getter=isFlashAvailable, nonatomic) BOOL flashAvailable API_AVAILABLE(ios(5.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isFlashActive, nonatomic) BOOL flashActive API_DEPRECATED("No longer supported.", ios(5.0, 10.0)) API_UNAVAILABLE(macos, tvos, visionos);
- (BOOL)isFlashModeSupported:(AVCaptureFlashMode)flashMode API_DEPRECATED("No longer supported.", ios(4.0, 10.0)) API_UNAVAILABLE(visionos, tvos);
@property (nonatomic) AVCaptureFlashMode flashMode API_DEPRECATED("No longer supported.", ios(4.0, 10.0)) API_UNAVAILABLE(tvos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureTorchMode : NSInteger;
typedef enum AVCaptureTorchMode AVCaptureTorchMode;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureTorchMode : NSInteger {
    AVCaptureTorchModeOff = 0,
    AVCaptureTorchModeOn = 1,
    AVCaptureTorchModeAuto = 2
};
/// Stands for the brightest light that is possible now.
extern const float AVCaptureMaxAvailableTorchLevel API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceTorch)
@property (readonly, nonatomic) BOOL hasTorch;
@property (readonly, getter=isTorchAvailable, nonatomic) BOOL torchAvailable API_AVAILABLE(ios(5.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isTorchActive, nonatomic) BOOL torchActive API_AVAILABLE(ios(6.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) float torchLevel API_AVAILABLE(ios(5.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
- (BOOL)isTorchModeSupported:(AVCaptureTorchMode)torchMode;
@property (nonatomic) AVCaptureTorchMode torchMode;
- (BOOL)setTorchModeOnWithLevel:(float)torchLevel error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureFocusMode : NSInteger;
typedef enum AVCaptureFocusMode AVCaptureFocusMode;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureFocusMode : NSInteger {
    AVCaptureFocusModeLocked = 0,
    AVCaptureFocusModeAutoFocus = 1,
    AVCaptureFocusModeContinuousAutoFocus = 2
};
enum __attribute__((enum_extensibility(open))) AVCaptureAutoFocusRangeRestriction : NSInteger;
typedef enum AVCaptureAutoFocusRangeRestriction AVCaptureAutoFocusRangeRestriction;

enum API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos) AVCaptureAutoFocusRangeRestriction : NSInteger {
    AVCaptureAutoFocusRangeRestrictionNone = 0,
    AVCaptureAutoFocusRangeRestrictionNear = 1,
    AVCaptureAutoFocusRangeRestrictionFar = 2
};
/// Stands for the current value of this: lens position.
extern const float AVCaptureLensPositionCurrent API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
enum __attribute__((enum_extensibility(open))) AVCaptureCinematicVideoFocusMode : NSInteger;
typedef enum AVCaptureCinematicVideoFocusMode AVCaptureCinematicVideoFocusMode;

enum __attribute__((swift_name("AVCaptureDevice.CinematicVideoFocusMode"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureCinematicVideoFocusMode : NSInteger {
    AVCaptureCinematicVideoFocusModeNone = 0,
    AVCaptureCinematicVideoFocusModeStrong = 1,
    AVCaptureCinematicVideoFocusModeWeak = 2
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceFocus)
- (BOOL)isFocusModeSupported:(AVCaptureFocusMode)focusMode;
@property (readonly, getter=isLockingFocusWithCustomLensPositionSupported, nonatomic) BOOL lockingFocusWithCustomLensPositionSupported API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) AVCaptureFocusMode focusMode;
@property (readonly, getter=isFocusPointOfInterestSupported, nonatomic) BOOL focusPointOfInterestSupported;
@property (nonatomic) CGPoint focusPointOfInterest;
@property (readonly, getter=isFocusRectOfInterestSupported, nonatomic) BOOL focusRectOfInterestSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGSize minFocusRectOfInterestSize API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) CGRect focusRectOfInterest API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (CGRect)defaultRectForFocusPointOfInterest:(CGPoint)pointOfInterest API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, getter=isAdjustingFocus, nonatomic) BOOL adjustingFocus;
@property (readonly, getter=isAutoFocusRangeRestrictionSupported, nonatomic) BOOL autoFocusRangeRestrictionSupported API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) AVCaptureAutoFocusRangeRestriction autoFocusRangeRestriction API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isSmoothAutoFocusSupported, nonatomic) BOOL smoothAutoFocusSupported API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isSmoothAutoFocusEnabled, nonatomic) BOOL smoothAutoFocusEnabled API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL automaticallyAdjustsFaceDrivenAutoFocusEnabled API_AVAILABLE(ios(15.4), macCatalyst(15.4), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isFaceDrivenAutoFocusEnabled, nonatomic) BOOL faceDrivenAutoFocusEnabled API_AVAILABLE(ios(15.4), macCatalyst(15.4), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) float lensPosition API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setFocusModeLockedWithLensPosition:(float)lensPosition completionHandler:(nullable void (^)(CMTime))handler API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) NSInteger minimumFocusDistance API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
- (void)setCinematicVideoTrackingFocusWithDetectedObjectID:(NSInteger)detectedObjectID focusMode:(AVCaptureCinematicVideoFocusMode)focusMode __attribute__((swift_name("setCinematicVideoTrackingFocus(detectedObjectID:focusMode:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
- (void)setCinematicVideoTrackingFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode __attribute__((swift_name("setCinematicVideoTrackingFocus(at:focusMode:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
- (void)setCinematicVideoFixedFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode __attribute__((swift_name("setCinematicVideoFixedFocus(at:focusMode:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureExposureMode : NSInteger;
typedef enum AVCaptureExposureMode AVCaptureExposureMode;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureExposureMode : NSInteger {
    AVCaptureExposureModeLocked = 0,
    AVCaptureExposureModeAutoExpose = 1,
    AVCaptureExposureModeContinuousAutoExposure = 2,
    AVCaptureExposureModeCustom API_AVAILABLE(macos(10.15), ios(8.0), macCatalyst(14.0)) API_UNAVAILABLE(visionos) = 3
};
/// Stands for the current value of the exposure's target bias.
extern const float AVCaptureExposureTargetBiasCurrent API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceExposure)
- (BOOL)isExposureModeSupported:(AVCaptureExposureMode)exposureMode;
@property (nonatomic) AVCaptureExposureMode exposureMode;
@property (readonly, getter=isExposurePointOfInterestSupported, nonatomic) BOOL exposurePointOfInterestSupported;
@property (nonatomic) CGPoint exposurePointOfInterest;
@property (readonly, getter=isExposureRectOfInterestSupported, nonatomic) BOOL exposureRectOfInterestSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGSize minExposureRectOfInterestSize API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) CGRect exposureRectOfInterest API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (CGRect)defaultRectForExposurePointOfInterest:(CGPoint)pointOfInterest API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@property (nonatomic) BOOL automaticallyAdjustsFaceDrivenAutoExposureEnabled API_AVAILABLE(ios(15.4), macCatalyst(15.4), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isFaceDrivenAutoExposureEnabled, nonatomic) BOOL faceDrivenAutoExposureEnabled API_AVAILABLE(ios(15.4), macCatalyst(15.4), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) CMTime activeMaxExposureDuration API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isAdjustingExposure, nonatomic) BOOL adjustingExposure;
@property (readonly, nonatomic) float lensAperture API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CMTime exposureDuration API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float ISO API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) float autoExposureLensApertureRateLimit API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (void)setExposureModeCustomWithDuration:(CMTime)duration ISO:(float)ISO completionHandler:(nullable void (^)(CMTime))handler API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setExposureModeCustomWithLensAperture:(float)lensAperture duration:(CMTime)duration ISO:(float)ISO completionHandler:(nullable void (^)(CMTime))handler __attribute__((swift_name("setExposureModeCustom(lensAperture:duration:iso:completionHandler:)"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) BOOL automaticallyAdjustsLensAperture API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) BOOL automaticallyAdjustsExposureDuration API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) BOOL automaticallyAdjustsISO API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float exposureTargetOffset API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float exposureTargetBias API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float minExposureTargetBias API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float maxExposureTargetBias API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setExposureTargetBias:(float)bias completionHandler:(nullable void (^)(CMTime))handler API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nonnull) NSSet<AVCaptureDeviceExposureSignal> *activeExposureSignals API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic, nonnull) NSSet<AVCaptureDeviceExposureSignal> *enabledExposureSignals API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic, nonnull) NSSet<AVCaptureDeviceExposureSignal> *supportedExposureSignals API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) BOOL automaticallyEnablesExposureSignals API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceToneMapping)
@property (getter=isGlobalToneMappingEnabled, nonatomic) BOOL globalToneMappingEnabled API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureWhiteBalanceMode : NSInteger;
typedef enum AVCaptureWhiteBalanceMode AVCaptureWhiteBalanceMode;

enum API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureWhiteBalanceMode : NSInteger {
    AVCaptureWhiteBalanceModeLocked = 0,
    AVCaptureWhiteBalanceModeAutoWhiteBalance = 1,
    AVCaptureWhiteBalanceModeContinuousAutoWhiteBalance = 2
};

typedef struct {
    float redGain;
    float greenGain;
    float blueGain;
} AVCaptureWhiteBalanceGains API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);

typedef struct {
    float x;
    float y;
} AVCaptureWhiteBalanceChromaticityValues API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);

typedef struct {
    float temperature;
    float tint;
} AVCaptureWhiteBalanceTemperatureAndTintValues API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// The colour of this light: tungsten.
extern const AVCaptureWhiteBalanceTemperatureAndTintValues AVCaptureWhiteBalanceTemperatureAndTintValuesTungsten __attribute__((swift_name("AVCaptureWhiteBalanceTemperatureAndTintValues.tungsten"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// The colour of this light: fluorescent.
extern const AVCaptureWhiteBalanceTemperatureAndTintValues AVCaptureWhiteBalanceTemperatureAndTintValuesFluorescent __attribute__((swift_name("AVCaptureWhiteBalanceTemperatureAndTintValues.fluorescent"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// The colour of this light: daylight.
extern const AVCaptureWhiteBalanceTemperatureAndTintValues AVCaptureWhiteBalanceTemperatureAndTintValuesDaylight __attribute__((swift_name("AVCaptureWhiteBalanceTemperatureAndTintValues.daylight"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// The colour of this light: cloudy.
extern const AVCaptureWhiteBalanceTemperatureAndTintValues AVCaptureWhiteBalanceTemperatureAndTintValuesCloudy __attribute__((swift_name("AVCaptureWhiteBalanceTemperatureAndTintValues.cloudy"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// The colour of this light: shadow.
extern const AVCaptureWhiteBalanceTemperatureAndTintValues AVCaptureWhiteBalanceTemperatureAndTintValuesShadow __attribute__((swift_name("AVCaptureWhiteBalanceTemperatureAndTintValues.shadow"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// Stands for the current value of this: white balance gains.
extern const AVCaptureWhiteBalanceGains AVCaptureWhiteBalanceGainsCurrent API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceWhiteBalance)
- (BOOL)isWhiteBalanceModeSupported:(AVCaptureWhiteBalanceMode)whiteBalanceMode;
@property (readonly, getter=isLockingWhiteBalanceWithCustomDeviceGainsSupported, nonatomic) BOOL lockingWhiteBalanceWithCustomDeviceGainsSupported API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) AVCaptureWhiteBalanceMode whiteBalanceMode;
@property (readonly, getter=isAdjustingWhiteBalance, nonatomic) BOOL adjustingWhiteBalance;
@property (readonly, nonatomic) AVCaptureWhiteBalanceGains deviceWhiteBalanceGains API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) AVCaptureWhiteBalanceGains grayWorldDeviceWhiteBalanceGains API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float maxWhiteBalanceGain API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setWhiteBalanceModeLockedWithDeviceWhiteBalanceTemperatureAndTintValues:(AVCaptureWhiteBalanceTemperatureAndTintValues)whiteBalanceTemperatureAndTintValues completionHandler:(nullable void (^)(CMTime))handler __attribute__((swift_name("setWhiteBalanceModeLocked(whiteBalanceTemperatureAndTintValues:handler:)"))) API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos, watchos);
- (void)setWhiteBalanceModeLockedWithDeviceWhiteBalanceGains:(AVCaptureWhiteBalanceGains)whiteBalanceGains completionHandler:(nullable void (^)(CMTime))handler API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (AVCaptureWhiteBalanceChromaticityValues)chromaticityValuesForDeviceWhiteBalanceGains:(AVCaptureWhiteBalanceGains)whiteBalanceGains API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (AVCaptureWhiteBalanceGains)deviceWhiteBalanceGainsForChromaticityValues:(AVCaptureWhiteBalanceChromaticityValues)chromaticityValues API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (AVCaptureWhiteBalanceTemperatureAndTintValues)temperatureAndTintValuesForDeviceWhiteBalanceGains:(AVCaptureWhiteBalanceGains)whiteBalanceGains API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (AVCaptureWhiteBalanceGains)deviceWhiteBalanceGainsForTemperatureAndTintValues:(AVCaptureWhiteBalanceTemperatureAndTintValues)tempAndTintValues API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceSubjectAreaChangeMonitoring)
@property (getter=isSubjectAreaChangeMonitoringEnabled, nonatomic) BOOL subjectAreaChangeMonitoringEnabled API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceLowLightBoost)
@property (readonly, getter=isLowLightBoostSupported, nonatomic) BOOL lowLightBoostSupported API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isLowLightBoostEnabled, nonatomic) BOOL lowLightBoostEnabled API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) BOOL automaticallyEnablesLowLightBoostWhenAvailable API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceVideoZoom)
@property (nonatomic) CGFloat videoZoomFactor API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)rampToVideoZoomFactor:(CGFloat)factor withRate:(float)rate API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isRampingVideoZoom, nonatomic) BOOL rampingVideoZoom API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)cancelVideoZoomRamp API_AVAILABLE(ios(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, atomic) CGFloat dualCameraSwitchOverVideoZoomFactor API_DEPRECATED("No longer supported.", ios(11.0, 13.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nonatomic) CGFloat displayVideoZoomFactorMultiplier API_AVAILABLE(ios(18.0), macCatalyst(14.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVAuthorizationStatus : NSInteger;
typedef enum AVAuthorizationStatus AVAuthorizationStatus;

/// Whether the program may use devices.
enum API_AVAILABLE(macos(10.14), ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVAuthorizationStatus : NSInteger {
    /// Nobody was asked yet.
    AVAuthorizationStatusNotDetermined = 0,
    /// It may not, and the person can't change that.
    AVAuthorizationStatusRestricted = 1,
    /// A person refused.
    AVAuthorizationStatusDenied = 2,
    /// It may.
    AVAuthorizationStatusAuthorized = 3
};

/// Whether the program may record.
API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDevice(AVCaptureDeviceAuthorization)
/// Whether it may use devices for sound or pictures. Always here. Other types throw.
+ (AVAuthorizationStatus)authorizationStatusForMediaType:(nonnull AVMediaType)mediaType API_AVAILABLE(macos(10.14), ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
/// Asks a person, and calls back with the answer.
+ (void)requestAccessForMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(BOOL))handler API_AVAILABLE(macos(10.14), ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
@end

/// How fast a tape runs, where 1 is as it was recorded.
typedef float AVCaptureDeviceTransportControlsSpeed API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
enum __attribute__((enum_extensibility(open))) AVCaptureDeviceTransportControlsPlaybackMode : NSInteger;
typedef enum AVCaptureDeviceTransportControlsPlaybackMode AVCaptureDeviceTransportControlsPlaybackMode;

enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos) AVCaptureDeviceTransportControlsPlaybackMode : NSInteger {
    AVCaptureDeviceTransportControlsNotPlayingMode = 0,
    AVCaptureDeviceTransportControlsPlayingMode = 1
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceTransportControls)
@property (readonly, nonatomic) BOOL transportControlsSupported API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (readonly, nonatomic) AVCaptureDeviceTransportControlsPlaybackMode transportControlsPlaybackMode API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (readonly, nonatomic) AVCaptureDeviceTransportControlsSpeed transportControlsSpeed API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
- (void)setTransportControlsPlaybackMode:(AVCaptureDeviceTransportControlsPlaybackMode)mode speed:(AVCaptureDeviceTransportControlsSpeed)speed API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceHighDynamicRangeSupport)
@property (nonatomic) BOOL automaticallyAdjustsVideoHDREnabled API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isVideoHDREnabled, nonatomic) BOOL videoHDREnabled API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureColorSpace : NSInteger;
typedef enum AVCaptureColorSpace AVCaptureColorSpace;

enum API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureColorSpace : NSInteger {
    AVCaptureColorSpace_sRGB = 0,
    AVCaptureColorSpace_P3_D65 = 1,
    AVCaptureColorSpace_HLG_BT2020 API_AVAILABLE(ios(14.1), macCatalyst(14.1), tvos(17.0)) API_UNAVAILABLE(macos, visionos) = 2,
    AVCaptureColorSpace_AppleLog API_AVAILABLE(ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos) = 3,
    AVCaptureColorSpace_AppleLog2 API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(macos, visionos) = 4
};

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceColorSpaceSupport)
@property (nonatomic) AVCaptureColorSpace activeColorSpace API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceDepthSupport)
@property (retain, nonatomic, nullable) AVCaptureDeviceFormat *activeDepthDataFormat API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (nonatomic) CMTime activeDepthDataMinFrameDuration API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CGFloat minAvailableVideoZoomFactor API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CGFloat maxAvailableVideoZoomFactor API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceGeometricDistortionCorrection)
@property (readonly, getter=isGeometricDistortionCorrectionSupported, nonatomic) BOOL geometricDistortionCorrectionSupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (getter=isGeometricDistortionCorrectionEnabled, nonatomic) BOOL geometricDistortionCorrectionEnabled API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceCalibration)
+ (nullable NSData *)extrinsicMatrixFromDevice:(nonnull AVCaptureDevice *)fromDevice toDevice:(nonnull AVCaptureDevice *)toDevice API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureCenterStageControlMode : NSInteger;
typedef enum AVCaptureCenterStageControlMode AVCaptureCenterStageControlMode;

/// Who decides whether people are kept in the middle.
enum API_AVAILABLE(macos(12.3), ios(14.5), macCatalyst(14.5), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureCenterStageControlMode : NSInteger {
    /// The person.
    AVCaptureCenterStageControlModeUser = 0,
    /// The program.
    AVCaptureCenterStageControlModeApp = 1,
    /// Both.
    AVCaptureCenterStageControlModeCooperative = 2
};

/// Keeping people in the middle of the picture.
API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceCenterStage)
/// Who decides about it.
@property (class) AVCaptureCenterStageControlMode centerStageControlMode API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it is on. Never here.
@property (getter=isCenterStageEnabled, class) BOOL centerStageEnabled API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCenterStageActive, nonatomic) BOOL centerStageActive API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCenterStageRectOfInterestSupported, nonatomic) BOOL centerStageRectOfInterestSupported API_UNAVAILABLE(ios, macCatalyst, macos, tvos, watchos);
@property (nonatomic) CGRect centerStageRectOfInterest API_AVAILABLE(ios(16.4), macCatalyst(16.4), macos(13.3)) API_UNAVAILABLE(tvos, watchos);
@end

/// A blurred background.
API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDevicePortraitEffect)
/// Whether it is on. Never here.
@property (readonly, getter=isPortraitEffectEnabled, class) BOOL portraitEffectEnabled API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isPortraitEffectActive, nonatomic) BOOL portraitEffectActive API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Pictures of balloons and the like.
API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceReactionEffects)
/// Whether they are on. Never here.
@property (readonly, class) BOOL reactionEffectsEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether gestures start them. Never here.
@property (readonly, class) BOOL reactionEffectGesturesEnabled API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) BOOL canPerformReactionEffects API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nonnull) NSSet<AVCaptureReactionType> *availableReactionTypes API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
- (void)performEffectForReaction:(nonnull AVCaptureReactionType)reactionType __attribute__((swift_name("performEffect(for:)"))) API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureReactionEffectState *> *reactionEffectsInProgress API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Another background.
API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceBackgroundReplacement)
/// Whether it is on. Never here.
@property (readonly, getter=isBackgroundReplacementEnabled, class) BOOL backgroundReplacementEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isBackgroundReplacementActive, nonatomic) BOOL backgroundReplacementActive API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceContinuityCamera)
@property (readonly, getter=isContinuityCamera, nonatomic) BOOL continuityCamera API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceDeskViewCamera)
@property (readonly, nonatomic, nullable) AVCaptureDevice *companionDeskViewCamera API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureMicrophoneMode : NSInteger;
typedef enum AVCaptureMicrophoneMode AVCaptureMicrophoneMode;

/// What a microphone hears.
enum __attribute__((swift_name("AVCaptureDevice.MicrophoneMode"))) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureMicrophoneMode : NSInteger {
    /// Voices, a little cleaned.
    AVCaptureMicrophoneModeStandard = 0,
    /// Everything.
    AVCaptureMicrophoneModeWideSpectrum = 1,
    /// Only the voice.
    AVCaptureMicrophoneModeVoiceIsolation = 2
};

/// What the microphone hears.
API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureMicrophoneMode)
/// What a person chose.
@property (readonly, class) AVCaptureMicrophoneMode preferredMicrophoneMode API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// What holds now.
@property (readonly, class) AVCaptureMicrophoneMode activeMicrophoneMode API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureSystemUserInterface : NSInteger;
typedef enum AVCaptureSystemUserInterface AVCaptureSystemUserInterface;

enum __attribute__((swift_name("AVCaptureDevice.SystemUserInterface"))) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureSystemUserInterface : NSInteger {
    AVCaptureSystemUserInterfaceVideoEffects = 1,
    AVCaptureSystemUserInterfaceMicrophoneModes = 2
};

/// The system's own controls.
API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureSystemUserInterface)
/// Shows them. There are none here.
+ (void)showSystemUserInterface:(AVCaptureSystemUserInterface)systemUserInterface __attribute__((swift_name("showSystemUserInterface(_:)"))) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
@end

/// Why pictures for two eyes would be unpleasant.
typedef NSString *AVSpatialCaptureDiscomfortReason __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
/// Unpleasant for this reason: not enough light.
extern const AVSpatialCaptureDiscomfortReason _Nonnull AVSpatialCaptureDiscomfortReasonNotEnoughLight API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
/// Unpleasant for this reason: subject too close.
extern const AVSpatialCaptureDiscomfortReason _Nonnull AVSpatialCaptureDiscomfortReasonSubjectTooClose API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);

@interface AVCaptureDevice(AVCaptureDeviceSpatialCapture)
@property (readonly, nonatomic, nonnull) NSSet<AVSpatialCaptureDiscomfortReason> *spatialCaptureDiscomfortReasons API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// What is wrong with a scene.
typedef NSString *AVCaptureSceneMonitoringStatus __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
/// Wrong for this reason: not enough light.
extern const AVCaptureSceneMonitoringStatus _Nonnull AVCaptureSceneMonitoringStatusNotEnoughLight API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceCinematicVideoCapture)
@property (readonly, nonatomic) NSSet<AVCaptureSceneMonitoringStatus> * _Nonnull cinematicVideoCaptureSceneMonitoringStatuses;
@end

/// A shape of pictures.
typedef NSString *AVCaptureAspectRatio __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AVCaptureDevice.AspectRatio"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// 1 to 1.
extern const AVCaptureAspectRatio _Nonnull AVCaptureAspectRatio1x1 API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// 16 to 9.
extern const AVCaptureAspectRatio _Nonnull AVCaptureAspectRatio16x9 API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// 9 to 16.
extern const AVCaptureAspectRatio _Nonnull AVCaptureAspectRatio9x16 API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// 4 to 3.
extern const AVCaptureAspectRatio _Nonnull AVCaptureAspectRatio4x3 API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
/// 3 to 4.
extern const AVCaptureAspectRatio _Nonnull AVCaptureAspectRatio3x4 API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface AVCaptureDevice(DynamicAspectRatio)
@property (readonly, nullable) AVCaptureAspectRatio dynamicAspectRatio;
@property (readonly) CMVideoDimensions dynamicDimensions;
- (void)setDynamicAspectRatio:(nonnull AVCaptureAspectRatio)dynamicAspectRatio completionHandler:(nullable void (^)(CMTime, NSError * _Nullable))handler;
@end

@class AVCaptureSmartFramingMonitor;

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceSmartFraming)
@property (readonly, nonatomic, nullable) AVCaptureSmartFramingMonitor *smartFramingMonitor;
@end

@class AVCaptureFraming;

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos)
@interface AVCaptureSmartFramingMonitor : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSArray<AVCaptureFraming *> * _Nonnull supportedFramings;
@property (copy, nonatomic) NSArray<AVCaptureFraming *> * _Nonnull enabledFramings;
@property (readonly, nonatomic, nullable) AVCaptureFraming *recommendedFraming;
- (BOOL)startMonitoringWithError:(NSError * _Nullable * _Nullable)outError;
- (void)stopMonitoring;
@property (readonly, getter=isMonitoring, nonatomic) BOOL monitoring;
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos)
@interface AVCaptureFraming : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, atomic) AVCaptureAspectRatio _Nonnull aspectRatio;
@property (readonly, atomic) float zoomFactor;
@end

@interface AVCaptureDevice(AVCaptureDeviceNominalFocalLengthIn35mmFilm)
@property (readonly, nonatomic) float nominalFocalLengthIn35mmFilm API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@end

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceContinuousAutoFocusTracking)
@property (getter=isContinuousAutoFocusTrackingEnabled, nonatomic) BOOL continuousAutoFocusTrackingEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) float continuousAutoFocusTrackingLensPositionBias API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isContinuousAutoFocusTrackingSubjectAcquired, nonatomic) BOOL continuousAutoFocusTrackingSubjectAcquired API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Looks for devices.
API_AVAILABLE(macos(10.15), ios(10.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(watchos)
@interface AVCaptureDeviceDiscoverySession : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for some kinds of devices.
+ (nonnull instancetype)discoverySessionWithDeviceTypes:(nonnull NSArray<AVCaptureDeviceType> *)deviceTypes mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position;
/// The devices it found. Empty here.
@property (readonly, nonatomic) NSArray<AVCaptureDevice *> * _Nonnull devices;
@property (readonly, nonatomic, nonnull) NSArray<NSSet<AVCaptureDevice *> *> *supportedMultiCamDeviceSets API_AVAILABLE(ios(13.0), visionos(2.1)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) __attribute__((swift_name("AVCaptureDevice.RotationCoordinator")))
@interface AVCaptureDeviceRotationCoordinator : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device previewLayer:(nullable CALayer *)previewLayer;
@property (readonly, nonatomic, weak, nullable) AVCaptureDevice *device;
@property (readonly, nonatomic, weak, nullable) CALayer *previewLayer;
@property (readonly, nonatomic) CGFloat videoRotationAngleForHorizonLevelPreview;
@property (readonly, nonatomic) CGFloat videoRotationAngleForHorizonLevelCapture;
- (CGFloat)videoRotationAngleRelativeToDeviceOrientation:(AVCaptureVideoOrientation)deviceOrientation API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos);
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos) __attribute__((swift_private))
@interface AVExposureBiasRange : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) float minExposureBias;
@property (readonly, nonatomic) float maxExposureBias;
- (BOOL)containsExposureBias:(float)exposureBias;
@end

@class AVFrameRateRangeInternal;

API_AVAILABLE(macos(10.7), ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVFrameRateRange : NSObject {
@private
    AVFrameRateRangeInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) Float64 minFrameRate;
@property (readonly) Float64 maxFrameRate;
@property (readonly) CMTime maxFrameDuration;
@property (readonly) CMTime minFrameDuration;
@end

API_AVAILABLE(macos(14.2), ios(17.2), macCatalyst(17.2), tvos(17.2)) API_UNAVAILABLE(visionos, watchos) __attribute__((swift_private))
@interface AVZoomRange : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CGFloat minZoomFactor;
@property (readonly, nonatomic) CGFloat maxZoomFactor;
- (BOOL)containsZoomFactor:(CGFloat)zoomFactor;
@end

enum __attribute__((enum_extensibility(open))) AVCaptureVideoStabilizationMode : NSInteger;
typedef enum AVCaptureVideoStabilizationMode AVCaptureVideoStabilizationMode;

enum API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos) AVCaptureVideoStabilizationMode : NSInteger {
    AVCaptureVideoStabilizationModeOff = 0,
    AVCaptureVideoStabilizationModeStandard = 1,
    AVCaptureVideoStabilizationModeCinematic = 2,
    AVCaptureVideoStabilizationModeCinematicExtended API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos) = 3,
    AVCaptureVideoStabilizationModePreviewOptimized API_AVAILABLE(ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos) = 4,
    AVCaptureVideoStabilizationModeCinematicExtendedEnhanced API_AVAILABLE(ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(macos, visionos) = 5,
    AVCaptureVideoStabilizationModeLowLatency API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos) = 6,
    AVCaptureVideoStabilizationModeAuto = -1
};
enum __attribute__((enum_extensibility(open))) AVCaptureAutoFocusSystem : NSInteger;
typedef enum AVCaptureAutoFocusSystem AVCaptureAutoFocusSystem;

enum API_AVAILABLE(macos(10.15), ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureAutoFocusSystem : NSInteger {
    AVCaptureAutoFocusSystemNone = 0,
    AVCaptureAutoFocusSystemContrastDetection = 1,
    AVCaptureAutoFocusSystemPhaseDetection = 2
};
@class AVCaptureOutput;
@class AVCaptureDeviceFormatInternal;

API_AVAILABLE(macos(10.7), ios(7.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDeviceFormat : NSObject {
@private
    AVCaptureDeviceFormatInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic) CMFormatDescriptionRef _Nonnull formatDescription;
@property (readonly, nonatomic) NSArray<AVFrameRateRange *> * _Nonnull videoSupportedFrameRateRanges;
@property (readonly, nonatomic) float videoFieldOfView API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isVideoBinned, nonatomic) BOOL videoBinned API_UNAVAILABLE(macos, visionos);
- (BOOL)isVideoStabilizationModeSupported:(AVCaptureVideoStabilizationMode)videoStabilizationMode API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isVideoStabilizationSupported, nonatomic) BOOL videoStabilizationSupported API_DEPRECATED("No longer supported.", ios(7.0, 8.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nonatomic) CGFloat videoMaxZoomFactor API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CGFloat videoZoomFactorUpscaleThreshold API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nullable) AVZoomRange *systemRecommendedVideoZoomRange __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
- (BOOL)supportsExposureModeCustomWithLensAperture:(float)lensAperture duration:(CMTime)duration ISO:(float)ISO __attribute__((swift_name("supportsExposureModeCustom(lensAperture:duration:iso:)"))) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *recommendedLensApertureStops __attribute__((swift_private)) API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) float minLensAperture API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) float maxLensAperture API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) float defaultLensAperture API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) CMTime minExposureDuration API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CMTime maxExposureDuration API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nullable) AVExposureBiasRange *systemRecommendedExposureBiasRange __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) float minISO API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) float maxISO API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, getter=isGlobalToneMappingSupported, nonatomic) BOOL globalToneMappingSupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isVideoHDRSupported, nonatomic) BOOL videoHDRSupported API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) CMVideoDimensions highResolutionStillImageDimensions API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macCatalyst(14.0, 16.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isHighPhotoQualitySupported, nonatomic) BOOL highPhotoQualitySupported API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isHighestPhotoQualitySupported, nonatomic) BOOL highestPhotoQualitySupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) AVCaptureAutoFocusSystem autoFocusSystem API_AVAILABLE(ios(8.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *supportedColorSpaces API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(10.15), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) CGFloat videoMinZoomFactorForDepthDataDelivery API_DEPRECATED("No longer supported.", ios(11.0, 16.0), macCatalyst(14.0, 16.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nonatomic) CGFloat videoMaxZoomFactorForDepthDataDelivery API_DEPRECATED("No longer supported.", ios(11.0, 16.0), macCatalyst(14.0, 16.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *supportedVideoZoomFactorsForDepthDataDelivery __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(16.0, 17.2), macCatalyst(16.0, 17.2), tvos(17.0, 17.2)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<AVZoomRange *> *supportedVideoZoomRangesForDepthDataDelivery __attribute__((swift_private)) API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) BOOL zoomFactorsOutsideOfVideoZoomRangesForDepthDeliverySupported API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) NSArray<AVCaptureDeviceFormat *> * _Nonnull supportedDepthDataFormats API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic) NSArray<Class> * _Nonnull unsupportedCaptureOutputClasses API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSValue *> *supportedMaxPhotoDimensions __attribute__((swift_private)) API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *secondaryNativeResolutionZoomFactors __attribute__((swift_private)) API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isAutoVideoFrameRateSupported, nonatomic) BOOL autoVideoFrameRateSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatDepthDataAdditions)
@property (readonly, getter=isPortraitEffectsMatteStillImageDeliverySupported, nonatomic) BOOL portraitEffectsMatteStillImageDeliverySupported API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatMultiCamAdditions)
@property (readonly, getter=isMultiCamSupported, nonatomic) BOOL multiCamSupported API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0), visionos(2.1)) API_UNAVAILABLE(macos, watchos);
@end

API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatSpatialVideoCapture)
@property (readonly, getter=isSpatialVideoCaptureSupported, nonatomic) BOOL spatialVideoCaptureSupported;
@end

API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatGeometricDistortionCorrection)
@property (readonly, nonatomic) float geometricDistortionCorrectedVideoFieldOfView API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatCenterStage)
@property (readonly, getter=isCenterStageSupported, nonatomic) BOOL centerStageSupported API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGFloat videoMinZoomFactorForCenterStage API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGFloat videoMaxZoomFactorForCenterStage API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForCenterStage API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(12.3), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatPortraitEffect)
@property (readonly, getter=isPortraitEffectSupported, nonatomic) BOOL portraitEffectSupported API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForPortraitEffect API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// A better light on faces.
API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceStudioLight)
/// Whether it is on. Never here.
@property (readonly, getter=isStudioLightEnabled, class) BOOL studioLightEnabled API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isStudioLightActive, nonatomic) BOOL studioLightActive API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatStudioLight)
@property (readonly, getter=isStudioLightSupported, nonatomic) BOOL studioLightSupported API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForStudioLight API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatReactionEffects)
@property (readonly, nonatomic) BOOL reactionEffectsSupported API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForReactionEffectsInProgress API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatBackgroundReplacement)
@property (readonly, getter=isBackgroundReplacementSupported, nonatomic) BOOL backgroundReplacementSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForBackgroundReplacement API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Light from the edges of the display.
API_AVAILABLE(ios(26.2), macCatalyst(26.2), macos(26.2), tvos(26.2)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(AVCaptureDeviceEdgeLight)
/// Whether it is on. Never here.
@property (readonly, getter=isEdgeLightEnabled, class) BOOL edgeLightEnabled API_AVAILABLE(ios(26.2), macCatalyst(26.2), macos(26.2), tvos(26.2)) API_UNAVAILABLE(watchos, visionos);
/// Whether it is used now. Never here.
@property (readonly, getter=isEdgeLightActive, class) BOOL edgeLightActive API_AVAILABLE(ios(26.2), macCatalyst(26.2), macos(26.2), tvos(26.2)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(26.2), macCatalyst(26.2), macos(26.2), tvos(26.2)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatEdgeLight)
@property (readonly, getter=isEdgeLightSupported, nonatomic) BOOL edgeLightSupported API_AVAILABLE(ios(26.2), macCatalyst(26.2), macos(26.2), tvos(26.2)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatCinematicVideoSupport)
@property (readonly, getter=isCinematicVideoCaptureSupported, nonatomic) BOOL cinematicVideoCaptureSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) float defaultSimulatedAperture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) float minSimulatedAperture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) float maxSimulatedAperture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGFloat videoMinZoomFactorForCinematicVideo API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CGFloat videoMaxZoomFactorForCinematicVideo API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVFrameRateRange *videoFrameRateRangeForCinematicVideo API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCinematicVideoMetadataCaptureSupported, nonatomic) BOOL cinematicVideoMetadataCaptureSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface AVCaptureDeviceFormat(DynamicAspectRatio)
@property (readonly, copy) NSArray<AVCaptureAspectRatio> * _Nonnull supportedDynamicAspectRatios;
- (float)videoFieldOfViewForAspectRatio:(nonnull AVCaptureAspectRatio)aspectRatio geometricDistortionCorrected:(BOOL)geometricDistortionCorrected __attribute__((swift_name("videoFieldOfView(for:geometricDistortionCorrected:)")));
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatSmartFraming)
@property (readonly, getter=isSmartFramingSupported, nonatomic) BOOL smartFramingSupported;
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(CameraLensSmudgeDetection)
@property (readonly, getter=isCameraLensSmudgeDetectionSupported, nonatomic) BOOL cameraLensSmudgeDetectionSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureCameraLensSmudgeDetectionStatus : NSInteger;
typedef enum AVCaptureCameraLensSmudgeDetectionStatus AVCaptureCameraLensSmudgeDetectionStatus;

enum API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureCameraLensSmudgeDetectionStatus : NSInteger {
    AVCaptureCameraLensSmudgeDetectionStatusDisabled = 0,
    AVCaptureCameraLensSmudgeDetectionStatusSmudgeNotDetected = 1,
    AVCaptureCameraLensSmudgeDetectionStatusSmudged = 2,
    AVCaptureCameraLensSmudgeDetectionStatusUnknown = 3
};

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDevice(CameraLensSmudgeDetection)
- (void)setCameraLensSmudgeDetectionEnabled:(BOOL)cameraLensSmudgeDetectionEnabled detectionInterval:(CMTime)detectionInterval API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, getter=isCameraLensSmudgeDetectionEnabled, nonatomic) BOOL cameraLensSmudgeDetectionEnabled API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CMTime cameraLensSmudgeDetectionInterval API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVCaptureCameraLensSmudgeDetectionStatus cameraLensSmudgeDetectionStatus API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatContinuousAutoFocusTracking)
@property (readonly, getter=isContinuousAutoFocusTrackingSupported, nonatomic) BOOL continuousAutoFocusTrackingSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDeviceFormat(AVCaptureDeviceFormatLowLightVideoNoiseReduction)
@property (readonly, getter=isLowLightVideoNoiseReductionSupported, nonatomic) BOOL lowLightVideoNoiseReductionSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

@class AVCaptureDeviceInputSourceInternal;

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureDeviceInputSource : NSObject {
@private
    AVCaptureDeviceInputSourceInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull inputSourceID;
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@end

#ifdef __cplusplus
}
#endif
