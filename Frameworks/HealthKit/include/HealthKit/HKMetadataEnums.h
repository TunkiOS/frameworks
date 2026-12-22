#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKAppleECGAlgorithmVersion : NSInteger;
typedef enum HKAppleECGAlgorithmVersion HKAppleECGAlgorithmVersion;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) HKAppleECGAlgorithmVersion : NSInteger {
    HKAppleECGAlgorithmVersion1 = 1,
    HKAppleECGAlgorithmVersion2 API_AVAILABLE(ios(14.3), watchos(7.2), macCatalyst(14.3), macos(13.0))
};
enum __attribute__((enum_extensibility(open))) HKBloodGlucoseMealTime : NSInteger;
typedef enum HKBloodGlucoseMealTime HKBloodGlucoseMealTime;

enum API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0)) HKBloodGlucoseMealTime : NSInteger {
    HKBloodGlucoseMealTimePreprandial = 1,
    HKBloodGlucoseMealTimePostprandial
};
enum __attribute__((enum_extensibility(open))) HKBodyTemperatureSensorLocation : NSInteger;
typedef enum HKBodyTemperatureSensorLocation HKBodyTemperatureSensorLocation;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKBodyTemperatureSensorLocation : NSInteger {
    HKBodyTemperatureSensorLocationOther = 0,
    HKBodyTemperatureSensorLocationArmpit,
    HKBodyTemperatureSensorLocationBody,
    HKBodyTemperatureSensorLocationEar,
    HKBodyTemperatureSensorLocationFinger,
    HKBodyTemperatureSensorLocationGastroIntestinal,
    HKBodyTemperatureSensorLocationMouth,
    HKBodyTemperatureSensorLocationRectum,
    HKBodyTemperatureSensorLocationToe,
    HKBodyTemperatureSensorLocationEarDrum,
    HKBodyTemperatureSensorLocationTemporalArtery,
    HKBodyTemperatureSensorLocationForehead
};
enum __attribute__((enum_extensibility(open))) HKCyclingFunctionalThresholdPowerTestType : NSInteger;
typedef enum HKCyclingFunctionalThresholdPowerTestType HKCyclingFunctionalThresholdPowerTestType;

enum API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)) HKCyclingFunctionalThresholdPowerTestType : NSInteger {
    HKCyclingFunctionalThresholdPowerTestTypeMaxExercise60Minute = 1,
    HKCyclingFunctionalThresholdPowerTestTypeMaxExercise20Minute,
    HKCyclingFunctionalThresholdPowerTestTypeRampTest,
    HKCyclingFunctionalThresholdPowerTestTypePredictionExercise
};
enum __attribute__((enum_extensibility(open))) HKDevicePlacementSide : NSInteger;
typedef enum HKDevicePlacementSide HKDevicePlacementSide;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) HKDevicePlacementSide : NSInteger {
    HKDevicePlacementSideUnknown = 0,
    HKDevicePlacementSideLeft,
    HKDevicePlacementSideRight,
    HKDevicePlacementSideCentral
};
enum __attribute__((enum_extensibility(open))) HKHeartRateMotionContext : NSInteger;
typedef enum HKHeartRateMotionContext HKHeartRateMotionContext;

enum API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0)) HKHeartRateMotionContext : NSInteger {
    HKHeartRateMotionContextNotSet = 0,
    HKHeartRateMotionContextSedentary,
    HKHeartRateMotionContextActive
};
enum __attribute__((enum_extensibility(open))) HKHeartRateRecoveryTestType : NSInteger;
typedef enum HKHeartRateRecoveryTestType HKHeartRateRecoveryTestType;

enum API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) HKHeartRateRecoveryTestType : NSInteger {
    HKHeartRateRecoveryTestTypeMaxExercise = 1,
    HKHeartRateRecoveryTestTypePredictionSubMaxExercise,
    HKHeartRateRecoveryTestTypePredictionNonExercise,
    HKHeartRateRecoveryTestTypeStepTest API_AVAILABLE(ios(27.2), watchos(27.2), macCatalyst(27.2), macos(27.2))
};
enum __attribute__((enum_extensibility(open))) HKHeartRateSensorLocation : NSInteger;
typedef enum HKHeartRateSensorLocation HKHeartRateSensorLocation;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKHeartRateSensorLocation : NSInteger {
    HKHeartRateSensorLocationOther = 0,
    HKHeartRateSensorLocationChest,
    HKHeartRateSensorLocationWrist,
    HKHeartRateSensorLocationFinger,
    HKHeartRateSensorLocationHand,
    HKHeartRateSensorLocationEarLobe,
    HKHeartRateSensorLocationFoot
};
enum __attribute__((enum_extensibility(open))) HKInsulinDeliveryReason : NSInteger;
typedef enum HKInsulinDeliveryReason HKInsulinDeliveryReason;

enum API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0)) HKInsulinDeliveryReason : NSInteger {
    HKInsulinDeliveryReasonBasal = 1,
    HKInsulinDeliveryReasonBolus
};
enum __attribute__((enum_extensibility(open))) HKPhysicalEffortEstimationType : NSInteger;
typedef enum HKPhysicalEffortEstimationType HKPhysicalEffortEstimationType;

enum API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)) HKPhysicalEffortEstimationType : NSInteger {
    HKPhysicalEffortEstimationTypeActivityLookup = 1,
    HKPhysicalEffortEstimationTypeDeviceSensed
};
enum __attribute__((enum_extensibility(open))) HKSwimmingStrokeStyle : NSInteger;
typedef enum HKSwimmingStrokeStyle HKSwimmingStrokeStyle;

enum API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)) HKSwimmingStrokeStyle : NSInteger {
    HKSwimmingStrokeStyleUnknown = 0,
    HKSwimmingStrokeStyleMixed,
    HKSwimmingStrokeStyleFreestyle,
    HKSwimmingStrokeStyleBackstroke,
    HKSwimmingStrokeStyleBreaststroke,
    HKSwimmingStrokeStyleButterfly,
    HKSwimmingStrokeStyleKickboard API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
};
enum __attribute__((enum_extensibility(open))) HKUserMotionContext : NSInteger;
typedef enum HKUserMotionContext HKUserMotionContext;

enum API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) HKUserMotionContext : NSInteger {
    HKUserMotionContextNotSet = 0,
    HKUserMotionContextStationary,
    HKUserMotionContextActive
};
enum __attribute__((enum_extensibility(open))) HKVO2MaxTestType : NSInteger;
typedef enum HKVO2MaxTestType HKVO2MaxTestType;

enum API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0)) HKVO2MaxTestType : NSInteger {
    HKVO2MaxTestTypeMaxExercise = 1,
    HKVO2MaxTestTypePredictionSubMaxExercise,
    HKVO2MaxTestTypePredictionNonExercise,
    HKVO2MaxTestTypePredictionStepTest API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0))
};
enum __attribute__((enum_extensibility(open))) HKWaterSalinity : NSInteger;
typedef enum HKWaterSalinity HKWaterSalinity;

enum API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)) HKWaterSalinity : NSInteger {
    HKWaterSalinityFreshWater = 1,
    HKWaterSalinitySaltWater
};
enum __attribute__((enum_extensibility(open))) HKWeatherCondition : NSInteger;
typedef enum HKWeatherCondition HKWeatherCondition;

enum API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)) HKWeatherCondition : NSInteger {
    HKWeatherConditionNone = 0,
    HKWeatherConditionClear,
    HKWeatherConditionFair,
    HKWeatherConditionPartlyCloudy,
    HKWeatherConditionMostlyCloudy,
    HKWeatherConditionCloudy,
    HKWeatherConditionFoggy,
    HKWeatherConditionHaze,
    HKWeatherConditionWindy,
    HKWeatherConditionBlustery,
    HKWeatherConditionSmoky,
    HKWeatherConditionDust,
    HKWeatherConditionSnow,
    HKWeatherConditionHail,
    HKWeatherConditionSleet,
    HKWeatherConditionFreezingDrizzle,
    HKWeatherConditionFreezingRain,
    HKWeatherConditionMixedRainAndHail,
    HKWeatherConditionMixedRainAndSnow,
    HKWeatherConditionMixedRainAndSleet,
    HKWeatherConditionMixedSnowAndSleet,
    HKWeatherConditionDrizzle,
    HKWeatherConditionScatteredShowers,
    HKWeatherConditionShowers,
    HKWeatherConditionThunderstorms,
    HKWeatherConditionTropicalStorm,
    HKWeatherConditionHurricane,
    HKWeatherConditionTornado
};
enum __attribute__((enum_extensibility(open))) HKWorkoutSwimmingLocationType : NSInteger;
typedef enum HKWorkoutSwimmingLocationType HKWorkoutSwimmingLocationType;

enum API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)) HKWorkoutSwimmingLocationType : NSInteger {
    HKWorkoutSwimmingLocationTypeUnknown = 0,
    HKWorkoutSwimmingLocationTypePool,
    HKWorkoutSwimmingLocationTypeOpenWater
};

#ifdef __cplusplus
}
#endif
