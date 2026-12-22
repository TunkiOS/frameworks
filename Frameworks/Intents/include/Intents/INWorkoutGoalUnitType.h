#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INWorkoutGoalUnitType : NSInteger;
typedef enum INWorkoutGoalUnitType INWorkoutGoalUnitType;

/// What a goal can be measured in.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INWorkoutGoalUnitType : NSInteger {
    /// It isn't known.
    INWorkoutGoalUnitTypeUnknown = 0,
    /// Inch.
    INWorkoutGoalUnitTypeInch,
    /// Meter.
    INWorkoutGoalUnitTypeMeter,
    /// Foot.
    INWorkoutGoalUnitTypeFoot,
    /// Mile.
    INWorkoutGoalUnitTypeMile,
    /// Yard.
    INWorkoutGoalUnitTypeYard,
    /// Second.
    INWorkoutGoalUnitTypeSecond,
    /// Minute.
    INWorkoutGoalUnitTypeMinute,
    /// Hour.
    INWorkoutGoalUnitTypeHour,
    /// Joule.
    INWorkoutGoalUnitTypeJoule,
    /// Kilo calorie.
    INWorkoutGoalUnitTypeKiloCalorie
};

#ifdef __cplusplus
}
#endif
