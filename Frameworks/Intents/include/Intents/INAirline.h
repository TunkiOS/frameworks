#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INAirline : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithName:(nullable NSString *)name iataCode:(nullable NSString *)iataCode icaoCode:(nullable NSString *)icaoCode __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *name;
@property (readonly, copy, atomic, nullable) NSString *iataCode;
@property (readonly, copy, atomic, nullable) NSString *icaoCode;
@end

#ifdef __cplusplus
}
#endif
