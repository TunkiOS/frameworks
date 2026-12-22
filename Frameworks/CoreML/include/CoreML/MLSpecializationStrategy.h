#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLSpecializationStrategy : NSInteger;
typedef enum MLSpecializationStrategy MLSpecializationStrategy;

enum API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private)) MLSpecializationStrategy : NSInteger {
    MLSpecializationStrategyDefault = 0,
    MLSpecializationStrategyFastPrediction = 1
};

#ifdef __cplusplus
}
#endif
