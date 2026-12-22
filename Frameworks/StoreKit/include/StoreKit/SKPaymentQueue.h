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

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentQueue : NSObject {
@private
    id _internal;
}
@property (atomic, weak, nullable) id<SKPaymentQueueDelegate> delegate API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, atomic, nullable) SKStorefront *storefront API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
+ (nonnull instancetype)defaultQueue;
+ (BOOL)canMakePayments API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)addPayment:(nonnull SKPayment *)payment API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)restoreCompletedTransactions API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)restoreCompletedTransactionsWithApplicationUsername:(nullable NSString *)username API_DEPRECATED("No longer supported.", ios(7.0, 18.0), tvos(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)finishTransaction:(nonnull SKPaymentTransaction *)transaction API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)startDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
- (void)pauseDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
- (void)resumeDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
- (void)cancelDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
- (void)addTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) __attribute__((swift_name("add(_:)")));
- (void)removeTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) __attribute__((swift_name("remove(_:)")));
@property (readonly, nonatomic) NSArray<id<SKPaymentTransactionObserver>> * _Nonnull transactionObservers API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), watchos(7.0, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) NSArray<SKPaymentTransaction *> * _Nonnull transactions API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), tvos(9.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)showPriceConsentIfNeeded API_DEPRECATED("No longer supported.", ios(13.4, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
- (void)presentCodeRedemptionSheet API_DEPRECATED("No longer supported.", ios(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
@end

API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKPaymentQueueDelegate <NSObject>
@optional
- (BOOL)paymentQueue:(nonnull SKPaymentQueue *)paymentQueue shouldContinueTransaction:(nonnull SKPaymentTransaction *)transaction inStorefront:(nonnull SKStorefront *)newStorefront API_DEPRECATED("No longer supported.", ios(13.0, 18.0), tvos(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (BOOL)paymentQueueShouldShowPriceConsent:(nonnull SKPaymentQueue *)paymentQueue API_DEPRECATED("No longer supported.", ios(13.4, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, macos, watchos);
@end

API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), tvos(9.0, 18.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKPaymentTransactionObserver <NSObject>
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue updatedTransactions:(nonnull NSArray<SKPaymentTransaction *> *)transactions;
@optional
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue removedTransactions:(nonnull NSArray<SKPaymentTransaction *> *)transactions;
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue restoreCompletedTransactionsFailedWithError:(nonnull NSError *)error API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)paymentQueueRestoreCompletedTransactionsFinished:(nonnull SKPaymentQueue *)queue API_DEPRECATED("No longer supported.", ios(3.0, 18.0), tvos(9.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue updatedDownloads:(nonnull NSArray<SKDownload *> *)downloads API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
- (BOOL)paymentQueue:(nonnull SKPaymentQueue *)queue shouldAddStorePayment:(nonnull SKPayment *)payment forProduct:(nonnull SKProduct *)product __attribute__((swift_name("paymentQueue(_:shouldAddStorePayment:for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)paymentQueueDidChangeStorefront:(nonnull SKPaymentQueue *)queue API_DEPRECATED("No longer supported.", ios(13.0, 18.0), tvos(13.0, 18.0), macos(10.15, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
- (void)paymentQueue:(nonnull SKPaymentQueue *)queue didRevokeEntitlementsForProductIdentifiers:(nonnull NSArray<NSString *> *)productIdentifiers __attribute__((swift_name("paymentQueue(_:didRevokeEntitlementsForProductIdentifiers:)"))) API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), watchos(7.0, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
