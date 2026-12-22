#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLRegion.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLBeaconIdentityConstraint.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.15, 100000), ios(7.0, 100000)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeaconRegion : CLRegion
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
- (nonnull instancetype)initWithBeaconIdentityConstraint:(nonnull CLBeaconIdentityConstraint *)beaconIdentityConstraint identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@property (readonly, copy, nonatomic) CLBeaconIdentityConstraint * _Nonnull beaconIdentityConstraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSUUID *proximityUUID API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
@property (readonly, copy, nonatomic, nullable) NSNumber *major;
@property (readonly, copy, nonatomic, nullable) NSNumber *minor;
@property (assign, atomic) BOOL notifyEntryStateOnDisplay;
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
@interface CLBeaconRegion (Advertising)
- (nonnull NSMutableDictionary<NSString *,id> *)peripheralDataWithMeasuredPower:(nullable NSNumber *)measuredPower;
@end

@class CLBeaconInternal;

API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeacon : NSObject <NSCopying, NSSecureCoding> {
@private
    CLBeaconInternal *_internal;
}
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSUUID *proximityUUID API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
@property (readonly, copy, nonatomic) NSNumber * _Nonnull major;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull minor;
@property (readonly, nonatomic) CLProximity proximity;
@property (readonly, nonatomic) CLLocationAccuracy accuracy;
@property (readonly, nonatomic) NSInteger rssi;
@end

#ifdef __cplusplus
}
#endif
