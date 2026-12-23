#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

/// The kinds of workouts.
typedef NSString *INWorkoutNameIdentifier __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The workout run.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierRun __attribute__((swift_name("INWorkoutNameIdentifier.run"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout sit.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierSit __attribute__((swift_name("INWorkoutNameIdentifier.sit"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout steps.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierSteps __attribute__((swift_name("INWorkoutNameIdentifier.steps"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout stand.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierStand __attribute__((swift_name("INWorkoutNameIdentifier.stand"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout move.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierMove __attribute__((swift_name("INWorkoutNameIdentifier.move"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout walk.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierWalk __attribute__((swift_name("INWorkoutNameIdentifier.walk"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout yoga.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierYoga __attribute__((swift_name("INWorkoutNameIdentifier.yoga"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout dance.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierDance __attribute__((swift_name("INWorkoutNameIdentifier.dance"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout crosstraining.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierCrosstraining __attribute__((swift_name("INWorkoutNameIdentifier.crosstraining"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout elliptical.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierElliptical __attribute__((swift_name("INWorkoutNameIdentifier.elliptical"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout rower.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierRower __attribute__((swift_name("INWorkoutNameIdentifier.rower"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout cycle.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierCycle __attribute__((swift_name("INWorkoutNameIdentifier.cycle"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout stairs.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierStairs __attribute__((swift_name("INWorkoutNameIdentifier.stairs"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout other.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierOther __attribute__((swift_name("INWorkoutNameIdentifier.other"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout indoorrun.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierIndoorrun __attribute__((swift_name("INWorkoutNameIdentifier.indoorrun"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout indoorcycle.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierIndoorcycle __attribute__((swift_name("INWorkoutNameIdentifier.indoorcycle"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout indoorwalk.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierIndoorwalk __attribute__((swift_name("INWorkoutNameIdentifier.indoorwalk"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout exercise.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierExercise __attribute__((swift_name("INWorkoutNameIdentifier.exercise"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The workout hike.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierHike __attribute__((swift_name("INWorkoutNameIdentifier.hike"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos);
/// The workout high intensity interval training.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierHighIntensityIntervalTraining __attribute__((swift_name("INWorkoutNameIdentifier.highIntensityIntervalTraining"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos);
/// The workout swim.
__attribute__((visibility("default"))) extern const INWorkoutNameIdentifier INWorkoutNameIdentifierSwim __attribute__((swift_name("INWorkoutNameIdentifier.swim"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
}
#endif
