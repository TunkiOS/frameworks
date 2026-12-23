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

/// Whether the store shows a product.
enum API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos) SKProductStorePromotionVisibility : NSInteger {
    /// As the developer set it.
    SKProductStorePromotionVisibilityDefault,
    /// It does.
    SKProductStorePromotionVisibilityShow,
    /// It doesn't.
    SKProductStorePromotionVisibilityHide
};

/// Decides which products the store shows on this device, and in what order.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos)
@interface SKProductStorePromotionController : NSObject
/// The program's controller.
+ (nonnull instancetype)defaultController;
/// Finds whether the store shows a product.
- (void)fetchStorePromotionVisibilityForProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(SKProductStorePromotionVisibility, NSError * _Nullable))completionHandler __attribute__((swift_async_name("promotionVisibility(for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// Says whether the store shows a product.
- (void)updateStorePromotionVisibility:(SKProductStorePromotionVisibility)promotionVisibility forProduct:(nonnull SKProduct *)product completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("update(storePromotionVisibility:for:completionHandler:)"))) __attribute__((swift_async_name("update(promotionVisibility:for:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// Finds the products that were put in order.
- (void)fetchStorePromotionOrderWithCompletionHandler:(nullable void (^)(NSArray<SKProduct *> * _Nonnull __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("promotionOrder()"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// Puts products in order. None means the usual order.
- (void)updateStorePromotionOrder:(nonnull NSArray<SKProduct *> *)promotionOrder completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("update(storePromotionOrder:completionHandler:)"))) __attribute__((swift_async_name("update(promotionOrder:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(14.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
