#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INLocationSearchType : NSInteger;
typedef enum INLocationSearchType INLocationSearchType;

enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INLocationSearchType : NSInteger {
    INLocationSearchTypeUnknown = 0,
    INLocationSearchTypeByLocationTrigger
};

#ifdef __cplusplus
}
#endif
