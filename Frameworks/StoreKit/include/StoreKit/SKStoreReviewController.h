#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#if TARGET_OS_IOS
#import <UIKit/UIKit.h>
#endif
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for reviews.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0), macos(10.14, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos)
@interface SKStoreReviewController : NSObject
/// Asks the user for a review, if this is a good time.
+ (void)requestReview API_DEPRECATED("No longer supported.", ios(10.3, 14.0), macos(10.14, 15.0)) API_UNAVAILABLE(visionos, watchos, tvos);
#if TARGET_OS_IOS
/// Asks for a review of the app in a scene.
+ (void)requestReviewInScene:(nonnull UIWindowScene *)windowScene API_DEPRECATED("No longer supported.", ios(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR;
#endif
@end

#ifdef __cplusplus
}
#endif
