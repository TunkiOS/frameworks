#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INWorkoutGoalUnitType.h>
#import <Intents/INWorkoutLocationType.h>

@class INBooleanResolutionResult;
@class INDoubleResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INWorkoutGoalUnitTypeResolutionResult;
@class INWorkoutLocationTypeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to start workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INStartWorkoutIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithWorkoutName:(nullable INSpeakableString *)workoutName goalValue:(nullable NSNumber *)goalValue workoutGoalUnitType:(INWorkoutGoalUnitType)workoutGoalUnitType workoutLocationType:(INWorkoutLocationType)workoutLocationType isOpenEnded:(nullable NSNumber *)isOpenEnded __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// The workout name.
@property (readonly, copy, atomic, nullable) INSpeakableString *workoutName;
/// The goal value.
@property (readonly, copy, atomic, nullable) NSNumber *goalValue __attribute__((swift_private));
/// The workout goal unit type.
@property (readonly, assign, atomic) INWorkoutGoalUnitType workoutGoalUnitType;
/// The workout location type.
@property (readonly, assign, atomic) INWorkoutLocationType workoutLocationType;
/// Whether there is no goal.
@property (readonly, copy, atomic, nullable) NSNumber *isOpenEnded __attribute__((swift_private));
@end

@class INStartWorkoutIntentResponse;

/// Something that can start workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INStartWorkoutIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleStartWorkout:(nonnull INStartWorkoutIntent *)intent completion:(nonnull void (^)(INStartWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmStartWorkout:(nonnull INStartWorkoutIntent *)intent completion:(nonnull void (^)(INStartWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the workout name, and calls the block with what the app makes of it.
- (void)resolveWorkoutNameForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutName(for:with:)")));
/// Looks at the goal value, and calls the block with what the app makes of it.
- (void)resolveGoalValueForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGoalValue(for:with:)")));
/// Looks at the workout goal unit type, and calls the block with what the app makes of it.
- (void)resolveWorkoutGoalUnitTypeForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INWorkoutGoalUnitTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutGoalUnitType(for:with:)")));
/// Looks at the workout location type, and calls the block with what the app makes of it.
- (void)resolveWorkoutLocationTypeForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INWorkoutLocationTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutLocationType(for:with:)")));
/// Looks at the is open ended, and calls the block with what the app makes of it.
- (void)resolveIsOpenEndedForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveIsOpenEnded(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
