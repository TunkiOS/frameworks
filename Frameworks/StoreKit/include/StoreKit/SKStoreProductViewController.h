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
@interface SKStoreProductViewController : NSViewController
#else
@interface SKStoreProductViewController : UIViewController
#endif
@property (nonatomic, weak, nullable) id<SKStoreProductViewControllerDelegate> delegate API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(tvos, visionos);
- (void)loadProductWithParameters:(nonnull NSDictionary<NSString *,id> *)parameters completionBlock:(nullable void (^)(BOOL, NSError * _Nullable))block API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos, tvos);
- (void)loadProductWithParameters:(nonnull NSDictionary<NSString *,id> *)parameters impression:(nonnull SKAdImpression *)impression completionBlock:(nullable void (^)(BOOL, NSError * _Nullable))block API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@end

API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos)
@protocol SKStoreProductViewControllerDelegate <NSObject>
@optional
- (void)productViewControllerDidFinish:(nonnull SKStoreProductViewController *)viewController API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos, tvos);
@end

__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterITunesItemIdentifier API_AVAILABLE(ios(6.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterProductIdentifier API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterCustomProductPageIdentifier API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAffiliateToken API_AVAILABLE(ios(8.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterCampaignToken API_AVAILABLE(ios(8.0), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterProviderToken API_AVAILABLE(ios(8.3), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdvertisingPartnerToken API_AVAILABLE(ios(9.3), macCatalyst(13.0), macos(11.0)) API_UNAVAILABLE(visionos);

#ifdef __cplusplus
}
#endif
