#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKUnit : NSObject <NSSecureCoding, NSCopying>
@property (readonly, strong) NSString * _Nonnull unitString;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)unitFromString:(nonnull NSString *)string;
+ (nonnull instancetype)unitFromMassFormatterUnit:(NSMassFormatterUnit)massFormatterUnit;
+ (NSMassFormatterUnit)massFormatterUnitFromUnit:(nonnull HKUnit *)unit;
+ (nonnull instancetype)unitFromLengthFormatterUnit:(NSLengthFormatterUnit)lengthFormatterUnit;
+ (NSLengthFormatterUnit)lengthFormatterUnitFromUnit:(nonnull HKUnit *)unit;
+ (nonnull instancetype)unitFromEnergyFormatterUnit:(NSEnergyFormatterUnit)energyFormatterUnit;
+ (NSEnergyFormatterUnit)energyFormatterUnitFromUnit:(nonnull HKUnit *)unit;
- (BOOL)isNull;
@end

enum __attribute__((enum_extensibility(open))) HKMetricPrefix : NSInteger;
typedef enum HKMetricPrefix HKMetricPrefix;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKMetricPrefix : NSInteger {
    HKMetricPrefixNone = 0,
    HKMetricPrefixFemto API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0)) = 13,
    HKMetricPrefixPico = 1,
    HKMetricPrefixNano = 2,
    HKMetricPrefixMicro = 3,
    HKMetricPrefixMilli = 4,
    HKMetricPrefixCenti = 5,
    HKMetricPrefixDeci = 6,
    HKMetricPrefixDeca = 7,
    HKMetricPrefixHecto = 8,
    HKMetricPrefixKilo = 9,
    HKMetricPrefixMega = 10,
    HKMetricPrefixGiga = 11,
    HKMetricPrefixTera = 12
};

@interface HKUnit(Mass)
+ (nonnull instancetype)gramUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)gramUnit;
+ (nonnull instancetype)ounceUnit;
+ (nonnull instancetype)poundUnit;
+ (nonnull instancetype)stoneUnit;
+ (nonnull instancetype)moleUnitWithMetricPrefix:(HKMetricPrefix)prefix molarMass:(double)gramsPerMole;
+ (nonnull instancetype)moleUnitWithMolarMass:(double)gramsPerMole;
@end

@interface HKUnit(Length)
+ (nonnull instancetype)meterUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)meterUnit;
+ (nonnull instancetype)inchUnit;
+ (nonnull instancetype)footUnit;
+ (nonnull instancetype)yardUnit API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)mileUnit;
@end

@interface HKUnit(Volume)
+ (nonnull instancetype)literUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)literUnit;
+ (nonnull instancetype)fluidOunceUSUnit;
+ (nonnull instancetype)fluidOunceImperialUnit;
+ (nonnull instancetype)pintUSUnit;
+ (nonnull instancetype)pintImperialUnit;
+ (nonnull instancetype)cupUSUnit API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)cupImperialUnit API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
@end

@interface HKUnit(Pressure)
+ (nonnull instancetype)pascalUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)pascalUnit;
+ (nonnull instancetype)millimeterOfMercuryUnit;
+ (nonnull instancetype)centimeterOfWaterUnit;
+ (nonnull instancetype)atmosphereUnit;
+ (nonnull instancetype)decibelAWeightedSoundPressureLevelUnit API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)inchesOfMercuryUnit API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
@end

@interface HKUnit(Time)
+ (nonnull instancetype)secondUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)secondUnit;
+ (nonnull instancetype)minuteUnit;
+ (nonnull instancetype)hourUnit;
+ (nonnull instancetype)dayUnit;
@end

@interface HKUnit(Energy)
+ (nonnull instancetype)jouleUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)jouleUnit;
+ (nonnull instancetype)kilocalorieUnit;
+ (nonnull instancetype)smallCalorieUnit API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)largeCalorieUnit API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)calorieUnit API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(2.0, 4.0));
@end

@interface HKUnit(Temperature)
+ (nonnull instancetype)degreeCelsiusUnit;
+ (nonnull instancetype)degreeFahrenheitUnit;
+ (nonnull instancetype)kelvinUnit;
@end

@interface HKUnit(Conductance)
+ (nonnull instancetype)siemenUnitWithMetricPrefix:(HKMetricPrefix)prefix;
+ (nonnull instancetype)siemenUnit;
@end

@interface HKUnit(Pharmacology)
+ (nonnull instancetype)internationalUnit __attribute__((swift_name("internationalUnit()"))) API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
@end

@interface HKUnit(Scalar)
+ (nonnull instancetype)countUnit;
+ (nonnull instancetype)percentUnit;
@end

@interface HKUnit(HearingSensitivity)
+ (nonnull instancetype)decibelHearingLevelUnit API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
@end

@interface HKUnit(Math)
- (nonnull HKUnit *)unitMultipliedByUnit:(nonnull HKUnit *)unit;
- (nonnull HKUnit *)unitDividedByUnit:(nonnull HKUnit *)unit;
- (nonnull HKUnit *)unitRaisedToPower:(NSInteger)power;
- (nonnull HKUnit *)reciprocalUnit;
@end

@interface HKUnit(Frequency)
+ (nonnull instancetype)hertzUnitWithMetricPrefix:(HKMetricPrefix)prefix API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
+ (nonnull instancetype)hertzUnit API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
@end

@interface HKUnit(ElectricPotentialDifference)
+ (nonnull instancetype)voltUnitWithMetricPrefix:(HKMetricPrefix)prefix API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
+ (nonnull instancetype)voltUnit API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
@end

@interface HKUnit(Power)
+ (nonnull instancetype)wattUnitWithMetricPrefix:(HKMetricPrefix)prefix API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)wattUnit API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
@end

@interface HKUnit(OpticalPower)
+ (nonnull instancetype)diopterUnit API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)prismDiopterUnit API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
@end

@interface HKUnit(Angle)
+ (nonnull instancetype)radianAngleUnitWithMetricPrefix:(HKMetricPrefix)prefix API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)radianAngleUnit API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)degreeAngleUnit API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
@end

@interface HKUnit(Illuminance)
+ (nonnull instancetype)luxUnitWithMetricPrefix:(HKMetricPrefix)prefix API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0));
+ (nonnull instancetype)luxUnit API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0));
@end

@interface HKUnit(UnitLess)
+ (nonnull instancetype)appleEffortScoreUnit API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0));
@end

#define HKUnitMolarMassBloodGlucose (180.15588000005408)

#ifdef __cplusplus
}
#endif
