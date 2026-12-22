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

/// How far a transaction is.
enum API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKPaymentTransactionState : NSInteger {
    /// The store is working on it.
    SKPaymentTransactionStatePurchasing,
    /// It was paid.
    SKPaymentTransactionStatePurchased,
    /// It failed.
    SKPaymentTransactionStateFailed,
    /// It was paid earlier.
    SKPaymentTransactionStateRestored,
    /// Someone else has to agree.
    SKPaymentTransactionStateDeferred API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), watchos(6.2, 11.0))
};

/// A payment that the store is working on.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentTransaction : NSObject {
@private
    id _internal;
}
/// Why it failed.
@property (readonly, nonatomic, nullable) NSError *error;
/// The earlier payment that was restored.
@property (readonly, nonatomic, nullable) SKPaymentTransaction *originalTransaction;
/// What it is for.
@property (readonly, nonatomic) SKPayment * _Nonnull payment;
/// The files that belong to it.
@property (readonly, nonatomic) NSArray<SKDownload *> *downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// When it was paid.
@property (readonly, nonatomic, nullable) NSDate *transactionDate;
/// What tells it from others.
@property (readonly, nonatomic, nullable) NSString *transactionIdentifier;
/// Its receipt. The program's receipt has taken its place.
@property (readonly, nonatomic, nullable) NSData *transactionReceipt API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macCatalyst(13.0, 13.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// How far it is.
@property (readonly, nonatomic) SKPaymentTransactionState transactionState;
@end

#ifdef __cplusplus
}
#endif
