#pragma once
#include <os/availability.h>
#import <PassKit/PKTransitPassProperties.h>

@class PKPass;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.1), watchos(3.1))
@interface PKSuicaPassProperties : PKTransitPassProperties
+ (nullable instancetype)passPropertiesForPass:(nonnull PKPass *)pass;
@property (readonly, copy, nonatomic) NSDecimalNumber * _Nonnull transitBalance;
@property (readonly, copy, nonatomic) NSString * _Nonnull transitBalanceCurrencyCode;
@property (readonly, getter=isInStation, assign, nonatomic) BOOL inStation;
@property (readonly, getter=isInShinkansenStation, assign, nonatomic) BOOL inShinkansenStation;
@property (readonly, getter=isBalanceAllowedForCommute, assign, nonatomic) BOOL balanceAllowedForCommute API_AVAILABLE(ios(11.3), watchos(4.3));
@property (readonly, getter=isLowBalanceGateNotificationEnabled, assign, nonatomic) BOOL lowBalanceGateNotificationEnabled API_AVAILABLE(ios(11.3), watchos(4.3));
@property (readonly, getter=isGreenCarTicketUsed, assign, nonatomic) BOOL greenCarTicketUsed;
@property (readonly, getter=isBlacklisted, assign, nonatomic) BOOL blacklisted API_DEPRECATED("No longer supported.", ios(10.1, 15.0), watchos(3.1, 8.0));
@end

#ifdef __cplusplus
}
#endif
