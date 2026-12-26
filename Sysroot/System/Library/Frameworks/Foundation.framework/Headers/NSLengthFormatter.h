/* Lengths as text. See NSLengthFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_LENGTHFORMATTER_H
#define _SYSROOT_NS_LENGTHFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSNumberFormatter, NSString;

NS_ASSUME_NONNULL_BEGIN

/* The units' numbers leave room for more of each system. */
typedef NS_ENUM(NSInteger, NSLengthFormatterUnit) {
    NSLengthFormatterUnitMillimeter = 8,
    NSLengthFormatterUnitCentimeter = 9,
    NSLengthFormatterUnitMeter = 11,
    NSLengthFormatterUnitKilometer = 14,
    NSLengthFormatterUnitInch = 0x501,
    NSLengthFormatterUnitFoot = 0x502,
    NSLengthFormatterUnitYard = 0x503,
    NSLengthFormatterUnitMile = 0x504
} NS_SWIFT_NAME(LengthFormatter.Unit);

FOUNDATION_EXPORT NS_SWIFT_NAME(LengthFormatter)
@interface NSLengthFormatter : NSFormatter

@property (null_resettable, copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
/* How tall a person is, which some locales say in other units. */
@property (getter=isForPersonHeightUse) BOOL forPersonHeightUse;

/* A value in a unit, */
- (NSString *)stringFromValue:(double)value unit:(NSLengthFormatterUnit)unit;
- (NSString *)unitStringFromValue:(double)value unit:(NSLengthFormatterUnit)unit;
/* or in meters, put into the unit the locale would use. */
- (NSString *)stringFromMeters:(double)value;
- (NSString *)unitStringFromMeters:(double)value usedUnit:(nullable NSLengthFormatterUnit *)unit;

/* Reading is not supported. */
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END

#endif
