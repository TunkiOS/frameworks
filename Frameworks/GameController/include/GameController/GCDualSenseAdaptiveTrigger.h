#pragma once
#include <os/availability.h>
#import <GameController/GCControllerButtonInput.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    GCDualSenseAdaptiveTriggerDiscretePositionCount __attribute__((swift_name("GCDualSenseAdaptiveTrigger.discretePositionCount"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 10
};
enum __attribute__((enum_extensibility(open))) GCDualSenseAdaptiveTriggerMode : NSInteger;
typedef enum GCDualSenseAdaptiveTriggerMode GCDualSenseAdaptiveTriggerMode;

enum __attribute__((swift_name("GCDualSenseAdaptiveTrigger.Mode"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) GCDualSenseAdaptiveTriggerMode : NSInteger {
    GCDualSenseAdaptiveTriggerModeOff = 0,
    GCDualSenseAdaptiveTriggerModeFeedback = 1,
    GCDualSenseAdaptiveTriggerModeWeapon = 2,
    GCDualSenseAdaptiveTriggerModeVibration = 3,
    GCDualSenseAdaptiveTriggerModeSlopeFeedback API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 4
};
enum __attribute__((enum_extensibility(open))) GCDualSenseAdaptiveTriggerStatus : NSInteger;
typedef enum GCDualSenseAdaptiveTriggerStatus GCDualSenseAdaptiveTriggerStatus;

enum __attribute__((swift_name("GCDualSenseAdaptiveTrigger.Status"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) GCDualSenseAdaptiveTriggerStatus : NSInteger {
    GCDualSenseAdaptiveTriggerStatusUnknown = -1,
    GCDualSenseAdaptiveTriggerStatusFeedbackNoLoad,
    GCDualSenseAdaptiveTriggerStatusFeedbackLoadApplied,
    GCDualSenseAdaptiveTriggerStatusWeaponReady,
    GCDualSenseAdaptiveTriggerStatusWeaponFiring,
    GCDualSenseAdaptiveTriggerStatusWeaponFired,
    GCDualSenseAdaptiveTriggerStatusVibrationNotVibrating,
    GCDualSenseAdaptiveTriggerStatusVibrationIsVibrating,
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackReady API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)),
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackApplyingLoad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)),
    GCDualSenseAdaptiveTriggerStatusSlopeFeedbackFinished API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
};

typedef struct {
    float values[10];
} GCDualSenseAdaptiveTriggerPositionalAmplitudes __attribute__((swift_name("GCDualSenseAdaptiveTrigger.PositionalAmplitudes"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));

typedef struct {
    float values[10];
} GCDualSenseAdaptiveTriggerPositionalResistiveStrengths __attribute__((swift_name("GCDualSenseAdaptiveTrigger.PositionalResistiveStrengths"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));

API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
@interface GCDualSenseAdaptiveTrigger : GCControllerButtonInput
@property (readonly, nonatomic) GCDualSenseAdaptiveTriggerMode mode;
@property (readonly, nonatomic) GCDualSenseAdaptiveTriggerStatus status;
@property (readonly, nonatomic) float armPosition;
- (void)setModeSlopeFeedbackWithStartPosition:(float)startPosition endPosition:(float)endPosition startStrength:(float)startStrength endStrength:(float)endStrength API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeSlopeFeedback(startPosition:endPosition:startStrength:endStrength:)")));
- (void)setModeFeedbackWithStartPosition:(float)startPosition resistiveStrength:(float)resistiveStrength;
- (void)setModeFeedbackWithResistiveStrengths:(GCDualSenseAdaptiveTriggerPositionalResistiveStrengths)positionalResistiveStrengths API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeFeedback(resistiveStrengths:)")));
- (void)setModeWeaponWithStartPosition:(float)startPosition endPosition:(float)endPosition resistiveStrength:(float)resistiveStrength;
- (void)setModeVibrationWithStartPosition:(float)startPosition amplitude:(float)amplitude frequency:(float)frequency;
- (void)setModeVibrationWithAmplitudes:(GCDualSenseAdaptiveTriggerPositionalAmplitudes)positionalAmplitudes frequency:(float)frequency API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("setModeVibration(amplitudes:frequency:)")));
- (void)setModeOff;
@end

#ifdef __cplusplus
}
#endif
