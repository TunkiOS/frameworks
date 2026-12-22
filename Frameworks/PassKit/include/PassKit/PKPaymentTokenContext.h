#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos)
@interface PKPaymentTokenContext : NSObject
@property (copy, nonatomic) NSString * _Nonnull merchantIdentifier;
@property (copy, nonatomic) NSString * _Nonnull externalIdentifier;
@property (copy, nonatomic) NSString * _Nonnull merchantName;
@property (copy, nonatomic, nullable) NSString *merchantDomain;
@property (copy, nonatomic) NSDecimalNumber * _Nonnull amount;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier externalIdentifier:(nonnull NSString *)externalIdentifier merchantName:(nonnull NSString *)merchantName merchantDomain:(nullable NSString *)merchantDomain amount:(nonnull NSDecimalNumber *)amount __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
