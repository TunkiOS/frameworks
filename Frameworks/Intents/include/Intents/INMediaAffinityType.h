#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaAffinityType : NSInteger;
typedef enum INMediaAffinityType INMediaAffinityType;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaAffinityType : NSInteger {
    INMediaAffinityTypeUnknown = 0,
    INMediaAffinityTypeLike,
    INMediaAffinityTypeDislike
};

#ifdef __cplusplus
}
#endif
