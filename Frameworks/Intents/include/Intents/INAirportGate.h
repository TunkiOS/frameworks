#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INAirport;

#ifdef __cplusplus
extern "C" {
#endif

/// A gate of an airport.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INAirportGate : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithAirport:(nonnull INAirport *)airport terminal:(nullable NSString *)terminal gate:(nullable NSString *)gate __attribute__((objc_designated_initializer));
/// The airport.
@property (readonly, copy, atomic) INAirport * _Nonnull airport;
/// The terminal.
@property (readonly, copy, atomic, nullable) NSString *terminal;
/// The gate.
@property (readonly, copy, atomic, nullable) NSString *gate;
@end

#ifdef __cplusplus
}
#endif
