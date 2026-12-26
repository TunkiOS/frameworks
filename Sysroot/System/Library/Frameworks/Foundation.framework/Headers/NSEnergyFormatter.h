/* Energies as text. See NSEnergyFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_ENERGYFORMATTER_H
#define _SYSROOT_NS_ENERGYFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSNumberFormatter, NSString;

NS_ASSUME_NONNULL_BEGIN

/* The units' numbers leave room for more of each system. */
typedef NS_ENUM(NSInteger, NSEnergyFormatterUnit) {
    NSEnergyFormatterUnitJoule = 11,
    NSEnergyFormatterUnitKilojoule = 14,
    NSEnergyFormatterUnitCalorie = 0x701,
    NSEnergyFormatterUnitKilocalorie = 0x702
} NS_SWIFT_NAME(EnergyFormatter.Unit);

FOUNDATION_EXPORT NS_SWIFT_NAME(EnergyFormatter)
@interface NSEnergyFormatter : NSFormatter

@property (null_resettable, copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
/* Of food, where a calorie is a kilocalorie. */
@property (getter=isForFoodEnergyUse) BOOL forFoodEnergyUse;

/* A value in a unit, */
- (NSString *)stringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit;
- (NSString *)unitStringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit;
/* or in joules, put into the unit the locale would use. */
- (NSString *)stringFromJoules:(double)value;
- (NSString *)unitStringFromJoules:(double)value usedUnit:(nullable NSEnergyFormatterUnit *)unit;

/* Reading is not supported. */
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END

#endif
