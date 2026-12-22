#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

@class MTRCommissioneeInfo;
@class MTRDeviceController;
@class MTRDeviceTypeRevision;
@class MTREndpointInfo;
@class MTRMetrics;
@class MTRProductIdentity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTRCommissioningStatus : NSInteger;
typedef enum MTRCommissioningStatus MTRCommissioningStatus;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4)) MTRCommissioningStatus : NSInteger {
    MTRCommissioningStatusUnknown = 0,
    MTRCommissioningStatusSuccess = 1,
    MTRCommissioningStatusFailed = 2,
    MTRCommissioningStatusDiscoveringMoreDevices __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), watchos(9.1, 9.5), tvos(16.1, 16.5)) = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4))
@protocol MTRDeviceControllerDelegate <NSObject>
@optional
- (void)controller:(nonnull MTRDeviceController *)controller statusUpdate:(MTRCommissioningStatus)status;
- (void)controller:(nonnull MTRDeviceController *)controller commissioningSessionEstablishmentDone:(NSError * _Nullable)error;
- (void)controller:(nonnull MTRDeviceController *)controller commissioningComplete:(NSError * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.4, 17.0), macos(13.3, 14.0), watchos(9.4, 10.0), tvos(16.4, 17.0));
- (void)controller:(nonnull MTRDeviceController *)controller commissioningComplete:(NSError * _Nullable)error nodeID:(NSNumber * _Nullable)nodeID __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (void)controller:(nonnull MTRDeviceController *)controller commissioningComplete:(NSError * _Nullable)error nodeID:(NSNumber * _Nullable)nodeID metrics:(nonnull MTRMetrics *)metrics __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(17.6, 27.0), macos(14.6, 27.0), watchos(10.6, 27.0), tvos(17.6, 27.0));
- (void)controller:(nonnull MTRDeviceController *)controller commissioningComplete:(NSError * _Nullable)error nodeID:(NSNumber * _Nullable)nodeID metrics:(nonnull MTRMetrics *)metrics context:(nonnull NSDictionary<NSString *,id> *)context __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));
- (void)controller:(nonnull MTRDeviceController *)controller readCommissioneeInfo:(nonnull MTRCommissioneeInfo *)info __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (void)controller:(nonnull MTRDeviceController *)controller readCommissioningInfo:(nonnull MTRProductIdentity *)info __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(17.0, 18.4), macos(14.0, 15.4), watchos(10.0, 11.4), tvos(17.0, 18.4));
- (void)controller:(nonnull MTRDeviceController *)controller suspendedChangedTo:(BOOL)suspended __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
- (void)devicesChangedForController:(nonnull MTRDeviceController *)controller __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (void)controller:(nonnull MTRDeviceController *)controller commissioneeHasReceivedNetworkCredentials:(nonnull NSNumber *)nodeID __attribute__((visibility("default"))) API_AVAILABLE(ios(18.5), macos(15.5), watchos(11.5), tvos(18.5));
@end

enum __attribute__((enum_extensibility(open))) MTRPairingStatus : NSUInteger;
typedef enum MTRPairingStatus MTRPairingStatus;

enum __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) MTRPairingStatus : NSUInteger {
    MTRPairingStatusUnknown __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) = 0,
    MTRPairingStatusSuccess __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) = 1,
    MTRPairingStatusFailed __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) = 2,
    MTRPairingStatusDiscoveringMoreDevices __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) = 3
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4))
@protocol MTRDevicePairingDelegate <NSObject>
@optional
- (void)onStatusUpdate:(MTRPairingStatus)status;
- (void)onPairingComplete:(NSError * _Nullable)error;
- (void)onCommissioningComplete:(NSError * _Nullable)error;
- (void)onPairingDeleted:(NSError * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
