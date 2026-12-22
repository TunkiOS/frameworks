#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKMetadata.h>
#import <HealthKit/HKWorkout.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKWorkoutSessionLocationType : NSInteger;
typedef enum HKWorkoutSessionLocationType HKWorkoutSessionLocationType;

enum API_AVAILABLE(ios(10.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKWorkoutSessionLocationType : NSInteger {
    HKWorkoutSessionLocationTypeUnknown = 1,
    HKWorkoutSessionLocationTypeIndoor,
    HKWorkoutSessionLocationTypeOutdoor
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0))
@interface HKWorkoutConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (assign) HKWorkoutActivityType activityType;
@property (assign) HKWorkoutSessionLocationType locationType;
@property (assign) HKWorkoutSwimmingLocationType swimmingLocationType;
@property (copy, nullable) HKQuantity *lapLength;
@end

#ifdef __cplusplus
}
#endif
