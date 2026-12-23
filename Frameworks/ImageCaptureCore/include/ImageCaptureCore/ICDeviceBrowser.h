#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <ImageCaptureCore/ICDevice.h>

@class ICDevice;
@class ICCameraDevice;
@class ICDeviceBrowser;
/// Whether the user lets the program use cameras.
typedef NSString *ICAuthorizationStatus __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The user hasn't been asked.
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusNotDetermined API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// The user can't allow it.
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusRestricted API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// The user said no.
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusDenied API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// The user said yes.
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusAuthorized API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);

/// Follows a browser.
@protocol ICDeviceBrowserDelegate <NSObject>
/// There is a new device, and maybe more to come.
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser didAddDevice:(nonnull ICDevice *)device moreComing:(BOOL)moreComing API_AVAILABLE(macos(10.4), ios(13.0));
/// A device is gone, and maybe more to go.
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser didRemoveDevice:(nonnull ICDevice *)device moreGoing:(BOOL)moreGoing API_AVAILABLE(macos(10.4), ios(13.0));
@optional
/// A device has a new name.
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser deviceDidChangeName:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
/// A device is shared, or no longer is.
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser deviceDidChangeSharingState:(nonnull ICDevice *)device API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// The user wants to use a device, because they pressed its button or opened the program for it.
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser requestsSelectDevice:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// All devices at this computer are known.
- (void)deviceBrowserDidEnumerateLocalDevices:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Looking is about to pause.
- (void)deviceBrowserWillSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Looking has paused.
- (void)deviceBrowserDidSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Looking doesn't pause after all.
- (void)deviceBrowserDidCancelSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Looking goes on.
- (void)deviceBrowserDidResumeOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
@end

/// Looks for cameras and scanners.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICDeviceBrowser : NSObject
/// Is told of devices.
@property (assign, nullable) id<ICDeviceBrowserDelegate> delegate;
/// Whether it is looking.
@property (readonly, getter=isBrowsing) BOOL browsing;
/// Whether looking has paused.
@property (readonly, getter=isSuspended) BOOL suspended API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Which devices to look for, and where.
@property (readwrite) ICDeviceTypeMask browsedDeviceTypeMask API_AVAILABLE(ios(15.2), macos(10.4));
/// The devices that were found.
@property (readonly, nullable) NSArray<ICDevice *> *devices API_AVAILABLE(ios(13.0), macos(10.4));
/// The device that the user is likely to want, or nil.
@property (readonly, nonatomic, strong) ICDevice *preferredDevice API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Makes a browser that looks for cameras at this computer.
- (nonnull instancetype)init API_AVAILABLE(macos(10.4), ios(13.0));
/// Starts to look.
- (void)start API_AVAILABLE(macos(10.4), ios(13.0));
/// Stops looking.
- (void)stop API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether the user lets the program read cameras.
@property (readonly, copy, nonatomic) ICAuthorizationStatus contentsAuthorizationStatus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Asks the user whether the program may read cameras.
- (void)requestContentsAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Whether the user lets the program work cameras.
@property (readonly, copy, nonatomic) ICAuthorizationStatus controlAuthorizationStatus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Asks the user whether the program may work cameras.
- (void)requestControlAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
/// Forgets what the user said about reading cameras.
- (void)resetContentsAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos);
/// Forgets what the user said about working cameras.
- (void)resetControlAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
