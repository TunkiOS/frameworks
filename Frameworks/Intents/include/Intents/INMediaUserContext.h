#pragma once
#include <os/availability.h>
#import <Intents/INUserContext.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaUserContextSubscriptionStatus : NSInteger;
typedef enum INMediaUserContextSubscriptionStatus INMediaUserContextSubscriptionStatus;

/// Whether the user has subscribed.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("INMediaUserContext.SubscriptionStatus"))) INMediaUserContextSubscriptionStatus : NSInteger {
    /// It isn't known.
    INMediaUserContextSubscriptionStatusUnknown = 0,
    /// Not subscribed.
    INMediaUserContextSubscriptionStatusNotSubscribed,
    /// Subscribed.
    INMediaUserContextSubscriptionStatusSubscribed
};

/// What an app for music knows of the user.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaUserContext : INUserContext
/// Makes one with nothing in it.
- (nonnull instancetype)init;
/// The subscription status.
@property (assign, readwrite, atomic) INMediaUserContextSubscriptionStatus subscriptionStatus;
/// How many things are in the user's library.
@property (readwrite, copy, atomic, nullable) NSNumber *numberOfLibraryItems __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
