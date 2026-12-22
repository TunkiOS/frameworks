#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <ImageCaptureCore/ICDevice.h>

@class ICDevice;
@class ICCameraDevice;
@class ICDeviceBrowser;
typedef NSString *ICAuthorizationStatus __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusNotDetermined API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusRestricted API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusDenied API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const ICAuthorizationStatus ICAuthorizationStatusAuthorized API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);

@protocol ICDeviceBrowserDelegate <NSObject>
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser didAddDevice:(nonnull ICDevice *)device moreComing:(BOOL)moreComing API_AVAILABLE(macos(10.4), ios(13.0));
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser didRemoveDevice:(nonnull ICDevice *)device moreGoing:(BOOL)moreGoing API_AVAILABLE(macos(10.4), ios(13.0));
@optional
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser deviceDidChangeName:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser deviceDidChangeSharingState:(nonnull ICDevice *)device API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
- (void)deviceBrowser:(nonnull ICDeviceBrowser *)browser requestsSelectDevice:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)deviceBrowserDidEnumerateLocalDevices:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)deviceBrowserWillSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)deviceBrowserDidSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)deviceBrowserDidCancelSuspendOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)deviceBrowserDidResumeOperations:(nonnull ICDeviceBrowser *)browser API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICDeviceBrowser : NSObject
@property (assign, nullable) id<ICDeviceBrowserDelegate> delegate;
@property (readonly, getter=isBrowsing) BOOL browsing;
@property (readonly, getter=isSuspended) BOOL suspended API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
@property (readwrite) ICDeviceTypeMask browsedDeviceTypeMask API_AVAILABLE(ios(15.2), macos(10.4));
@property (readonly, nullable) NSArray<ICDevice *> *devices API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, strong) ICDevice *preferredDevice API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (nonnull instancetype)init API_AVAILABLE(macos(10.4), ios(13.0));
- (void)start API_AVAILABLE(macos(10.4), ios(13.0));
- (void)stop API_AVAILABLE(macos(10.4), ios(13.0));
@property (readonly, copy, nonatomic) ICAuthorizationStatus contentsAuthorizationStatus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)requestContentsAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, nonatomic) ICAuthorizationStatus controlAuthorizationStatus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)requestControlAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos);
- (void)resetContentsAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos);
- (void)resetControlAuthorizationWithCompletion:(nonnull void (^)(ICAuthorizationStatus _Nonnull))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
