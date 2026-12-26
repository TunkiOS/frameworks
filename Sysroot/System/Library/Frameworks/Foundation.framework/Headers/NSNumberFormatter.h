/* Numbers as text, in a locale's way or by a pattern (Unicode Technical
 * Standard 35, part 3). See NSNumberFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_NUMBERFORMATTER_H
#define _SYSROOT_NS_NUMBERFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSError, NSLocale, NSNumber, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What the number is. */
typedef NS_ENUM(NSUInteger, NSNumberFormatterStyle) {
    NSNumberFormatterNoStyle NS_SWIFT_NAME(none) = 0,
    NSNumberFormatterDecimalStyle NS_SWIFT_NAME(decimal) = 1,
    NSNumberFormatterCurrencyStyle NS_SWIFT_NAME(currency) = 2,
    NSNumberFormatterPercentStyle NS_SWIFT_NAME(percent) = 3,
    NSNumberFormatterScientificStyle NS_SWIFT_NAME(scientific) = 4,
    NSNumberFormatterSpellOutStyle NS_SWIFT_NAME(spellOut) = 5,
    NSNumberFormatterOrdinalStyle NS_SWIFT_NAME(ordinal) = 6,
    NSNumberFormatterCurrencyISOCodeStyle NS_SWIFT_NAME(currencyISOCode) = 8,
    NSNumberFormatterCurrencyPluralStyle NS_SWIFT_NAME(currencyPlural) = 9,
    NSNumberFormatterCurrencyAccountingStyle NS_SWIFT_NAME(currencyAccounting) = 10
} NS_SWIFT_NAME(NumberFormatter.Style);

/* Which way a digit too many goes. */
typedef NS_ENUM(NSUInteger, NSNumberFormatterRoundingMode) {
    NSNumberFormatterRoundCeiling NS_SWIFT_NAME(ceiling) = 0,
    NSNumberFormatterRoundFloor NS_SWIFT_NAME(floor) = 1,
    NSNumberFormatterRoundDown NS_SWIFT_NAME(down) = 2,
    NSNumberFormatterRoundUp NS_SWIFT_NAME(up) = 3,
    NSNumberFormatterRoundHalfEven NS_SWIFT_NAME(halfEven) = 4,
    NSNumberFormatterRoundHalfDown NS_SWIFT_NAME(halfDown) = 5,
    NSNumberFormatterRoundHalfUp NS_SWIFT_NAME(halfUp) = 6
} NS_SWIFT_NAME(NumberFormatter.RoundingMode);

/* Where padding goes. */
typedef NS_ENUM(NSUInteger, NSNumberFormatterPadPosition) {
    NSNumberFormatterPadBeforePrefix = 0,
    NSNumberFormatterPadAfterPrefix = 1,
    NSNumberFormatterPadBeforeSuffix = 2,
    NSNumberFormatterPadAfterSuffix = 3
} NS_SWIFT_NAME(NumberFormatter.PadPosition);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(NumberFormatter)
@interface NSNumberFormatter : NSFormatter

- (nullable NSString *)stringFromNumber:(NSNumber *)number;
- (nullable NSNumber *)numberFromString:(NSString *)string;
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
                 range:(inout nullable NSRange *)range
                 error:(out NSError **)error;
+ (NSString *)localizedStringFromNumber:(NSNumber *)number numberStyle:(NSNumberFormatterStyle)style;

@property NSNumberFormatterStyle numberStyle;
@property (null_resettable, copy) NSLocale *locale;
@property (null_resettable, copy) NSString *positiveFormat;
@property (null_resettable, copy) NSString *negativeFormat;
@property NSFormattingContext formattingContext;

/* Symbols, the locale's until others are set. */
@property (null_resettable, copy) NSString *decimalSeparator;
@property (null_resettable, copy) NSString *groupingSeparator;
@property (null_resettable, copy) NSString *currencyDecimalSeparator;
@property (null_resettable, copy) NSString *currencyGroupingSeparator;
@property (null_resettable, copy) NSString *currencyCode;
@property (null_resettable, copy) NSString *currencySymbol;
@property (null_resettable, copy) NSString *internationalCurrencySymbol;
@property (null_resettable, copy) NSString *percentSymbol;
@property (null_resettable, copy) NSString *perMillSymbol;
@property (null_resettable, copy) NSString *minusSign;
@property (null_resettable, copy) NSString *plusSign;
@property (null_resettable, copy) NSString *exponentSymbol;

/* What goes before and after, and in place of what is no number. */
@property (null_resettable, copy) NSString *positivePrefix;
@property (null_resettable, copy) NSString *positiveSuffix;
@property (null_resettable, copy) NSString *negativePrefix;
@property (null_resettable, copy) NSString *negativeSuffix;
@property (nullable, copy) NSString *zeroSymbol;
@property (copy) NSString *nilSymbol;
@property (null_resettable, copy) NSString *notANumberSymbol;
@property (copy) NSString *positiveInfinitySymbol;
@property (copy) NSString *negativeInfinitySymbol;

/* Digits. */
@property NSUInteger minimumIntegerDigits;
@property NSUInteger maximumIntegerDigits;
@property NSUInteger minimumFractionDigits;
@property NSUInteger maximumFractionDigits;
@property BOOL usesSignificantDigits;
@property NSUInteger minimumSignificantDigits;
@property NSUInteger maximumSignificantDigits;
@property BOOL usesGroupingSeparator;
@property NSUInteger groupingSize;
@property NSUInteger secondaryGroupingSize;
@property BOOL alwaysShowsDecimalSeparator;
@property BOOL generatesDecimalNumbers;

/* The number written is the value times the multiplier, rounded. */
@property (nullable, copy) NSNumber *multiplier;
@property NSNumberFormatterRoundingMode roundingMode;
@property (null_resettable, copy) NSNumber *roundingIncrement;

@property NSUInteger formatWidth;
@property (null_resettable, copy) NSString *paddingCharacter;
@property NSNumberFormatterPadPosition paddingPosition;

/* Reading: what is let through. */
@property (getter=isLenient) BOOL lenient;
@property (nullable, copy) NSNumber *minimum;
@property (nullable, copy) NSNumber *maximum;
@property BOOL allowsFloats;
@property (getter=isPartialStringValidationEnabled) BOOL partialStringValidationEnabled;

@end

NS_ASSUME_NONNULL_END

#endif
