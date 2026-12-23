#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVCaptureDevice.h>
#import <AVFoundation/AVExternalSyncDevice.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreMedia/CMSync.h>
#import <CoreGraphics/CGDirectDisplay.h>

@class AVCaptureInputPort;
@class AVCaptureInputInternal;
@class AVTimedMetadataGroup;

#ifdef __cplusplus
extern "C" {
#endif

/// Where a session gets media from.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureInput : NSObject {
@private
    AVCaptureInputInternal *_inputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One port for each kind of media. Empty here.
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureInputPort *> *ports API_UNAVAILABLE(visionos);
@end

/// Sent when a port gives another format.
extern const NSNotificationName _Nonnull AVCaptureInputPortFormatDescriptionDidChangeNotification __attribute__((swift_name("AVCaptureInputPort.formatDescriptionDidChangeNotification"))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
@class AVCaptureInputPortInternal;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureInputPort : NSObject {
@private
    AVCaptureInputPortInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVCaptureInput * _Nonnull input;
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic, nullable) CMFormatDescriptionRef formatDescription;
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (readonly, nonatomic, nullable) CMClockRef clock API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.9), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) AVCaptureDeviceType sourceDeviceType API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) AVCaptureDevicePosition sourceDevicePosition API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

@class AVCaptureDevice;
@class AVCaptureDeviceInputInternal;
@class AVCaptureDeviceInput;
enum __attribute__((enum_extensibility(open))) AVCaptureMultichannelAudioMode : NSInteger;
typedef enum AVCaptureMultichannelAudioMode AVCaptureMultichannelAudioMode;

enum API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos) AVCaptureMultichannelAudioMode : NSInteger {
    AVCaptureMultichannelAudioModeNone = 0,
    AVCaptureMultichannelAudioModeStereo = 1,
    AVCaptureMultichannelAudioModeFirstOrderAmbisonics = 2
};

/// Media from a device. As there are none, it can't be made.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureDeviceInput : AVCaptureInput {
@private
    AVCaptureDeviceInputInternal *_internal;
}
/// One for a device. Nil with an error here.
+ (nullable instancetype)deviceInputWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError API_UNAVAILABLE(visionos);
/// Makes one for a device. Nil with an error here.
- (nullable instancetype)initWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nonatomic) AVCaptureDevice * _Nonnull device;
@property (nonatomic) BOOL unifiedAutoExposureDefaultsEnabled API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (nonnull NSArray<AVCaptureInputPort *> *)portsWithMediaType:(nullable AVMediaType)mediaType sourceDeviceType:(nullable AVCaptureDeviceType)sourceDeviceType sourceDevicePosition:(AVCaptureDevicePosition)sourceDevicePosition API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
@property (nonatomic) CMTime videoMinFrameDurationOverride API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, getter=isLockedVideoFrameDurationSupported, nonatomic) BOOL lockedVideoFrameDurationSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) CMTime activeLockedVideoFrameDuration API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isExternalSyncSupported, nonatomic) BOOL externalSyncSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (void)followExternalSyncDevice:(nonnull AVExternalSyncDevice *)externalSyncDevice videoFrameDuration:(CMTime)frameDuration delegate:(id<AVExternalSyncDeviceDelegate> _Nullable)delegate __attribute__((swift_name("follow(_:videoFrameDuration:delegate:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic) CMTime activeExternalSyncVideoFrameDuration API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic, nullable) AVExternalSyncDevice *externalSyncDevice API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
- (void)unfollowExternalSyncDevice API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
- (BOOL)isMultichannelAudioModeSupported:(AVCaptureMultichannelAudioMode)multichannelAudioMode API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) AVCaptureMultichannelAudioMode multichannelAudioMode API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isWindNoiseRemovalSupported, nonatomic) BOOL windNoiseRemovalSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isWindNoiseRemovalEnabled, nonatomic) BOOL windNoiseRemovalEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isAudioZoomSupported, nonatomic) BOOL audioZoomSupported API_AVAILABLE(ios(26.4), macCatalyst(26.4), macos(26.4), tvos(26.4)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isAudioZoomEnabled, nonatomic) BOOL audioZoomEnabled API_AVAILABLE(ios(26.4), macCatalyst(26.4), macos(26.4), tvos(26.4)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCinematicVideoCaptureSupported, nonatomic) BOOL cinematicVideoCaptureSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isCinematicVideoCaptureEnabled, nonatomic) BOOL cinematicVideoCaptureEnabled API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) float simulatedAperture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVCaptureScreenInputInternal;

/// Pictures of a display. Nothing is recorded here.
API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureScreenInput : AVCaptureInput {
@private
    AVCaptureScreenInputInternal *_internal;
}
/// Makes one for the main display.
- (nonnull instancetype)init;
/// One for the main display.
+ (nonnull instancetype)new;
/// Makes one for a display. Nil here.
- (nullable instancetype)initWithDisplayID:(CGDirectDisplayID)displayID;
/// How long a picture lasts at least.
@property (nonatomic) CMTime minFrameDuration;
/// The part of the display that is recorded.
@property (nonatomic) CGRect cropRect;
/// How much larger the pictures are than the display.
@property (nonatomic) CGFloat scaleFactor;
/// Whether clicks are marked.
@property (nonatomic) BOOL capturesMouseClicks;
/// Whether the pointer is seen.
@property (nonatomic) BOOL capturesCursor API_AVAILABLE(macos(10.8));
/// Whether pictures without a change are left out.
@property (nonatomic) BOOL removesDuplicateFrames API_DEPRECATED("No longer supported.", macos(10.8, 10.10));
@end

@class AVCaptureMetadataInputInternal;

API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureMetadataInput : AVCaptureInput {
@private
    AVCaptureMetadataInputInternal *_internal;
}
+ (nonnull instancetype)metadataInputWithFormatDescription:(nonnull CMMetadataFormatDescriptionRef)desc clock:(nonnull CMClockRef)clock;
- (nonnull instancetype)initWithFormatDescription:(nonnull CMMetadataFormatDescriptionRef)desc clock:(nonnull CMClockRef)clock;
- (BOOL)appendTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)metadata error:(NSError * _Nullable * _Nullable)outError;
@end

#ifdef __cplusplus
}
#endif
