#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INBusTrip : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider busName:(nullable NSString *)busName busNumber:(nullable NSString *)busNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBusStopLocation:(nonnull CLPlacemark *)departureBusStopLocation departurePlatform:(nullable NSString *)departurePlatform arrivalBusStopLocation:(nonnull CLPlacemark *)arrivalBusStopLocation arrivalPlatform:(nullable NSString *)arrivalPlatform __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *provider;
@property (readonly, copy, atomic, nullable) NSString *busName;
@property (readonly, copy, atomic, nullable) NSString *busNumber;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureBusStopLocation;
@property (readonly, copy, atomic, nullable) NSString *departurePlatform;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalBusStopLocation;
@property (readonly, copy, atomic, nullable) NSString *arrivalPlatform;
@end

#ifdef __cplusplus
}
#endif
