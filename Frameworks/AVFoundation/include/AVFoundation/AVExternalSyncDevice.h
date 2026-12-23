#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSync.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVExternalSyncDeviceStatus : NSInteger;
typedef enum AVExternalSyncDeviceStatus AVExternalSyncDeviceStatus;

enum API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVExternalSyncDeviceStatus : NSInteger {
    AVExternalSyncDeviceStatusUnavailable = 0,
    AVExternalSyncDeviceStatusReady = 1,
    AVExternalSyncDeviceStatusCalibrating = 2,
    AVExternalSyncDeviceStatusActiveSync = 3,
    AVExternalSyncDeviceStatusFreeRunSync = 4
};

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVExternalSyncDevice : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// How far it is.
@property (readonly, nonatomic) AVExternalSyncDeviceStatus status;
@property (readonly, nonatomic, nullable) CMClockRef clock;
@property (readonly, getter=isSignalCompensationDelaySupported, nonatomic) BOOL signalCompensationDelaySupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) CMTime signalCompensationDelay;
@property (readonly, nonatomic) NSUUID * _Nonnull uuid;
@property (readonly, nonatomic) UInt32 vendorID;
@property (readonly, nonatomic) UInt32 productID;
@end

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) __attribute__((swift_name("AVExternalSyncDevice.DiscoverySession")))
@interface AVExternalSyncDeviceDiscoverySession : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, class, nullable) AVExternalSyncDeviceDiscoverySession *sharedSession;
@property (readonly, getter=isSupported, class) BOOL supported;
@property (readonly) NSArray<AVExternalSyncDevice *> * _Nonnull devices;
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVExternalSyncDeviceDelegate <NSObject>
@optional
- (void)externalSyncDeviceStatusDidChange:(nonnull AVExternalSyncDevice *)device;
- (void)externalSyncDevice:(nonnull AVExternalSyncDevice *)device failedWithError:(nullable NSError *)error;
@end

#ifdef __cplusplus
}
#endif
