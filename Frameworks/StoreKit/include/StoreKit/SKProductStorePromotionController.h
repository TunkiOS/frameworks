#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKProduct;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) SKProductStorePromotionVisibility : NSInteger;
typedef enum SKProductStorePromotionVisibility SKProductStorePromotionVisibility;

enum API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos) SKProductStorePromotionVisibility : NSInteger {
    SKProductStorePromotionVisibilityDefault,
    SKProductStorePromotionVisibilityShow,
    SKProductStorePromotionVisibilityHide
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos)
@interface SKProductStorePromotionController : NSObject
+ (nonnull instancetype)defaultController;
- (void)fetchStorePromotionVisibilityForProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(SKProductStorePromotionVisibility, NSError * _Nullable))completionHandler __attribute__((swift_async_name("promotionVisibility(for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)updateStorePromotionVisibility:(SKProductStorePromotionVisibility)promotionVisibility forProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("update(storePromotionVisibility:for:completionHandler:)"))) __attribute__((swift_async_name("update(promotionVisibility:for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)fetchStorePromotionOrderWithCompletionHandler:(nullable void (^)(NSArray<SKProduct *> * _Nonnull __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("promotionOrder()"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)updateStorePromotionOrder:(nonnull NSArray<SKProduct *> *)promotionOrder completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("update(storePromotionOrder:completionHandler:)"))) __attribute__((swift_async_name("update(promotionOrder:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
