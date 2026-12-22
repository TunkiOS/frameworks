#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMessageReactionType : NSInteger;
typedef enum INMessageReactionType INMessageReactionType;

/// The kinds of answers to a message.
enum API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos) INMessageReactionType : NSInteger {
    /// It isn't known.
    INMessageReactionTypeUnknown = 0,
    /// Emoji.
    INMessageReactionTypeEmoji,
    /// Generic.
    INMessageReactionTypeGeneric
};

#ifdef __cplusplus
}
#endif
