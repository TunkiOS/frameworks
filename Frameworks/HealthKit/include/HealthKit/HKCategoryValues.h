#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKCategoryValue : NSInteger;
typedef enum HKCategoryValue HKCategoryValue;

enum API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKCategoryValue : NSInteger {
    HKCategoryValueNotApplicable = 0
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueAppetiteChanges : NSInteger;
typedef enum HKCategoryValueAppetiteChanges HKCategoryValueAppetiteChanges;

enum API_AVAILABLE(ios(13.6), watchos(7.0), macCatalyst(13.6), macos(13.0)) HKCategoryValueAppetiteChanges : NSInteger {
    HKCategoryValueAppetiteChangesUnspecified = 0,
    HKCategoryValueAppetiteChangesNoChange = 1,
    HKCategoryValueAppetiteChangesDecreased = 2,
    HKCategoryValueAppetiteChangesIncreased = 3
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueAppleStandHour : NSInteger;
typedef enum HKCategoryValueAppleStandHour HKCategoryValueAppleStandHour;

enum API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKCategoryValueAppleStandHour : NSInteger {
    HKCategoryValueAppleStandHourStood = 0,
    HKCategoryValueAppleStandHourIdle = 1
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueAppleWalkingSteadinessEvent : NSInteger;
typedef enum HKCategoryValueAppleWalkingSteadinessEvent HKCategoryValueAppleWalkingSteadinessEvent;

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) HKCategoryValueAppleWalkingSteadinessEvent : NSInteger {
    HKCategoryValueAppleWalkingSteadinessEventInitialLow = 1,
    HKCategoryValueAppleWalkingSteadinessEventInitialVeryLow = 2,
    HKCategoryValueAppleWalkingSteadinessEventRepeatLow = 3,
    HKCategoryValueAppleWalkingSteadinessEventRepeatVeryLow = 4
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueCervicalMucusQuality : NSInteger;
typedef enum HKCategoryValueCervicalMucusQuality HKCategoryValueCervicalMucusQuality;

enum API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKCategoryValueCervicalMucusQuality : NSInteger {
    HKCategoryValueCervicalMucusQualityDry = 1,
    HKCategoryValueCervicalMucusQualitySticky = 2,
    HKCategoryValueCervicalMucusQualityCreamy = 3,
    HKCategoryValueCervicalMucusQualityWatery = 4,
    HKCategoryValueCervicalMucusQualityEggWhite = 5
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueContraceptive : NSInteger;
typedef enum HKCategoryValueContraceptive HKCategoryValueContraceptive;

enum API_AVAILABLE(ios(14.3), watchos(7.2), macCatalyst(14.3), macos(13.0)) HKCategoryValueContraceptive : NSInteger {
    HKCategoryValueContraceptiveUnspecified = 1,
    HKCategoryValueContraceptiveImplant = 2,
    HKCategoryValueContraceptiveInjection = 3,
    HKCategoryValueContraceptiveIntrauterineDevice = 4,
    HKCategoryValueContraceptiveIntravaginalRing = 5,
    HKCategoryValueContraceptiveOral = 6,
    HKCategoryValueContraceptivePatch = 7
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueEnvironmentalAudioExposureEvent : NSInteger;
typedef enum HKCategoryValueEnvironmentalAudioExposureEvent HKCategoryValueEnvironmentalAudioExposureEvent;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) HKCategoryValueEnvironmentalAudioExposureEvent : NSInteger {
    HKCategoryValueEnvironmentalAudioExposureEventMomentaryLimit = 1
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueHeadphoneAudioExposureEvent : NSInteger;
typedef enum HKCategoryValueHeadphoneAudioExposureEvent HKCategoryValueHeadphoneAudioExposureEvent;

enum API_AVAILABLE(ios(14.2), watchos(7.1), macCatalyst(14.2), macos(13.0)) HKCategoryValueHeadphoneAudioExposureEvent : NSInteger {
    HKCategoryValueHeadphoneAudioExposureEventSevenDayLimit = 1
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueLowCardioFitnessEvent : NSInteger;
typedef enum HKCategoryValueLowCardioFitnessEvent HKCategoryValueLowCardioFitnessEvent;

enum API_AVAILABLE(ios(14.3), watchos(7.2), macCatalyst(14.3), macos(13.0)) HKCategoryValueLowCardioFitnessEvent : NSInteger {
    HKCategoryValueLowCardioFitnessEventLowFitness = 1
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueMenopausalState : NSInteger;
typedef enum HKCategoryValueMenopausalState HKCategoryValueMenopausalState;

enum API_AVAILABLE(ios(27.0), watchos(27.0), macCatalyst(27.0), macos(27.0), visionos(27.0)) HKCategoryValueMenopausalState : NSInteger {
    HKCategoryValueMenopausalStateMenopause = 1,
    HKCategoryValueMenopausalStatePerimenopause = 2,
    HKCategoryValueMenopausalStateNone = 3
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueMenstrualFlow : NSInteger;
typedef enum HKCategoryValueMenstrualFlow HKCategoryValueMenstrualFlow;

enum API_DEPRECATED("No longer supported.", ios(9.0, 18.0), watchos(2.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0), visionos(1.0, 2.0)) HKCategoryValueMenstrualFlow : NSInteger {
    HKCategoryValueMenstrualFlowUnspecified = 1,
    HKCategoryValueMenstrualFlowLight = 2,
    HKCategoryValueMenstrualFlowMedium = 3,
    HKCategoryValueMenstrualFlowHeavy = 4,
    HKCategoryValueMenstrualFlowNone API_DEPRECATED("No longer supported.", ios(12.0, 18.0), watchos(5.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0), visionos(1.0, 2.0)) = 5
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueOvulationTestResult : NSInteger;
typedef enum HKCategoryValueOvulationTestResult HKCategoryValueOvulationTestResult;

enum API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKCategoryValueOvulationTestResult : NSInteger {
    HKCategoryValueOvulationTestResultNegative = 1,
    HKCategoryValueOvulationTestResultLuteinizingHormoneSurge API_AVAILABLE(ios(13.0), watchos(6.0)) = 2,
    HKCategoryValueOvulationTestResultPositive API_DEPRECATED("No longer supported.", ios(9.0, 13.0), watchos(2.0, 6.0)) = HKCategoryValueOvulationTestResultLuteinizingHormoneSurge,
    HKCategoryValueOvulationTestResultIndeterminate = 3,
    HKCategoryValueOvulationTestResultEstrogenSurge API_AVAILABLE(ios(13.0), watchos(6.0)) = 4
};
enum __attribute__((enum_extensibility(open))) HKCategoryValuePregnancyTestResult : NSInteger;
typedef enum HKCategoryValuePregnancyTestResult HKCategoryValuePregnancyTestResult;

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) HKCategoryValuePregnancyTestResult : NSInteger {
    HKCategoryValuePregnancyTestResultNegative = 1,
    HKCategoryValuePregnancyTestResultPositive = 2,
    HKCategoryValuePregnancyTestResultIndeterminate = 3
};
enum __attribute__((enum_extensibility(open))) HKCategoryValuePresence : NSInteger;
typedef enum HKCategoryValuePresence HKCategoryValuePresence;

enum API_AVAILABLE(ios(13.6), watchos(7.0), macCatalyst(13.6), macos(13.0)) HKCategoryValuePresence : NSInteger {
    HKCategoryValuePresencePresent = 0,
    HKCategoryValuePresenceNotPresent = 1
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueProgesteroneTestResult : NSInteger;
typedef enum HKCategoryValueProgesteroneTestResult HKCategoryValueProgesteroneTestResult;

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) HKCategoryValueProgesteroneTestResult : NSInteger {
    HKCategoryValueProgesteroneTestResultNegative = 1,
    HKCategoryValueProgesteroneTestResultPositive = 2,
    HKCategoryValueProgesteroneTestResultIndeterminate = 3
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueSeverity : NSInteger;
typedef enum HKCategoryValueSeverity HKCategoryValueSeverity;

enum API_AVAILABLE(ios(13.6), watchos(7.0), macCatalyst(13.6), macos(13.0)) HKCategoryValueSeverity : NSInteger {
    HKCategoryValueSeverityUnspecified = 0,
    HKCategoryValueSeverityNotPresent = 1,
    HKCategoryValueSeverityMild = 2,
    HKCategoryValueSeverityModerate = 3,
    HKCategoryValueSeveritySevere = 4
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueSleepAnalysis : NSInteger;
typedef enum HKCategoryValueSleepAnalysis HKCategoryValueSleepAnalysis;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKCategoryValueSleepAnalysis : NSInteger {
    HKCategoryValueSleepAnalysisInBed = 0,
    HKCategoryValueSleepAnalysisAsleepUnspecified API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) = 1,
    HKCategoryValueSleepAnalysisAsleep API_DEPRECATED("No longer supported.", ios(8.0, 16.0), watchos(2.0, 9.0), macCatalyst(13.0, 16.0), macos(13.0, 13.0)) = HKCategoryValueSleepAnalysisAsleepUnspecified,
    HKCategoryValueSleepAnalysisAwake API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)) = 2,
    HKCategoryValueSleepAnalysisAsleepCore API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) = 3,
    HKCategoryValueSleepAnalysisAsleepDeep API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) = 4,
    HKCategoryValueSleepAnalysisAsleepREM API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) = 5
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueVaginalBleeding : NSInteger;
typedef enum HKCategoryValueVaginalBleeding HKCategoryValueVaginalBleeding;

enum API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKCategoryValueVaginalBleeding : NSInteger {
    HKCategoryValueVaginalBleedingUnspecified = 1,
    HKCategoryValueVaginalBleedingLight = 2,
    HKCategoryValueVaginalBleedingMedium = 3,
    HKCategoryValueVaginalBleedingHeavy = 4,
    HKCategoryValueVaginalBleedingNone = 5
};
enum __attribute__((enum_extensibility(open))) HKCategoryValueAudioExposureEvent : NSInteger;
typedef enum HKCategoryValueAudioExposureEvent HKCategoryValueAudioExposureEvent;

enum API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) HKCategoryValueAudioExposureEvent : NSInteger {
    HKCategoryValueAudioExposureEventLoudEnvironment API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) = 1
};

#ifdef __cplusplus
}
#endif
