#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZUSBPassthroughDevice;
@protocol VZUSBControllerDelegate;
@protocol VZUSBDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@interface VZUSBController : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)attachDevice:(nonnull id<VZUSBDevice>)device completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("attach(device:completionHandler:)")));
- (void)detachDevice:(nonnull id<VZUSBDevice>)device completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("detach(device:completionHandler:)")));
@property (readonly, copy) NSArray<id<VZUSBDevice>> * _Nonnull usbDevices;
@property (weak, nullable) id<VZUSBControllerDelegate> delegate API_AVAILABLE(macos(27.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@protocol VZUSBControllerDelegate <NSObject>
@optional
- (void)usbController:(nonnull VZUSBController *)usbController usbPassthroughDeviceDidDisconnect:(nonnull VZUSBPassthroughDevice *)device;
@end

#ifdef __cplusplus
}
#endif
