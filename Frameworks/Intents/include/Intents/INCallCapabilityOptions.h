#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INCallCapabilityOptions : NSUInteger;
typedef enum INCallCapabilityOptions INCallCapabilityOptions;

/// The kinds of calls, as a set.
enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INCallCapabilityOptions : NSUInteger {
    /// Audio call.
    INCallCapabilityOptionAudioCall = (1UL << 0),
    /// Video call.
    INCallCapabilityOptionVideoCall = (1UL << 1)
};

#ifdef __cplusplus
}
#endif
