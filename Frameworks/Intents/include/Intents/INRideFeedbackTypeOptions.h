#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INRideFeedbackTypeOptions : NSUInteger;
typedef enum INRideFeedbackTypeOptions INRideFeedbackTypeOptions;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INRideFeedbackTypeOptions : NSUInteger {
    INRideFeedbackTypeOptionRate = (1UL << 0),
    INRideFeedbackTypeOptionTip = (1UL << 1)
};

#ifdef __cplusplus
}
#endif
