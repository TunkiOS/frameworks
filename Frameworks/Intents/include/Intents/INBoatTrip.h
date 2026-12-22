#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INBoatTrip : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithProvider:(nullable NSString *)provider boatName:(nullable NSString *)boatName boatNumber:(nullable NSString *)boatNumber tripDuration:(nonnull INDateComponentsRange *)tripDuration departureBoatTerminalLocation:(nonnull CLPlacemark *)departureBoatTerminalLocation arrivalBoatTerminalLocation:(nonnull CLPlacemark *)arrivalBoatTerminalLocation __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *provider;
@property (readonly, copy, atomic, nullable) NSString *boatName;
@property (readonly, copy, atomic, nullable) NSString *boatNumber;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull tripDuration;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull departureBoatTerminalLocation;
@property (readonly, copy, atomic) CLPlacemark * _Nonnull arrivalBoatTerminalLocation;
@end

#ifdef __cplusplus
}
#endif
