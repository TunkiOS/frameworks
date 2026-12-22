#pragma once
#include <os/availability.h>
#import <GameController/GCControllerButtonInput.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    /// How many places along a trigger can have a strength of their own.
    GCDualSenseAdaptiveTriggerDiscretePositionCount __attribute__((swift_name("GCDualSenseAdaptiveTrigger.discretePositionCount"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 10
};
enum __attribute__((enum_extensibility(open))) GCDualSenseAdaptiveTriggerMode : NSInteger;
typedef enum GCDualSenseAdaptiveTriggerMode GCDualSenseAdaptiveTriggerMode;

/// How a trigger pushes back.
enum __attribute__((swift_name("GCDualSenseAdaptiveTrigger.Mode"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) GCDualSenseAdaptiveTriggerMode : NSInteger {
    /// Not at all.
    GCDualSenseAdaptiveTriggerModeOff = 0,
    /// From some place on.
    GCDualSenseAdaptiveTriggerModeFeedback = 1,
    /// Between two places, like the trigger of a weapon.
    GCDualSenseAdaptiveTriggerModeWeapon = 2,
    /// It shakes.
    GCDualSenseAdaptiveTriggerModeVibration = 3,
    /// More or less from one place to another.
    GCDualSenseAdaptiveTriggerModeSlopeFeedback API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 4
};
enum __attribute__((enum_extensibility(open))) GCDualSenseAdaptiveTriggerStatus : NSInteger;
typedef enum GCDualSenseAdaptiveTriggerStatus GCDualSenseAdaptiveTriggerStatus;

/// What a trigger does now.
enum __attribute__((swift_name("GCDualSenseAdaptiveTrigger.Status"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) GCDualSenseAdaptiveTriggerStatus : NSInteger {
    /// It isn't known.
    GCDualSenseAdaptiveTriggerStatusUnknown = -1,
    /// It would push back but isn't pressed so far.
    GCDualSenseAdaptiveTriggerStatusFeedbackNoLoad,
    /// It pushes back.
    GCDualSenseAdaptiveTriggerStatusFeedbackLoadApplied,
    /// The weapon can be fired.
    GCDualSenseAdaptiveTriggerStatusWeaponReady,
    /// The weapon is being fired.
    GCDualSenseAdaptiveTriggerStatusWeaponFiring,
    /// The weapon was fired.
    GCDualSenseAdaptiveTriggerStatusWeaponFired,
    /// It would shake but isn't pressed so far.
    GCDualSenseAdaptiveTriggerStatusVibrationNotVibrating,
    /// It shakes.
    GCDualSenseAdaptiveTriggerStatusVibrationIsVibrating,
    /// It isn't pressed up to the first place.
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackReady API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)),
    /// It pushes back.
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackApplyingLoad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)),
    /// It is pressed past the second place.
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackFinished API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
};

/// How strongly a trigger shakes at each place.
typedef struct {
    /// The strengths, from 0 to 1.
    float values[10];
} GCDualSenseAdaptiveTriggerPositionalAmplitudes __attribute__((swift_name("GCDualSenseAdaptiveTrigger.PositionalAmplitudes"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));

/// How strongly a trigger pushes back at each place.
typedef struct {
    /// The strengths, from 0 to 1.
    float values[10];
} GCDualSenseAdaptiveTriggerPositionalResistiveStrengths __attribute__((swift_name("GCDualSenseAdaptiveTrigger.PositionalResistiveStrengths"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));

/// A trigger that can push back.
API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
@interface GCDualSenseAdaptiveTrigger : GCControllerButtonInput
/// How it does.
@property (readonly, nonatomic) GCDualSenseAdaptiveTriggerMode mode;
/// What it does now.
@property (readonly, nonatomic) GCDualSenseAdaptiveTriggerStatus status;
/// Where its arm is, from 0 to 1.
@property (readonly, nonatomic) float armPosition;
/// Makes it push back more or less from one place to another.
- (void)setModeSlopeFeedbackWithStartPosition:(float)startPosition endPosition:(float)endPosition startStrength:(float)startStrength endStrength:(float)endStrength API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeSlopeFeedback(startPosition:endPosition:startStrength:endStrength:)")));
/// Makes it push back from a place on.
- (void)setModeFeedbackWithStartPosition:(float)startPosition resistiveStrength:(float)resistiveStrength;
/// Makes it push back with a strength for each place.
- (void)setModeFeedbackWithResistiveStrengths:(GCDualSenseAdaptiveTriggerPositionalResistiveStrengths)positionalResistiveStrengths API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeFeedback(resistiveStrengths:)")));
/// Makes it push back between two places, like the trigger of a weapon.
- (void)setModeWeaponWithStartPosition:(float)startPosition endPosition:(float)endPosition resistiveStrength:(float)resistiveStrength;
/// Makes it shake from a place on.
- (void)setModeVibrationWithStartPosition:(float)startPosition amplitude:(float)amplitude frequency:(float)frequency;
/// Makes it shake with a strength for each place.
- (void)setModeVibrationWithAmplitudes:(GCDualSenseAdaptiveTriggerPositionalAmplitudes)positionalAmplitudes frequency:(float)frequency API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeVibration(amplitudes:frequency:)")));
/// Makes it move freely.
- (void)setModeOff;
@end

#ifdef __cplusplus
}
#endif
