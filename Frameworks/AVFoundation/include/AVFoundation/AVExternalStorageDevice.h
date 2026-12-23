#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFCapture.h>

@class AVExternalStorageDevice;
/// Why a disk is no good for recording.
typedef NSString *AVExternalStorageDeviceReasonNotRecommendedForCaptureUse __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AVExternalStorageDevice.ReasonNotRecommendedForCaptureUse"))) API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// No good for this reason: encrypted.
extern AVExternalStorageDeviceReasonNotRecommendedForCaptureUse _Nonnull AVExternalStorageDeviceReasonNotRecommendedForCaptureUseEncrypted API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// No good for this reason: unsupported file system.
extern AVExternalStorageDeviceReasonNotRecommendedForCaptureUse _Nonnull AVExternalStorageDeviceReasonNotRecommendedForCaptureUseUnsupportedFileSystem API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// No good for this reason: slow writing speed.
extern AVExternalStorageDeviceReasonNotRecommendedForCaptureUse _Nonnull AVExternalStorageDeviceReasonNotRecommendedForCaptureUseSlowWritingSpeed API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// No good for this reason: unknown writing speed.
extern AVExternalStorageDeviceReasonNotRecommendedForCaptureUse _Nonnull AVExternalStorageDeviceReasonNotRecommendedForCaptureUseUnknownWritingSpeed API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVExternalStorageDevice : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, nullable) NSString *displayName;
@property (readonly, nonatomic) NSInteger freeSize;
@property (readonly, nonatomic) NSInteger totalSize;
@property (readonly, getter=isConnected, nonatomic) BOOL connected;
@property (readonly, nonatomic, nullable) NSUUID *uuid;
@property (readonly, nonatomic, nonnull) NSSet<AVExternalStorageDeviceReasonNotRecommendedForCaptureUse> *reasonsNotRecommendedForCaptureUse API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isNotRecommendedForCaptureUse, nonatomic) BOOL notRecommendedForCaptureUse API_DEPRECATED("No longer supported.", ios(17.0, 27.0), macCatalyst(17.0, 27.0), macos(14.0, 27.0), tvos(17.0, 27.0)) API_UNAVAILABLE(watchos, visionos);
- (nullable NSArray<NSURL *> *)nextAvailableURLsWithPathExtensions:(nonnull NSArray<NSString *> *)extensionArray error:(NSError * _Nullable * _Nullable)outError;
@end

API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVExternalStorageDevice(AVExternalStorageDeviceAuthorization)
@property (readonly, class) AVAuthorizationStatus authorizationStatus;
+ (void)requestAccessWithCompletionHandler:(nonnull void (^)(BOOL))handler;
@end

API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVExternalStorageDeviceDiscoverySession : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, class, nullable) AVExternalStorageDeviceDiscoverySession *sharedSession;
@property (readonly) NSArray<AVExternalStorageDevice *> * _Nonnull externalStorageDevices;
@property (readonly, getter=isSupported, class) BOOL supported;
@end

#ifdef __cplusplus
}
#endif
