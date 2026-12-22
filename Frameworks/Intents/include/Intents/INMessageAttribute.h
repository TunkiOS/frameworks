#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMessageAttribute : NSInteger;
typedef enum INMessageAttribute INMessageAttribute;

/// How a message can be.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INMessageAttribute : NSInteger {
    /// It isn't known.
    INMessageAttributeUnknown = 0,
    /// Read.
    INMessageAttributeRead,
    /// Unread.
    INMessageAttributeUnread,
    /// Flagged.
    INMessageAttributeFlagged,
    /// Unflagged.
    INMessageAttributeUnflagged,
    /// Played.
    INMessageAttributePlayed API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos)
};

#ifdef __cplusplus
}
#endif
