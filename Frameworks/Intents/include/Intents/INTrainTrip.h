#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// A trip by train.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTrainTrip : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider trainName:(nullable NSString *)trainName trainNumber:(nullable NSString *)trainNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureStationLocation:(nonnull CLPlacemark *)departureStationLocation departurePlatform:(nullable NSString *)departurePlatform arrivalStationLocation:(nonnull CLPlacemark *)arrivalStationLocation arrivalPlatform:(nullable NSString *)arrivalPlatform __attribute__((objc_designated_initializer));
/// The provider.
@property (readonly, copy, atomic, nullable) NSString *provider;
/// The train name.
@property (readonly, copy, atomic, nullable) NSString *trainName;
/// The train number.
@property (readonly, copy, atomic, nullable) NSString *trainNumber;
/// The trip duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
/// The departure station location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureStationLocation;
/// The departure platform.
@property (readonly, copy, atomic, nullable) NSString *departurePlatform;
/// The arrival station location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalStationLocation;
/// The arrival platform.
@property (readonly, copy, atomic, nullable) NSString *arrivalPlatform;
@end

#ifdef __cplusplus
}
#endif
