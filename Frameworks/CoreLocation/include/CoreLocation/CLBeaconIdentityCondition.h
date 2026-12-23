#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>

/// The first number of a beacon.
typedef uint16_t CLBeaconMajorValue;
/// The second number of a beacon.
typedef uint16_t CLBeaconMinorValue;

#ifdef __cplusplus
extern "C" {
#endif

/// Is met while a beacon is near.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeaconIdentityCondition : CLCondition <NSCopying, NSSecureCoding>
/// The identifier that the beacons share.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
/// The beacon's first number, or nil for any.
@property (readonly, copy, nonatomic, nullable) NSNumber *major __attribute__((swift_private));
/// The beacon's second number, or nil for any.
@property (readonly, copy, nonatomic, nullable) NSNumber *minor __attribute__((swift_private));
/// Any beacon with an identifier.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid;
/// Any beacon with an identifier and a first number.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major;
/// One beacon.
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor;
@end

#ifdef __cplusplus
}
#endif
