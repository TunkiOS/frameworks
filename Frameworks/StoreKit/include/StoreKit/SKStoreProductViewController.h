#pragma once
#include <os/availability.h>
#import <StoreKit/StoreKitDefines.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif

@protocol SKStoreProductViewControllerDelegate;
@class SKAdImpression;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos, tvos)
#if TARGET_OS_OSX
/// A view of a product in the store.
@interface SKStoreProductViewController : NSViewController
#else
/// A view of a product in the store.
@interface SKStoreProductViewController : UIViewController
#endif
/// Is told when the user is done.
@property (nonatomic, weak, nullable) id<SKStoreProductViewControllerDelegate> delegate API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(tvos, visionos);
/// Loads a product.
- (void)loadProductWithParameters:(nonnull NSDictionary<NSString *,id> *)parameters completionBlock:(nullable void (^)(BOOL, NSError * _Nullable))block API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos, tvos);
/// Loads a product that an ad was for.
- (void)loadProductWithParameters:(nonnull NSDictionary<NSString *,id> *)parameters impression:(nonnull SKAdImpression *)impression completionBlock:(nullable void (^)(BOOL, NSError * _Nullable))block API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@end

/// Follows a view of a product.
API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos)
@protocol SKStoreProductViewControllerDelegate <NSObject>
@optional
/// The user is done with it. The delegate puts it away.
- (void)productViewControllerDidFinish:(nonnull SKStoreProductViewController *)viewController API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos, tvos);
@end

/// The product's number in the store.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterITunesItemIdentifier API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
/// The product in the program to show first.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterProductIdentifier API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
/// The page to show, if there are several.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterCustomProductPageIdentifier API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(visionos);
/// Who earns if the user buys.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAffiliateToken API_AVAILABLE(ios(8.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
/// The campaign that led to the product.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterCampaignToken API_AVAILABLE(ios(8.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
/// The developer that the campaign belongs to.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterProviderToken API_AVAILABLE(ios(8.3), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
/// The partner that the ad came from.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdvertisingPartnerToken API_AVAILABLE(ios(9.3), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);

#ifdef __cplusplus
}
#endif
