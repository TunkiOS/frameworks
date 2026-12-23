#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An airline.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INAirline : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithName:(nullable NSString *)name iataCode:(nullable NSString *)iataCode icaoCode:(nullable NSString *)icaoCode __attribute__((objc_designated_initializer));
/// Its name.
@property (readonly, copy, atomic, nullable) NSString *name;
/// The iata code.
@property (readonly, copy, atomic, nullable) NSString *iataCode;
/// The icao code.
@property (readonly, copy, atomic, nullable) NSString *icaoCode;
@end

#ifdef __cplusplus
}
#endif
