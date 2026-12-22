#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <VideoSubscriberAccount/VSAutoSignInAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos, macCatalyst) __attribute__((swift_private))
@interface VSAutoSignInToken : NSObject <NSSecureCoding>
@property (readonly, nonatomic) VSAutoSignInAuthorization authorization;
@property (readonly, nonatomic, nullable) NSString *value;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
