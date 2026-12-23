#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKDownload;
@class SKPayment;
@class SKPaymentTransaction;
@class SKProduct;
@class SKStorefront;
@protocol SKPaymentQueueDelegate;
@protocol SKPaymentTransactionObserver;

#ifdef __cplusplus
extern "C" {
#endif

/// The payments that the store is working on.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentQueue : NSObject {
@private
    id _internal;
}
/// Decides whether to go on when something changes.
@property (atomic, weak, nullable) id<SKPaymentQueueDelegate> delegate API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The user's store.
@property (readonly, atomic, nullable) SKStorefront *storefront API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The program's queue.
+ (nonnull instancetype)defaultQueue;
/// Whether the user may buy things.
+ (BOOL)canMakePayments API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Asks the user to pay.
- (void)addPayment:(nonnull SKPayment *)payment API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Gets back what the user bought earlier.
- (void)restoreCompletedTransactions API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Gets back what the user bought earlier for an account of the program.
- (void)restoreCompletedTransactionsWithApplicationUsername:(nullable NSString *)username API_DEPRECATED("No longer supported.", ios(7.0, 18.0), tvos(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Removes a transaction, once the user has what they paid for.
- (void)finishTransaction:(nonnull SKPaymentTransaction *)transaction API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Starts downloads.
- (void)startDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Stops downloads for now.
- (void)pauseDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Goes on with downloads.
- (void)resumeDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Stops downloads for good.
- (void)cancelDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Adds what is told of transactions.
- (void)addTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) __attribute__((swift_name("add(_:)")));
/// Removes what is told of transactions.
- (void)removeTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) __attribute__((swift_name("remove(_:)")));
/// What is told of transactions.
@property (readonly, nonatomic) NSArray<id<SKPaymentTransactionObserver>> * _Nonnull transactionObservers API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), watchos(7.0, 11.0), visionos(1.0, 2.0));
/// The transactions that aren't finished.
@property (readonly, nonatomic) NSArray<SKPaymentTransaction *> * _Nonnull transactions API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), tvos(9.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Shows the user a new price if they have to agree to it.
- (void)showPriceConsentIfNeeded API_DEPRECATED("No longer supported.", ios(13.4, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
/// Lets the user enter a code for an offer.
- (void)presentCodeRedemptionSheet API_DEPRECATED("No longer supported.", ios(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
@end

/// Decides whether to go on when something changes.
API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKPaymentQueueDelegate <NSObject>
@optional
/// The user's store changed during a transaction. The answer is whether to go on.
- (BOOL)paymentQueue:(nonnull SKPaymentQueue *)paymentQueue shouldContinueTransaction:(nonnull SKPaymentTransaction *)transaction inStorefront:(nonnull SKStorefront *)newStorefront API_DEPRECATED("No longer supported.", ios(13.0, 18.0), tvos(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// A price has gone up. The answer is whether to tell the user now.
- (BOOL)paymentQueueShouldShowPriceConsent:(nonnull SKPaymentQueue *)paymentQueue API_DEPRECATED("No longer supported.", ios(13.4, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
@end

/// Is told of transactions.
API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), tvos(9.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKPaymentTransactionObserver <NSObject>
/// Transactions have a new state.
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue updatedTransactions:(nonnull NSArray<SKPaymentTransaction *> *)transactions;
@optional
/// Transactions were finished.
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue removedTransactions:(nonnull NSArray<SKPaymentTransaction *> *)transactions;
/// What was bought earlier can't be found.
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue restoreCompletedTransactionsFailedWithError:(nonnull NSError *)error API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// All that was bought earlier is in the queue.
- (void)paymentQueueRestoreCompletedTransactionsFinished:(nonnull SKPaymentQueue *)queue API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Downloads have changed.
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue updatedDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// The user chose a product in the store. The answer is whether to buy it now.
- (BOOL)paymentQueue:(nonnull SKPaymentQueue *)queue shouldAddStorePayment:(nonnull SKPayment *)payment forProduct:(nonnull SKProduct *)product __attribute__((swift_name("paymentQueue(_:shouldAddStorePayment:for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// The user's store has changed.
- (void)paymentQueueDidChangeStorefront:(nonnull SKPaymentQueue *)queue API_DEPRECATED("No longer supported.", ios(13.0, 18.0), tvos(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The user no longer has some products, which someone shared with them.
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue didRevokeEntitlementsForProductIdentifiers:(nonnull NSArray<NSString *> *)productIdentifiers __attribute__((swift_name("paymentQueue(_:didRevokeEntitlementsForProductIdentifiers:)"))) API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), watchos(7.0, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
