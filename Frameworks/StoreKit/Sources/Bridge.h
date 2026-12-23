#import <StoreKit/StoreKit.h>

// What the classes share, and the functions of Bridge.swift.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

static inline NSError *SKStoreError(NSInteger code) { return [NSError errorWithDomain:SKErrorDomain code:code userInfo:nil]; }

/// The numbers and states of transactions. The caller makes sure that it is used by one thread at a time.
extern HIDDEN id SKNewPayments(void) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger SKAddTransaction(id payments);
extern HIDDEN SKPaymentTransactionState SKTransactionState(id payments, NSInteger number);
extern HIDDEN BOOL SKEndTransaction(id payments, NSInteger number, SKPaymentTransactionState state);
/// 0 when the transaction is gone, 1 when it wasn't there and 2 when it hasn't ended.
extern HIDDEN NSInteger SKFinishTransaction(id payments, NSInteger number);

#if !TARGET_OS_OSX
// These are codes of SKANErrorDomain, or -1.
extern HIDDEN NSInteger SKCheckConversionValue(NSInteger value);
extern HIDDEN NSInteger SKChangeImpression(SKAdImpression *impression, BOOL begins);
#endif
