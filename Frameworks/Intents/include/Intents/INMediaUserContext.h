#pragma once
#include <os/availability.h>
#import <Intents/INUserContext.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaUserContextSubscriptionStatus : NSInteger;
typedef enum INMediaUserContextSubscriptionStatus INMediaUserContextSubscriptionStatus;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("INMediaUserContext.SubscriptionStatus"))) INMediaUserContextSubscriptionStatus : NSInteger {
    INMediaUserContextSubscriptionStatusUnknown = 0,
    INMediaUserContextSubscriptionStatusNotSubscribed,
    INMediaUserContextSubscriptionStatusSubscribed
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaUserContext : INUserContext
- (nonnull instancetype)init;
@property (assign, readwrite, atomic) INMediaUserContextSubscriptionStatus subscriptionStatus;
@property (readwrite, copy, atomic, nullable) NSNumber *numberOfLibraryItems __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
