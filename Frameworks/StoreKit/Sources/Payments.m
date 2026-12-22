#import "Bridge.h"

// Payments, which can't be made here, and the queue that they fail in.

static BOOL Same(id one, id other) { return one == other || [one isEqual:other]; }

@implementation SKPayment {
    // SKMutablePayment sets these.
    @package
    NSString *_productIdentifier, *_applicationUsername;
    NSData *_requestData;
    NSInteger _quantity;
    BOOL _simulatesAskToBuyInSandbox;
    SKPaymentDiscount *_paymentDiscount;
}
@synthesize productIdentifier = _productIdentifier, applicationUsername = _applicationUsername, requestData = _requestData, quantity = _quantity,
    simulatesAskToBuyInSandbox = _simulatesAskToBuyInSandbox, paymentDiscount = _paymentDiscount;

- (instancetype)init {
    if ((self = [super init])) _quantity = 1;
    return self;
}
+ (instancetype)paymentWithProduct:(SKProduct *)product {
    SKPayment *payment = [self new];
    payment->_productIdentifier = [product.productIdentifier copy];
    return payment;
}
#if !TARGET_OS_OSX
+ (id)paymentWithProductIdentifier:(NSString *)identifier {
    SKPayment *payment = [self new];
    payment->_productIdentifier = [identifier copy];
    return payment;
}
#endif

- (id)copyTo:(SKPayment *)copy {
    copy->_productIdentifier = _productIdentifier;
    copy->_applicationUsername = _applicationUsername;
    copy->_requestData = _requestData;
    copy->_quantity = _quantity;
    copy->_simulatesAskToBuyInSandbox = _simulatesAskToBuyInSandbox;
    copy->_paymentDiscount = _paymentDiscount;
    return copy;
}
- (id)copyWithZone:(NSZone *)zone { return [self copyTo:[SKPayment new]]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self copyTo:[SKMutablePayment new]]; }

/// QUIRK: a payment equals one with the same values, also when only one of them can change. Observed on macOS 27.0; the test is
/// "payments" in Tests/main.swift.
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:SKPayment.class]) return NO;
    SKPayment *other = object;
    return _quantity == other->_quantity && _simulatesAskToBuyInSandbox == other->_simulatesAskToBuyInSandbox && Same(_productIdentifier, other->_productIdentifier)
        && Same(_applicationUsername, other->_applicationUsername) && Same(_requestData, other->_requestData) && Same(_paymentDiscount, other->_paymentDiscount);
}
- (NSUInteger)hash { return _productIdentifier.hash ^ (NSUInteger)_quantity; }
@end

@implementation SKMutablePayment
@dynamic productIdentifier, applicationUsername, requestData, quantity, simulatesAskToBuyInSandbox, paymentDiscount;
- (void)setProductIdentifier:(NSString *)value { _productIdentifier = [value copy]; }
- (void)setApplicationUsername:(NSString *)value { _applicationUsername = [value copy]; }
- (void)setRequestData:(NSData *)value { _requestData = [value copy]; }
- (void)setQuantity:(NSInteger)value { _quantity = value; }
- (void)setSimulatesAskToBuyInSandbox:(BOOL)value { _simulatesAskToBuyInSandbox = value; }
- (void)setPaymentDiscount:(SKPaymentDiscount *)value { _paymentDiscount = value; }
@end

/// It never changes, so that a copy is the discount itself.
@interface SKPaymentDiscount () <NSCopying>
@end
@implementation SKPaymentDiscount
- (instancetype)initWithIdentifier:(NSString *)identifier keyIdentifier:(NSString *)keyIdentifier nonce:(NSUUID *)nonce signature:(NSString *)signature
                         timestamp:(NSNumber *)timestamp {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _keyIdentifier = [keyIdentifier copy];
        _nonce = [nonce copy];
        _signature = [signature copy];
        _timestamp = [timestamp copy];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@interface SKPaymentTransaction ()
- (instancetype)initWithPayment:(SKPayment *)payment number:(NSInteger)number payments:(id)payments;
@property (readonly, nonatomic) NSInteger number;
@property (readwrite, nonatomic, nullable) NSError *error;
@end

@implementation SKPaymentTransaction {
    id _payments;
    SKPaymentTransactionState _finalState;
}

- (instancetype)initWithPayment:(SKPayment *)payment number:(NSInteger)number payments:(id)payments {
    if ((self = [super init])) {
        _payment = [payment copy];
        _number = number;
        _payments = payments;
    }
    return self;
}

/// The state stays when the queue has forgotten the transaction.
- (SKPaymentTransactionState)transactionState {
    if (!_payments) return _finalState;
    @synchronized(_payments) { return SKTransactionState(_payments, _number); }
}
- (void)leaveWithState:(SKPaymentTransactionState)state {
    _finalState = state;
    _payments = nil;
}

- (NSArray<SKDownload *> *)downloads { return @[]; }
#if !TARGET_OS_OSX
- (NSData *)transactionReceipt { return nil; }
#endif
@end

/// Observers are told on the main queue.
@implementation SKPaymentQueue {
    // It has the states, and is what the queue is locked with.
    id _payments;
    NSMutableArray<SKPaymentTransaction *> *_transactions;
    NSPointerArray *_observers;
}

+ (instancetype)defaultQueue {
    static SKPaymentQueue *queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = [self new]; });
    return queue;
}
- (instancetype)init {
    if ((self = [super init])) {
        _payments = SKNewPayments();
        _transactions = [NSMutableArray array];
        _observers = [NSPointerArray weakObjectsPointerArray];
    }
    return self;
}

+ (BOOL)canMakePayments { return NO; }
- (SKStorefront *)storefront { return nil; }

// MARK: Observers

- (NSArray<id<SKPaymentTransactionObserver>> *)transactionObservers { @synchronized(_payments) { return _observers.allObjects; } }
- (void)addTransactionObserver:(id<SKPaymentTransactionObserver>)observer {
    @synchronized(_payments) {
        if (observer && ![_observers.allObjects containsObject:observer]) [_observers addPointer:(__bridge void *)observer];
    }
}
- (void)removeTransactionObserver:(id<SKPaymentTransactionObserver>)observer {
    @synchronized(_payments) {
        for (NSUInteger index = _observers.count; index-- > 0;) {
            if ([_observers pointerAtIndex:index] == (__bridge void *)observer) [_observers removePointerAtIndex:index];
        }
    }
}

- (void)tell:(SEL)method body:(void (^)(id<SKPaymentTransactionObserver> observer))body {
    dispatch_async(dispatch_get_main_queue(), ^{
        for (id<SKPaymentTransactionObserver> observer in self.transactionObservers) {
            if ([observer respondsToSelector:method]) body(observer);
        }
    });
}
- (void)tellUpdated:(SKPaymentTransaction *)transaction {
    [self tell:@selector(paymentQueue:updatedTransactions:) body:^(id<SKPaymentTransactionObserver> observer) { [observer paymentQueue:self updatedTransactions:@[transaction]]; }];
}

// MARK: Transactions

- (NSArray<SKPaymentTransaction *> *)transactions { @synchronized(_payments) { return [_transactions copy]; } }

/// The payment fails, as none are allowed.
- (void)addPayment:(SKPayment *)payment {
    if (!payment.productIdentifier) [NSException raise:NSInvalidArgumentException format:@"A payment needs a product identifier."];
    SKPaymentTransaction *transaction;
    @synchronized(_payments) {
        transaction = [[SKPaymentTransaction alloc] initWithPayment:payment number:SKAddTransaction(_payments) payments:_payments];
        [_transactions addObject:transaction];
    }
    [self tellUpdated:transaction];
    dispatch_async(dispatch_get_main_queue(), ^{
        @synchronized(self->_payments) {
            transaction.error = SKStoreError(SKErrorPaymentNotAllowed);
            SKEndTransaction(self->_payments, transaction.number, SKPaymentTransactionStateFailed);
        }
        [self tellUpdated:transaction];
    });
}

- (void)finishTransaction:(SKPaymentTransaction *)transaction {
    if (!transaction) return;
    NSInteger result;
    @synchronized(_payments) {
        SKPaymentTransactionState state = transaction.transactionState;
        result = SKFinishTransaction(_payments, transaction.number);
        if (result == 0) {
            [transaction leaveWithState:state];
            [_transactions removeObject:transaction];
        }
    }
    if (result == 2) [NSException raise:NSInvalidArgumentException format:@"A transaction that is purchasing can't be finished."];
    if (result) return;
    [self tell:@selector(paymentQueue:removedTransactions:) body:^(id<SKPaymentTransactionObserver> observer) { [observer paymentQueue:self removedTransactions:@[transaction]]; }];
}

/// There is nothing to restore.
- (void)restoreCompletedTransactions {
    [self tell:@selector(paymentQueueRestoreCompletedTransactionsFinished:) body:^(id<SKPaymentTransactionObserver> observer) { [observer paymentQueueRestoreCompletedTransactionsFinished:self]; }];
}
- (void)restoreCompletedTransactionsWithApplicationUsername:(NSString *)username { [self restoreCompletedTransactions]; }

// No product has downloads.
- (void)startDownloads:(NSArray<SKDownload *> *)downloads {}
- (void)pauseDownloads:(NSArray<SKDownload *> *)downloads {}
- (void)resumeDownloads:(NSArray<SKDownload *> *)downloads {}
- (void)cancelDownloads:(NSArray<SKDownload *> *)downloads {}

#if !TARGET_OS_OSX
// There is nothing to show.
- (void)showPriceConsentIfNeeded {}
- (void)presentCodeRedemptionSheet {}
#endif
@end
