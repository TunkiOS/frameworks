#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLRegion.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLBeaconIdentityConstraint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Wherever a beacon is near.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.15, 100000), ios(7.0, 100000)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeaconRegion : CLRegion
/// Any beacon with an identifier.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Any beacon with an identifier, the older way.
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
/// Any beacon with an identifier and a first number.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Any beacon with an identifier and a first number, the older way.
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
/// One beacon.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// One beacon, the older way.
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
/// The beacons that a constraint says.
- (nonnull instancetype)initWithBeaconIdentityConstraint:(nonnull CLBeaconIdentityConstraint *)beaconIdentityConstraint identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Which beacons are meant.
@property (readonly, copy, nonatomic) CLBeaconIdentityConstraint * _Nonnull beaconIdentityConstraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The identifier that the beacons share.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The identifier that the beacons share, under an older name.
@property (readonly, copy, nonatomic) NSUUID *proximityUUID API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
/// The beacon's first number, or nil for any.
@property (readonly, copy, nonatomic, nullable) NSNumber *major;
/// The beacon's second number, or nil for any.
@property (readonly, copy, nonatomic, nullable) NSNumber *minor;
/// Whether to tell of it when the user turns the screen on.
@property (assign, atomic) BOOL notifyEntryStateOnDisplay;
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
/// Making this device a beacon.
@interface CLBeaconRegion (Advertising)
/// What to send by Bluetooth. The number is how strong it is one meter away, or nil for the usual.
- (nonnull NSMutableDictionary<NSString *,id> *)peripheralDataWithMeasuredPower:(nullable NSNumber *)measuredPower;
@end

@class CLBeaconInternal;

/// A beacon that is near.
API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeacon : NSObject <NSCopying, NSSecureCoding> {
@private
    CLBeaconInternal *_internal;
}
/// When it was seen.
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The identifier that the beacons share.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The identifier that the beacons share, under an older name.
@property (readonly, copy, nonatomic) NSUUID *proximityUUID API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(visionos);
/// Its first number.
@property (readonly, copy, nonatomic) NSNumber * _Nonnull major;
/// Its second number.
@property (readonly, copy, nonatomic) NSNumber * _Nonnull minor;
/// About how far away it is.
@property (readonly, nonatomic) CLProximity proximity;
/// How exact that is, in meters, or a negative number if it isn't known.
@property (readonly, nonatomic) CLLocationAccuracy accuracy;
/// How strong its signal is, in decibels.
@property (readonly, nonatomic) NSInteger rssi;
@end

#ifdef __cplusplus
}
#endif
