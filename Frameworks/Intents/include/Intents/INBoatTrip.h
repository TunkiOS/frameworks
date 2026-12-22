#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// A trip by boat.
API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INBoatTrip : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider boatName:(nullable NSString *)boatName boatNumber:(nullable NSString *)boatNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBoatTerminalLocation:(nonnull CLPlacemark *)departureBoatTerminalLocation arrivalBoatTerminalLocation:(nonnull CLPlacemark *)arrivalBoatTerminalLocation __attribute__((objc_designated_initializer));
/// The provider.
@property (readonly, copy, atomic, nullable) NSString *provider;
/// The boat name.
@property (readonly, copy, atomic, nullable) NSString *boatName;
/// The boat number.
@property (readonly, copy, atomic, nullable) NSString *boatNumber;
/// The trip duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
/// The departure boat terminal location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureBoatTerminalLocation;
/// The arrival boat terminal location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalBoatTerminalLocation;
@end

#ifdef __cplusplus
}
#endif
