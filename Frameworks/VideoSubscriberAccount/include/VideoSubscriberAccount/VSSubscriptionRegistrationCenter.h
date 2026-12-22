#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

@class VSSubscription;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macCatalyst)
@interface VSSubscriptionRegistrationCenter : NSObject
+ (nonnull VSSubscriptionRegistrationCenter *)defaultSubscriptionRegistrationCenter;
- (void)setCurrentSubscription:(nullable VSSubscription *)currentSubscription;
@end

#ifdef __cplusplus
}
#endif
