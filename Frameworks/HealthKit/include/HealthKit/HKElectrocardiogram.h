#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKElectrocardiogramLead : NSInteger;
typedef enum HKElectrocardiogramLead HKElectrocardiogramLead;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("HKElectrocardiogram.Lead"))) HKElectrocardiogramLead : NSInteger {
    HKElectrocardiogramLeadAppleWatchSimilarToLeadI = 1
};
enum __attribute__((enum_extensibility(open))) HKElectrocardiogramClassification : NSInteger;
typedef enum HKElectrocardiogramClassification HKElectrocardiogramClassification;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("HKElectrocardiogram.Classification"))) HKElectrocardiogramClassification : NSInteger {
    HKElectrocardiogramClassificationNotSet = 0,
    HKElectrocardiogramClassificationSinusRhythm,
    HKElectrocardiogramClassificationAtrialFibrillation,
    HKElectrocardiogramClassificationInconclusiveLowHeartRate,
    HKElectrocardiogramClassificationInconclusiveHighHeartRate,
    HKElectrocardiogramClassificationInconclusivePoorReading,
    HKElectrocardiogramClassificationInconclusiveOther,
    HKElectrocardiogramClassificationUnrecognized = 100
};
enum __attribute__((enum_extensibility(open))) HKElectrocardiogramSymptomsStatus : NSInteger;
typedef enum HKElectrocardiogramSymptomsStatus HKElectrocardiogramSymptomsStatus;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("HKElectrocardiogram.SymptomsStatus"))) HKElectrocardiogramSymptomsStatus : NSInteger {
    HKElectrocardiogramSymptomsStatusNotSet = 0,
    HKElectrocardiogramSymptomsStatusNone = 1,
    HKElectrocardiogramSymptomsStatusPresent = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0))
@interface HKElectrocardiogram : HKSample
@property (readonly, assign, nonatomic) NSInteger numberOfVoltageMeasurements;
@property (readonly, copy, nonatomic, nullable) HKQuantity *samplingFrequency;
@property (readonly, assign, nonatomic) HKElectrocardiogramClassification classification;
@property (readonly, copy, nonatomic, nullable) HKQuantity *averageHeartRate;
@property (readonly, assign, nonatomic) HKElectrocardiogramSymptomsStatus symptomsStatus;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathAverageHeartRate API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathECGClassification API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathECGSymptomsStatus API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));

#ifdef __cplusplus
}
#endif
