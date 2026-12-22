#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INAirline;
@class INAirportGate;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFlight : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithAirline:(nonnull INAirline *)airline flightNumber:(nonnull NSString *)flightNumber boardingTime:(nullable INDateComponentsRange *)boardingTime flightDuration:(nonnull INDateComponentsRange *)flightDuration departureAirportGate:(nonnull INAirportGate *)departureAirportGate arrivalAirportGate:(nonnull INAirportGate *)arrivalAirportGate __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) INAirline * _Nonnull airline;
@property (readonly, copy, atomic) NSString * _Nonnull flightNumber;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *boardingTime;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull flightDuration;
@property (readonly, copy, atomic) INAirportGate * _Nonnull departureAirportGate;
@property (readonly, copy, atomic) INAirportGate * _Nonnull arrivalAirportGate;
@end

#ifdef __cplusplus
}
#endif
