#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface HKSeriesSample : HKSample
@property (readonly) NSUInteger count;
@end

#ifdef __cplusplus
}
#endif
