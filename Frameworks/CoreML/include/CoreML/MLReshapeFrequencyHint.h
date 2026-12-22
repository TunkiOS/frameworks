#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLReshapeFrequencyHint : NSInteger;
typedef enum MLReshapeFrequencyHint MLReshapeFrequencyHint;

enum API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4)) __attribute__((swift_private)) MLReshapeFrequencyHint : NSInteger {
    MLReshapeFrequencyHintFrequent = 0,
    MLReshapeFrequencyHintInfrequent = 1
};

#ifdef __cplusplus
}
#endif
