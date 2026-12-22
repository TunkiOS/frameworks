#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

typedef NSString *SRSensor __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SRSensor SRSensorAmbientLightSensor API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorAccelerometer API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorRotationRate API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorVisits API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorPedometerData API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorDeviceUsageReport API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorMessagesUsageReport API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorPhoneUsageReport API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorOnWristState API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorKeyboardMetrics API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorSiriSpeechMetrics API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorTelephonySpeechMetrics API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorAmbientPressure API_AVAILABLE(ios(15.4)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorMediaEvents API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorWristTemperature API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorHeartRate API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorFaceMetrics API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorOdometer API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorElectrocardiogram API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorPhotoplethysmogram API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorAcousticSettings API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorSleepSessions API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorHeadphoneMotion API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern const SRSensor SRSensorHeadphoneSettings API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);

#ifdef __cplusplus
}
#endif
