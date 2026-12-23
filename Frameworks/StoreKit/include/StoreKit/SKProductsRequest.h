#pragma once
#include <os/availability.h>
#import <StoreKit/SKRequest.h>

@class SKProduct;
@class SKProductsRequest;
@class SKProductsResponse;

#ifdef __cplusplus
extern "C" {
#endif

/// Gets the products that were asked for.
API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKProductsRequestDelegate <SKRequestDelegate>
/// The products are here.
- (void)productsRequest:(nonnull SKProductsRequest *)request didReceiveResponse:(nonnull SKProductsResponse *)response;
@end

/// Asks the store about products.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductsRequest : SKRequest {
@private
    id _productsRequestInternal;
}
/// Asks for products by their identifiers.
- (nonnull instancetype)initWithProductIdentifiers:(nonnull NSSet<NSString *> *)productIdentifiers;
/// Gets the answer.
@property (nonatomic, weak, nullable) id<SKProductsRequestDelegate> delegate;
@end

/// What the store knows about products.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductsResponse : NSObject {
@private
    id _internal;
}
/// The products that it knows.
@property (readonly, nonatomic) NSArray<SKProduct *> * _Nonnull products;
/// The identifiers that it doesn't know.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull invalidProductIdentifiers;
@end

#ifdef __cplusplus
}
#endif
