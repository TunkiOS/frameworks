#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INCarSignalOptions : NSUInteger;
typedef enum INCarSignalOptions INCarSignalOptions;

enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INCarSignalOptions : NSUInteger {
    INCarSignalOptionAudible = (1UL << 0),
    INCarSignalOptionVisible = (1UL << 1)
};

#ifdef __cplusplus
}
#endif
