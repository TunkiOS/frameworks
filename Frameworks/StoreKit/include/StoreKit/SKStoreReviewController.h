#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0), macos(10.14, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos)
@interface SKStoreReviewController : NSObject
+ (void)requestReview API_DEPRECATED("No longer supported.", ios(10.3, 14.0), macos(10.14, 15.0)) API_UNAVAILABLE(visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
