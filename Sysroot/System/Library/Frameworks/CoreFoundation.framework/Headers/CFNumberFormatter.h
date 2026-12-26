/* Numbers as text, and back, in a locale's way. See "CFNumberFormatter" in
 * Apple's Core Foundation documentation; formats are written as in Unicode
 * Technical Standard 35. */
#ifndef _SYSROOT_CF_NUMBERFORMATTER_H
#define _SYSROOT_CF_NUMBERFORMATTER_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFNumber.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFNumberFormatter;
typedef struct __CFNumberFormatter *CFNumberFormatterRef;

/* The locale's formats. */
typedef CF_ENUM(CFIndex, CFNumberFormatterStyle) {
    kCFNumberFormatterNoStyle = 0,
    kCFNumberFormatterDecimalStyle = 1,
    kCFNumberFormatterCurrencyStyle = 2,
    kCFNumberFormatterPercentStyle = 3,
    kCFNumberFormatterScientificStyle = 4,
    kCFNumberFormatterSpellOutStyle = 5,
    kCFNumberFormatterOrdinalStyle = 6,
    kCFNumberFormatterCurrencyISOCodeStyle = 8,
    kCFNumberFormatterCurrencyPluralStyle = 9,
    kCFNumberFormatterCurrencyAccountingStyle = 10
};

/* A formatter, and what it was made with. Its format can be another. */
CF_EXPORT CFTypeID CFNumberFormatterGetTypeID(void);
CF_EXPORT CFNumberFormatterRef CFNumberFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale,
                                                       CFNumberFormatterStyle style);
CF_EXPORT CFLocaleRef CFNumberFormatterGetLocale(CFNumberFormatterRef formatter);
CF_EXPORT CFNumberFormatterStyle CFNumberFormatterGetStyle(CFNumberFormatterRef formatter);
CF_EXPORT CFStringRef CFNumberFormatterGetFormat(CFNumberFormatterRef formatter);
CF_EXPORT void CFNumberFormatterSetFormat(CFNumberFormatterRef formatter, CFStringRef format);

/* To text, and from it: the range says where to read, and then where the
 * number was. */
CF_EXPORT CFStringRef CFNumberFormatterCreateStringWithNumber(CFAllocatorRef allocator,
                                                              CFNumberFormatterRef formatter, CFNumberRef number);
CF_EXPORT CFStringRef CFNumberFormatterCreateStringWithValue(CFAllocatorRef allocator,
                                                             CFNumberFormatterRef formatter, CFNumberType type,
                                                             const void *value);
typedef CF_OPTIONS(CFOptionFlags, CFNumberFormatterOptionFlags) {
    kCFNumberFormatterParseIntegersOnly = 1UL << 0
};
CF_EXPORT CFNumberRef CFNumberFormatterCreateNumberFromString(CFAllocatorRef allocator,
                                                              CFNumberFormatterRef formatter, CFStringRef string,
                                                              CFRange *range, CFOptionFlags options);
CF_EXPORT Boolean CFNumberFormatterGetValueFromString(CFNumberFormatterRef formatter, CFStringRef string,
                                                      CFRange *range, CFNumberType type, void *value);

/* Properties, by key. */
typedef CFStringRef CFNumberFormatterKey CF_STRING_ENUM;
CF_EXPORT CFTypeRef CFNumberFormatterCopyProperty(CFNumberFormatterRef formatter, CFNumberFormatterKey key);
CF_EXPORT void CFNumberFormatterSetProperty(CFNumberFormatterRef formatter, CFNumberFormatterKey key,
                                            CFTypeRef value);
/* Its symbols. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterDecimalSeparator;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterGroupingSeparator;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMinusSign;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPlusSign;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPercentSymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPerMillSymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterExponentSymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterZeroSymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterNaNSymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterInfinitySymbol;
/* Those of money. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterCurrencyCode;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterCurrencySymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterInternationalCurrencySymbol;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterCurrencyDecimalSeparator;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterCurrencyGroupingSeparator;
/* Digits: how many, and in what groups. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMinIntegerDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMaxIntegerDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMinFractionDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMaxFractionDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterUseSignificantDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMinSignificantDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMaxSignificantDigits;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterAlwaysShowDecimalSeparator;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterUseGroupingSeparator;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterGroupingSize;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterSecondaryGroupingSize;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMinGroupingDigits;
/* What is done to the number first. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterMultiplier;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterRoundingMode;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterRoundingIncrement;
/* What is put around it. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPositivePrefix;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPositiveSuffix;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterNegativePrefix;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterNegativeSuffix;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterFormatWidth;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPaddingPosition;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterPaddingCharacter;
/* The style's own format, and whether reading takes what is nearly right. */
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterDefaultFormat;
CF_EXPORT const CFNumberFormatterKey kCFNumberFormatterIsLenient;

/* Values of two of them. */
typedef CF_ENUM(CFIndex, CFNumberFormatterRoundingMode) {
    kCFNumberFormatterRoundCeiling = 0,
    kCFNumberFormatterRoundFloor = 1,
    kCFNumberFormatterRoundDown = 2,
    kCFNumberFormatterRoundUp = 3,
    kCFNumberFormatterRoundHalfEven = 4,
    kCFNumberFormatterRoundHalfDown = 5,
    kCFNumberFormatterRoundHalfUp = 6
};
typedef CF_ENUM(CFIndex, CFNumberFormatterPadPosition) {
    kCFNumberFormatterPadBeforePrefix = 0,
    kCFNumberFormatterPadAfterPrefix = 1,
    kCFNumberFormatterPadBeforeSuffix = 2,
    kCFNumberFormatterPadAfterSuffix = 3
};

/* How many digits a currency has after its separator, and what it is
 * rounded to. */
CF_EXPORT Boolean CFNumberFormatterGetDecimalInfoForCurrencyCode(CFStringRef code, int32_t *digits,
                                                                 double *increment);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
