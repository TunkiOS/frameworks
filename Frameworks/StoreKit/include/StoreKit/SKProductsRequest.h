#pragma once
#include <os/availability.h>
#import <StoreKit/SKRequest.h>

@class SKProduct;
@class SKProductsRequest;
@class SKProductsResponse;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKProductsRequestDelegate <SKRequestDelegate>
- (void)productsRequest:(nonnull SKProductsRequest *)request didReceiveResponse:(nonnull SKProductsResponse *)response;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductsRequest : SKRequest {
@private
    id _productsRequestInternal;
}
- (nonnull instancetype)initWithProductIdentifiers:(nonnull NSSet<NSString *> *)productIdentifiers;
@property (nonatomic, weak, nullable) id<SKProductsRequestDelegate> delegate;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductsResponse : NSObject {
@private
    id _internal;
}
@property (readonly, nonatomic) NSArray<SKProduct *> * _Nonnull products;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull invalidProductIdentifiers;
@end

#ifdef __cplusplus
}
#endif
