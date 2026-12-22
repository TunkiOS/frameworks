#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKPaymentToken.h>

@class PKShippingMethod;
@class PKContact;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKPayment : NSObject
@property (readonly, nonatomic, strong, nonnull) PKPaymentToken *token;
@property (readonly, nonatomic, strong, nullable) PKContact *billingContact API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (readonly, nonatomic, strong, nullable) PKContact *shippingContact API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (readonly, nonatomic, strong, nullable) PKShippingMethod *shippingMethod;
@end

#ifdef __cplusplus
}
#endif
