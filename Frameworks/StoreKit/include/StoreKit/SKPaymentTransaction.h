#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKDownload;
@class SKPayment;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKPaymentTransactionState : NSInteger;
typedef enum SKPaymentTransactionState SKPaymentTransactionState;

enum API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKPaymentTransactionState : NSInteger {
    SKPaymentTransactionStatePurchasing,
    SKPaymentTransactionStatePurchased,
    SKPaymentTransactionStateFailed,
    SKPaymentTransactionStateRestored,
    SKPaymentTransactionStateDeferred API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), watchos(6.2, 11.0))
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentTransaction : NSObject {
@private
    id _internal;
}
@property (readonly, nonatomic, nullable) NSError *error;
@property (readonly, nonatomic, nullable) SKPaymentTransaction *originalTransaction;
@property (readonly, nonatomic) SKPayment * _Nonnull payment;
@property (readonly, nonatomic) NSArray<SKDownload *> *downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) NSDate *transactionDate;
@property (readonly, nonatomic, nullable) NSString *transactionIdentifier;
@property (readonly, nonatomic, nullable) NSData *transactionReceipt API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macCatalyst(13.0, 13.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, nonatomic) SKPaymentTransactionState transactionState;
@end

#ifdef __cplusplus
}
#endif
