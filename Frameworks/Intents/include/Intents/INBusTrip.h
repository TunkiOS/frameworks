#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// A trip by bus.
API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INBusTrip : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider busName:(nullable NSString *)busName busNumber:(nullable NSString *)busNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBusStopLocation:(nonnull CLPlacemark *)departureBusStopLocation departurePlatform:(nullable NSString *)departurePlatform arrivalBusStopLocation:(nonnull CLPlacemark *)arrivalBusStopLocation arrivalPlatform:(nullable NSString *)arrivalPlatform __attribute__((objc_designated_initializer));
/// The provider.
@property (readonly, copy, atomic, nullable) NSString *provider;
/// The bus name.
@property (readonly, copy, atomic, nullable) NSString *busName;
/// The bus number.
@property (readonly, copy, atomic, nullable) NSString *busNumber;
/// The trip duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
/// The departure bus stop location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureBusStopLocation;
/// The departure platform.
@property (readonly, copy, atomic, nullable) NSString *departurePlatform;
/// The arrival bus stop location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalBusStopLocation;
/// The arrival platform.
@property (readonly, copy, atomic, nullable) NSString *arrivalPlatform;
@end

#ifdef __cplusplus
}
#endif
