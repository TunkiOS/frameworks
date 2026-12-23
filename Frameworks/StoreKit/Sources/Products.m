#import "Bridge.h"
#include <stdlib.h>

// Requests to the store and what it sells. There is no store, so that no product exists.

@implementation SKRequest {
    BOOL _isCancelled;
}

- (void)start {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self->_isCancelled) [self answer:self.delegate];
    });
}
- (void)cancel { _isCancelled = YES; }

/// What the request tells its delegate. By default it failed.
- (void)answer:(id<SKRequestDelegate>)delegate {
    if ([delegate respondsToSelector:@selector(request:didFailWithError:)]) [delegate request:self didFailWithError:SKStoreError(SKErrorClientInvalid)];
}
@end

@interface SKProductsResponse ()
@property (readwrite, nonatomic) NSArray<SKProduct *> *products;
@property (readwrite, nonatomic) NSArray<NSString *> *invalidProductIdentifiers;
@end
@implementation SKProductsResponse
@end

@implementation SKProductsRequest {
    NSSet<NSString *> *_identifiers;
}
@dynamic delegate;

- (instancetype)initWithProductIdentifiers:(NSSet<NSString *> *)productIdentifiers {
    if ((self = [super init])) _identifiers = [productIdentifiers copy];
    return self;
}

/// No identifier is one of a product.
- (void)answer:(id<SKProductsRequestDelegate>)delegate {
    SKProductsResponse *response = [SKProductsResponse new];
    response.products = @[];
    response.invalidProductIdentifiers = [_identifiers.allObjects sortedArrayUsingSelector:@selector(compare:)] ?: @[];
    if ([delegate respondsToSelector:@selector(productsRequest:didReceiveResponse:)]) [delegate productsRequest:self didReceiveResponse:response];
    if ([delegate respondsToSelector:@selector(requestDidFinish:)]) [delegate requestDidFinish:self];
}
@end

@implementation SKReceiptRefreshRequest
- (instancetype)initWithReceiptProperties:(NSDictionary<NSString *, id> *)properties {
    if ((self = [super init])) _properties = [properties copy];
    return self;
}
- (NSDictionary<NSString *, id> *)receiptProperties { return _properties; }
@end

/// Ends the program with the status that asks for a new receipt.
void SKTerminateForInvalidReceipt(void) { exit(173); }

// Only a store makes these with values.

@implementation SKProduct
- (BOOL)downloadable { return self.isDownloadable; }
@end
@implementation SKProductDiscount
@end
@implementation SKProductSubscriptionPeriod
@end
@implementation SKStorefront
@end

@implementation SKDownload
#if !TARGET_OS_OSX
- (SKDownloadState)downloadState { return SKDownloadStateWaiting; }
#endif
- (NSTimeInterval)timeRemaining { return SKDownloadTimeRemainingUnknown; }
/// Nothing was downloaded.
+ (NSURL *)contentURLForProductID:(NSString *)productID { return nil; }
+ (void)deleteContentForProductID:(NSString *)productID {}
@end

/// Remembers what the app chose for as long as it runs. Nothing shows the products.
@implementation SKProductStorePromotionController {
    NSMutableDictionary<NSString *, NSNumber *> *_visibilities;
    NSArray<SKProduct *> *_order;
}

+ (instancetype)defaultController {
    static SKProductStorePromotionController *controller;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ controller = [self new]; });
    return controller;
}
- (instancetype)init {
    if ((self = [super init])) {
        _visibilities = [NSMutableDictionary dictionary];
        _order = @[];
    }
    return self;
}

- (void)fetchStorePromotionVisibilityForProduct:(SKProduct *)product completionHandler:(void (^)(SKProductStorePromotionVisibility, NSError *))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler([self->_visibilities[product.productIdentifier ?: @""] integerValue], nil); });
}
- (void)updateStorePromotionVisibility:(SKProductStorePromotionVisibility)promotionVisibility forProduct:(SKProduct *)product
                     completionHandler:(void (^)(NSError *))completionHandler {
    dispatch_async(dispatch_get_main_queue(), ^{
        self->_visibilities[product.productIdentifier ?: @""] = @(promotionVisibility);
        if (completionHandler) completionHandler(nil);
    });
}
- (void)fetchStorePromotionOrderWithCompletionHandler:(void (^)(NSArray<SKProduct *> *, NSError *))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(self->_order, nil); });
}
- (void)updateStorePromotionOrder:(NSArray<SKProduct *> *)promotionOrder completionHandler:(void (^)(NSError *))completionHandler {
    NSArray *order = [promotionOrder copy];
    dispatch_async(dispatch_get_main_queue(), ^{
        self->_order = order;
        if (completionHandler) completionHandler(nil);
    });
}
@end
