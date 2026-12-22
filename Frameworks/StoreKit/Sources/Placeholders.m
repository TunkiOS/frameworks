// Placeholder bodies for what StoreKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <StoreKit/StoreKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"BackgroundAssets\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "StoreKit: %s is not implemented\n", name);
    abort();
}

void SKTerminateForInvalidReceipt(void) { Stop(__func__); }

@implementation SKArcadeService
+ (void)registerArcadeAppWithRandomFromLib:(nonnull NSData *)randomFromLib randomFromLibLength:(uint32_t)randomFromLibLength resultHandler:(nonnull void (^)(NSData * _Nullable __strong, uint32_t, NSData * _Nullable __strong, uint32_t, NSError * _Nullable))resultHandler { Stop(__func__); }
+ (void)arcadeSubscriptionStatusWithNonce:(uint64_t)nonce resultHandler:(nonnull void (^)(NSData * _Nullable __strong, uint32_t, NSData * _Nullable __strong, uint32_t, NSError * _Nullable))resultHandler { Stop(__func__); }
+ (void)repairArcadeApp { Stop(__func__); }
@end

@implementation SKCloudServiceController
+ (SKCloudServiceAuthorizationStatus)authorizationStatus { Stop(__func__); }
+ (void)requestAuthorization:(nonnull void (^)(SKCloudServiceAuthorizationStatus))completionHandler { Stop(__func__); }
- (void)requestCapabilitiesWithCompletionHandler:(nonnull void (^)(SKCloudServiceCapability, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)requestStorefrontCountryCodeWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)requestStorefrontIdentifierWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)requestUserTokenForDeveloperToken:(nonnull NSString *)developerToken completionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SKDownload
- (SKDownloadState)state { Stop(__func__); }
- (NSNumber *)contentLength { Stop(__func__); }
- (long long)expectedContentLength { Stop(__func__); }
- (NSString *)contentIdentifier { Stop(__func__); }
- (NSURL *)contentURL { Stop(__func__); }
- (NSString *)contentVersion { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (float)progress { Stop(__func__); }
- (NSTimeInterval)timeRemaining { Stop(__func__); }
- (SKPaymentTransaction *)transaction { Stop(__func__); }
+ (nullable NSURL *)contentURLForProductID:(nonnull NSString *)productID { Stop(__func__); }
+ (void)deleteContentForProductID:(nonnull NSString *)productID { Stop(__func__); }
@end

@implementation SKMutablePayment
- (NSString *)applicationUsername { Stop(__func__); }
- (void)setApplicationUsername:(NSString *)value { Stop(__func__); }
- (SKPaymentDiscount *)paymentDiscount { Stop(__func__); }
- (void)setPaymentDiscount:(SKPaymentDiscount *)value { Stop(__func__); }
- (NSString *)productIdentifier { Stop(__func__); }
- (void)setProductIdentifier:(NSString *)value { Stop(__func__); }
- (NSInteger)quantity { Stop(__func__); }
- (void)setQuantity:(NSInteger)value { Stop(__func__); }
- (NSData *)requestData { Stop(__func__); }
- (void)setRequestData:(NSData *)value { Stop(__func__); }
- (BOOL)simulatesAskToBuyInSandbox { Stop(__func__); }
- (void)setSimulatesAskToBuyInSandbox:(BOOL)value { Stop(__func__); }
@end

@implementation SKPayment
+ (nonnull instancetype)paymentWithProduct:(nonnull SKProduct *)product { Stop(__func__); }
- (NSString *)productIdentifier { Stop(__func__); }
- (NSData *)requestData { Stop(__func__); }
- (NSInteger)quantity { Stop(__func__); }
- (NSString *)applicationUsername { Stop(__func__); }
- (BOOL)simulatesAskToBuyInSandbox { Stop(__func__); }
- (SKPaymentDiscount *)paymentDiscount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SKPaymentDiscount
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier keyIdentifier:(nonnull NSString *)keyIdentifier nonce:(nonnull NSUUID *)nonce signature:(nonnull NSString *)signature timestamp:(nonnull NSNumber *)timestamp { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)keyIdentifier { Stop(__func__); }
- (NSUUID *)nonce { Stop(__func__); }
- (NSString *)signature { Stop(__func__); }
- (NSNumber *)timestamp { Stop(__func__); }
@end

@implementation SKPaymentQueue
- (id<SKPaymentQueueDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SKPaymentQueueDelegate>)value { Stop(__func__); }
- (SKStorefront *)storefront { Stop(__func__); }
+ (nonnull instancetype)defaultQueue { Stop(__func__); }
+ (BOOL)canMakePayments { Stop(__func__); }
- (void)addPayment:(nonnull SKPayment *)payment { Stop(__func__); }
- (void)restoreCompletedTransactions { Stop(__func__); }
- (void)restoreCompletedTransactionsWithApplicationUsername:(nullable NSString *)username { Stop(__func__); }
- (void)finishTransaction:(nonnull SKPaymentTransaction *)transaction { Stop(__func__); }
- (void)startDownloads:(nonnull NSArray<SKDownload *> *)downloads { Stop(__func__); }
- (void)pauseDownloads:(nonnull NSArray<SKDownload *> *)downloads { Stop(__func__); }
- (void)resumeDownloads:(nonnull NSArray<SKDownload *> *)downloads { Stop(__func__); }
- (void)cancelDownloads:(nonnull NSArray<SKDownload *> *)downloads { Stop(__func__); }
- (void)addTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer { Stop(__func__); }
- (void)removeTransactionObserver:(nonnull id<SKPaymentTransactionObserver>)observer { Stop(__func__); }
- (NSArray<id<SKPaymentTransactionObserver>> *)transactionObservers { Stop(__func__); }
- (NSArray<SKPaymentTransaction *> *)transactions { Stop(__func__); }
@end

@implementation SKPaymentTransaction
- (NSError *)error { Stop(__func__); }
- (SKPaymentTransaction *)originalTransaction { Stop(__func__); }
- (SKPayment *)payment { Stop(__func__); }
- (NSArray<SKDownload *> *)downloads { Stop(__func__); }
- (NSDate *)transactionDate { Stop(__func__); }
- (NSString *)transactionIdentifier { Stop(__func__); }
- (SKPaymentTransactionState)transactionState { Stop(__func__); }
@end

@implementation SKProduct
- (NSString *)localizedDescription { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (NSDecimalNumber *)price { Stop(__func__); }
- (NSLocale *)priceLocale { Stop(__func__); }
- (NSString *)productIdentifier { Stop(__func__); }
- (BOOL)isDownloadable { Stop(__func__); }
- (BOOL)downloadable { Stop(__func__); }
- (BOOL)isFamilyShareable { Stop(__func__); }
- (NSArray<NSNumber *> *)contentLengths { Stop(__func__); }
- (NSArray<NSNumber *> *)downloadContentLengths { Stop(__func__); }
- (NSString *)contentVersion { Stop(__func__); }
- (NSString *)downloadContentVersion { Stop(__func__); }
- (SKProductSubscriptionPeriod *)subscriptionPeriod { Stop(__func__); }
- (SKProductDiscount *)introductoryPrice { Stop(__func__); }
- (NSString *)subscriptionGroupIdentifier { Stop(__func__); }
- (NSArray<SKProductDiscount *> *)discounts { Stop(__func__); }
@end

@implementation SKProductDiscount
- (NSDecimalNumber *)price { Stop(__func__); }
- (NSLocale *)priceLocale { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (SKProductSubscriptionPeriod *)subscriptionPeriod { Stop(__func__); }
- (NSUInteger)numberOfPeriods { Stop(__func__); }
- (SKProductDiscountPaymentMode)paymentMode { Stop(__func__); }
- (SKProductDiscountType)type { Stop(__func__); }
@end

@implementation SKProductStorePromotionController
+ (nonnull instancetype)defaultController { Stop(__func__); }
- (void)fetchStorePromotionVisibilityForProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(SKProductStorePromotionVisibility, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)updateStorePromotionVisibility:(SKProductStorePromotionVisibility)promotionVisibility forProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchStorePromotionOrderWithCompletionHandler:(nullable void (^)(NSArray<SKProduct *> * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)updateStorePromotionOrder:(nonnull NSArray<SKProduct *> *)promotionOrder completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SKProductSubscriptionPeriod
- (NSUInteger)numberOfUnits { Stop(__func__); }
- (SKProductPeriodUnit)unit { Stop(__func__); }
@end

@implementation SKProductsRequest
- (nonnull instancetype)initWithProductIdentifiers:(nonnull NSSet<NSString *> *)productIdentifiers { Stop(__func__); }
- (id<SKProductsRequestDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SKProductsRequestDelegate>)value { Stop(__func__); }
@end

@implementation SKProductsResponse
- (NSArray<SKProduct *> *)products { Stop(__func__); }
- (NSArray<NSString *> *)invalidProductIdentifiers { Stop(__func__); }
@end

@implementation SKReceiptRefreshRequest
- (nonnull instancetype)initWithReceiptProperties:(nullable NSDictionary<NSString *,id> *)properties { Stop(__func__); }
- (NSDictionary<NSString *,id> *)receiptProperties { Stop(__func__); }
@end

@implementation SKRequest
- (id<SKRequestDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SKRequestDelegate>)value { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (void)start { Stop(__func__); }
@end

@implementation SKStoreProductViewController
- (id<SKStoreProductViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SKStoreProductViewControllerDelegate>)value { Stop(__func__); }
- (void)loadProductWithParameters:(nonnull NSDictionary<NSString *,id> *)parameters completionBlock:(nullable void (^)(BOOL, NSError * _Nullable))block { Stop(__func__); }
@end

@implementation SKStoreReviewController
+ (void)requestReview { Stop(__func__); }
@end

@implementation SKStorefront
- (NSString *)countryCode { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end
