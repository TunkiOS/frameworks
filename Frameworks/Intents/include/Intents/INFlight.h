#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INAirline;
@class INAirportGate;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// A flight.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFlight : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithAirline:(nonnull INAirline *)airline flightNumber:(nonnull NSString *)flightNumber boardingTime:(nullable INDateComponentsRange *)boardingTime flightDuration:(nonnull INDateComponentsRange *)flightDuration departureAirportGate:(nonnull INAirportGate *)departureAirportGate arrivalAirportGate:(nonnull INAirportGate *)arrivalAirportGate __attribute__((objc_designated_initializer));
/// The airline.
@property (readonly, copy, atomic) INAirline * _Nonnull airline;
/// The flight number.
@property (readonly, copy, atomic) NSString * _Nonnull flightNumber;
/// The boarding time.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *boardingTime;
/// The flight duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull flightDuration;
/// The departure airport gate.
@property (readonly, copy, atomic) INAirportGate * _Nonnull departureAirportGate;
/// The arrival airport gate.
@property (readonly, copy, atomic) INAirportGate * _Nonnull arrivalAirportGate;
@end

#ifdef __cplusplus
}
#endif
