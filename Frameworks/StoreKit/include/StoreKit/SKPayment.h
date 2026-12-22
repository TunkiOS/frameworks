#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKProduct;
@class SKPaymentDiscount;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPayment : NSObject <NSCopying, NSMutableCopying> {
@private
    id _internal;
}
+ (nonnull instancetype)paymentWithProduct:(nonnull SKProduct *)product;
+ (nonnull id)paymentWithProductIdentifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(3.0, 5.0), macCatalyst(13.0, 13.0)) API_UNAVAILABLE(tvos, macos, watchos, visionos);
@property (readonly, copy, nonatomic) NSString * _Nonnull productIdentifier;
@property (readonly, copy, nonatomic, nullable) NSData *requestData API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) NSInteger quantity API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, copy, nonatomic, nullable) NSString *applicationUsername API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) BOOL simulatesAskToBuyInSandbox API_DEPRECATED("No longer supported.", ios(8.3, 18.0), macos(10.14, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, copy, nonatomic, nullable) SKPaymentDiscount *paymentDiscount API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKMutablePayment : SKPayment
@property (readwrite, copy, nonatomic, nullable) NSString *applicationUsername API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readwrite, copy, nonatomic, nullable) SKPaymentDiscount *paymentDiscount API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readwrite, copy, nonatomic) NSString * _Nonnull productIdentifier;
@property (readwrite, nonatomic) NSInteger quantity API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readwrite, copy, nonatomic, nullable) NSData *requestData API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readwrite, nonatomic) BOOL simulatesAskToBuyInSandbox API_DEPRECATED("No longer supported.", ios(8.3, 18.0), macos(10.14, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
