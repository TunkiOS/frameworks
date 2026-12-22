#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallCapability : NSInteger;
typedef enum INCallCapability INCallCapability;

/// The kinds of calls.
enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INCallCapability : NSInteger {
    /// It isn't known.
    INCallCapabilityUnknown = 0,
    /// Audio call.
    INCallCapabilityAudioCall,
    /// Video call.
    INCallCapabilityVideoCall
};

#ifdef __cplusplus
}
#endif
