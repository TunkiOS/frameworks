#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTrainTrip : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider trainName:(nullable NSString *)trainName trainNumber:(nullable NSString *)trainNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureStationLocation:(nonnull CLPlacemark *)departureStationLocation departurePlatform:(nullable NSString *)departurePlatform arrivalStationLocation:(nonnull CLPlacemark *)arrivalStationLocation arrivalPlatform:(nullable NSString *)arrivalPlatform __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *provider;
@property (readonly, copy, atomic, nullable) NSString *trainName;
@property (readonly, copy, atomic, nullable) NSString *trainNumber;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureStationLocation;
@property (readonly, copy, atomic, nullable) NSString *departurePlatform;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalStationLocation;
@property (readonly, copy, atomic, nullable) NSString *arrivalPlatform;
@end

#ifdef __cplusplus
}
#endif
