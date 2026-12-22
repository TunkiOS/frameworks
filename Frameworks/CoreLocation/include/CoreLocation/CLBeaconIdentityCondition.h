#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>

typedef uint16_t CLBeaconMajorValue;
typedef uint16_t CLBeaconMinorValue;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeaconIdentityCondition : CLCondition <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
@property (readonly, copy, nonatomic, nullable) NSNumber *major __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSNumber *minor __attribute__((swift_private));
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid;
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major;
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor;
@end

#ifdef __cplusplus
}
#endif
