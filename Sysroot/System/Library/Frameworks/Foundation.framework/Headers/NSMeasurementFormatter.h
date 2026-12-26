/* Measurements as text. See NSMeasurementFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_MEASUREMENTFORMATTER_H
#define _SYSROOT_NS_MEASUREMENTFORMATTER_H

#include <Foundation/NSFormatter.h>
#include <Foundation/NSLocale.h>
#include <Foundation/NSMeasurement.h>
#include <Foundation/NSNumberFormatter.h>
#include <Foundation/NSUnit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, NSMeasurementFormatterUnitOptions) {
    /* The measurement's own unit, not the one the locale prefers, */
    NSMeasurementFormatterUnitOptionsProvidedUnit = 1UL << 0,
    /* the multiple of it that suits the number, */
    NSMeasurementFormatterUnitOptionsNaturalScale = 1UL << 1,
    /* and degrees with no letter after them. */
    NSMeasurementFormatterUnitOptionsTemperatureWithoutUnit = 1UL << 2
} NS_SWIFT_NAME(MeasurementFormatter.UnitOptions);

FOUNDATION_EXPORT NS_SWIFT_NAME(MeasurementFormatter)
@interface NSMeasurementFormatter : NSFormatter <NSSecureCoding>

@property NSMeasurementFormatterUnitOptions unitOptions;
@property NSFormattingUnitStyle unitStyle;
@property (null_resettable, copy) NSLocale *locale;
@property (null_resettable, copy) NSNumberFormatter *numberFormatter;

- (NSString *)stringFromMeasurement:(NSMeasurement *)measurement;
- (NSString *)stringFromUnit:(NSUnit *)unit;

@end

NS_ASSUME_NONNULL_END

#endif
