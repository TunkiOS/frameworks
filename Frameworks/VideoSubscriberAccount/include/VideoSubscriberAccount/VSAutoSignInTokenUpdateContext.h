#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <VideoSubscriberAccount/VSAutoSignInAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, macCatalyst, visionos) __attribute__((swift_private))
@interface VSAutoSignInTokenUpdateContext : NSObject
@property (readonly, nonatomic) VSAutoSignInAuthorization authorization;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
