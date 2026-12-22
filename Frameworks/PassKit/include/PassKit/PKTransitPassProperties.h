#pragma once
#include <os/availability.h>
#import <PassKit/PKStoredValuePassProperties.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), watchos(4.3))
@interface PKTransitPassProperties : PKStoredValuePassProperties
@property (readonly, copy, nonatomic) NSDecimalNumber * _Nonnull transitBalance API_DEPRECATED("No longer supported.", ios(11.3, 15.0), macos(11.0, 12.0), watchos(4.3, 8.0));
@property (readonly, copy, nonatomic) NSString * _Nonnull transitBalanceCurrencyCode API_DEPRECATED("No longer supported.", ios(11.3, 15.0), macos(11.0, 12.0), watchos(4.3, 8.0));
@property (readonly, getter=isBlacklisted, assign, nonatomic) BOOL blacklisted API_DEPRECATED("No longer supported.", ios(11.3, 15.0), macos(11.0, 12.0), watchos(4.3, 8.0));
@property (readonly, copy, nonatomic, nullable) NSDate *expirationDate API_AVAILABLE(ios(11.3), macos(11.0), watchos(4.3));
@property (readonly, getter=isBlocked, assign, nonatomic) BOOL blocked __attribute__((swift_private)) API_AVAILABLE(ios(14.5), macos(11.3), watchos(7.5));
@property (readonly, getter=isInStation, assign, nonatomic) BOOL inStation;
@end

#ifdef __cplusplus
}
#endif
