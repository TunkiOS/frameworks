#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INIntent.h>

@class INInteraction;

/// Requests in activities.
@interface NSUserActivity(IntentsAdditions)
/// The request the app was opened for, or nil.
@property (readonly, atomic, nullable) INInteraction *interaction API_AVAILABLE(ios(10.0), macos(12.0), tvos(14.0), watchos(3.2));
/// The suggested invocation phrase.
@property (readwrite, copy, atomic, nullable) NSString *suggestedInvocationPhrase API_AVAILABLE(ios(12.0), macos(12.0), watchos(5.0)) API_UNAVAILABLE(tvos);
/// The shortcut availability.
@property (assign, readwrite, atomic) INShortcutAvailabilityOptions shortcutAvailability API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@end
