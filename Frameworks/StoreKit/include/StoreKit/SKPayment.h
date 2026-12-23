#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKProduct;
@class SKPaymentDiscount;

#ifdef __cplusplus
extern "C" {
#endif

/// Something to buy.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPayment : NSObject <NSCopying, NSMutableCopying> {
@private
    id _internal;
}
/// Makes a payment for one of a product.
+ (nonnull instancetype)paymentWithProduct:(nonnull SKProduct *)product;
/// Makes a payment for one of the product with an identifier.
+ (nonnull id)paymentWithProductIdentifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(3.0, 5.0), macCatalyst(13.0, 13.0)) API_UNAVAILABLE(tvos, macos, watchos, visionos);
/// What to buy.
@property (readonly, copy, nonatomic) NSString * _Nonnull productIdentifier;
/// Data for the store, which has to be nil.
@property (readonly, copy, nonatomic, nullable) NSData *requestData API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How many to buy.
@property (readonly, nonatomic) NSInteger quantity API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The account of the program that it is for. It should not tell who that is.
@property (readonly, copy, nonatomic, nullable) NSString *applicationUsername API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Whether to try out, in the test store, that someone else has to agree.
@property (readonly, nonatomic) BOOL simulatesAskToBuyInSandbox API_DEPRECATED("No longer supported.", ios(8.3, 18.0), macos(10.14, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The offer to use.
@property (readonly, copy, nonatomic, nullable) SKPaymentDiscount *paymentDiscount API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

/// Something to buy, for a program to fill in.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKMutablePayment : SKPayment
/// The account of the program that it is for. It should not tell who that is.
@property (readwrite, copy, nonatomic, nullable) NSString *applicationUsername API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The offer to use.
@property (readwrite, copy, nonatomic, nullable) SKPaymentDiscount *paymentDiscount API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// What to buy.
@property (readwrite, copy, nonatomic) NSString * _Nonnull productIdentifier;
/// How many to buy.
@property (readwrite, nonatomic) NSInteger quantity API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Data for the store, which has to be nil.
@property (readwrite, copy, nonatomic, nullable) NSData *requestData API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Whether to try out, in the test store, that someone else has to agree.
@property (readwrite, nonatomic) BOOL simulatesAskToBuyInSandbox API_DEPRECATED("No longer supported.", ios(8.3, 18.0), macos(10.14, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
