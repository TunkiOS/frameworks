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

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INStartWorkoutIntent : INIntent
- (nonnull instancetype)initWithWorkoutName:(nullable INSpeakableString *)workoutName goalValue:(nullable NSNumber *)goalValue workoutGoalUnitType:(INWorkoutGoalUnitType)workoutGoalUnitType workoutLocationType:(INWorkoutLocationType)workoutLocationType isOpenEnded:(nullable NSNumber *)isOpenEnded __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) INSpeakableString *workoutName;
@property (readonly, copy, atomic, nullable) NSNumber *goalValue __attribute__((swift_private));
@property (readonly, assign, atomic) INWorkoutGoalUnitType workoutGoalUnitType;
@property (readonly, assign, atomic) INWorkoutLocationType workoutLocationType;
@property (readonly, copy, atomic, nullable) NSNumber *isOpenEnded __attribute__((swift_private));
@end

@class INStartWorkoutIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INStartWorkoutIntentHandling <NSObject>
- (void)handleStartWorkout:(nonnull INStartWorkoutIntent *)intent completion:(nonnull void (^)(INStartWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmStartWorkout:(nonnull INStartWorkoutIntent *)intent completion:(nonnull void (^)(INStartWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveWorkoutNameForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutName(for:with:)")));
- (void)resolveGoalValueForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGoalValue(for:with:)")));
- (void)resolveWorkoutGoalUnitTypeForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INWorkoutGoalUnitTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutGoalUnitType(for:with:)")));
- (void)resolveWorkoutLocationTypeForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INWorkoutLocationTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutLocationType(for:with:)")));
- (void)resolveIsOpenEndedForStartWorkout:(nonnull INStartWorkoutIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveIsOpenEnded(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
