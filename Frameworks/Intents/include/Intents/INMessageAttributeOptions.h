#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INMessageAttributeOptions : NSUInteger;
typedef enum INMessageAttributeOptions INMessageAttributeOptions;

/// How a message can be, as a set.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INMessageAttributeOptions : NSUInteger {
    /// Read.
    INMessageAttributeOptionRead = (1UL << 0),
    /// Unread.
    INMessageAttributeOptionUnread = (1UL << 1),
    /// Flagged.
    INMessageAttributeOptionFlagged = (1UL << 2),
    /// Unflagged.
    INMessageAttributeOptionUnflagged = (1UL << 3),
    /// Played.
    INMessageAttributeOptionPlayed API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos) = (1UL << 4)
};

#ifdef __cplusplus
}
#endif
