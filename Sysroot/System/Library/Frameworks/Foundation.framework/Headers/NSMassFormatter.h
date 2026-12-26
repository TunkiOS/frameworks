/* Weights as text. See NSMassFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_MASSFORMATTER_H
#define _SYSROOT_NS_MASSFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSNumberFormatter, NSString;

NS_ASSUME_NONNULL_BEGIN

/* The units' numbers leave room for more of each system. */
typedef NS_ENUM(NSInteger, NSMassFormatterUnit) {
    NSMassFormatterUnitGram = 11,
    NSMassFormatterUnitKilogram = 14,
    NSMassFormatterUnitOunce = 0x601,
    NSMassFormatterUnitPound = 0x602,
    NSMassFormatterUnitStone = 0x603
} NS_SWIFT_NAME(MassFormatter.Unit);

FOUNDATION_EXPORT NS_SWIFT_NAME(MassFormatter)
@interface NSMassFormatter : NSFormatter

@property (null_resettable, copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
/* What a person weighs, which some locales say in other units. */
@property (getter=isForPersonMassUse) BOOL forPersonMassUse;

/* A value in a unit, */
- (NSString *)stringFromValue:(double)value unit:(NSMassFormatterUnit)unit;
- (NSString *)unitStringFromValue:(double)value unit:(NSMassFormatterUnit)unit;
/* or in kilograms, put into the unit the locale would use. */
- (NSString *)stringFromKilograms:(double)value;
- (NSString *)unitStringFromKilograms:(double)value usedUnit:(nullable NSMassFormatterUnit *)unit;

/* Reading is not supported. */
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END

#endif
