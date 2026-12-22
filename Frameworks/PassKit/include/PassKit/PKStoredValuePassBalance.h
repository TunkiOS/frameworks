#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *PKStoredValuePassBalanceType __attribute__((swift_wrapper(enum))) __attribute__((swift_name("PKStoredValuePassBalance.BalanceType")));

#ifdef __cplusplus
extern "C" {
#endif

extern const PKStoredValuePassBalanceType _Nonnull PKStoredValuePassBalanceTypeCash API_AVAILABLE(ios(15.0), watchos(8.0));
extern const PKStoredValuePassBalanceType _Nonnull PKStoredValuePassBalanceTypeLoyaltyPoints API_AVAILABLE(ios(15.0), watchos(8.0));

API_AVAILABLE(ios(15.0), watchos(8.0))
@interface PKStoredValuePassBalance : NSObject
@property (readonly, nonatomic, strong) NSDecimalNumber *amount __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSString *currencyCode;
@property (readonly, copy, nonatomic) PKStoredValuePassBalanceType _Nonnull balanceType;
@property (readonly, nonatomic, strong, nullable) NSDate *expiryDate;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (BOOL)isEqualToBalance:(nonnull PKStoredValuePassBalance *)balance __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
