/* A language, a region and their conventions. See NSLocale in Apple's
 * Foundation documentation, and Unicode's LDML (UTS #35) for identifiers. */
#ifndef _SYSROOT_NS_LOCALE_H
#define _SYSROOT_NS_LOCALE_H

#include <CoreFoundation/CFLocale.h>
#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSCalendar, NSCharacterSet, NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What -objectForKey: can be asked. */
typedef NSString *NSLocaleKey NS_TYPED_ENUM NS_SWIFT_NAME(NSLocale.Key);
FOUNDATION_EXPORT const NSLocaleKey NSLocaleIdentifier;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleLanguageCode;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCountryCode;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleScriptCode;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleVariantCode;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleExemplarCharacterSet;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCalendar;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCollationIdentifier;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCollatorIdentifier;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleUsesMetricSystem;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleMeasurementSystem;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleDecimalSeparator;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleGroupingSeparator;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCurrencySymbol;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleCurrencyCode;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleQuotationBeginDelimiterKey;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleQuotationEndDelimiterKey;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleAlternateQuotationBeginDelimiterKey;
FOUNDATION_EXPORT const NSLocaleKey NSLocaleAlternateQuotationEndDelimiterKey;

/* The person changed the settings of the current locale. */
FOUNDATION_EXPORT const NSNotificationName NSCurrentLocaleDidChangeNotification
    __attribute__((__swift_name__("NSLocale.currentLocaleDidChangeNotification")));

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("Locale")
@interface NSLocale : NSObject <NSCopying, NSSecureCoding>
- (instancetype)initWithLocaleIdentifier:(NSString *)identifier NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (nullable id)objectForKey:(NSLocaleKey)key;
- (nullable NSString *)displayNameForKey:(NSLocaleKey)key value:(id)value;
@end

@interface NSLocale (NSExtendedLocale)

/* The identifier and its parts, each with its name in this locale. */
@property (readonly, copy) NSString *localeIdentifier;
- (NSString *)localizedStringForLocaleIdentifier:(NSString *)identifier;
@property (readonly, copy) NSString *languageCode;
- (nullable NSString *)localizedStringForLanguageCode:(NSString *)code;
@property (readonly, copy) NSString *languageIdentifier;
@property (nullable, readonly, copy) NSString *countryCode;
- (nullable NSString *)localizedStringForCountryCode:(NSString *)code;
@property (nullable, readonly, copy) NSString *regionCode;
@property (nullable, readonly, copy) NSString *scriptCode;
- (nullable NSString *)localizedStringForScriptCode:(NSString *)code;
@property (nullable, readonly, copy) NSString *variantCode;
- (nullable NSString *)localizedStringForVariantCode:(NSString *)code;
@property (readonly, copy) NSString *calendarIdentifier;
- (nullable NSString *)localizedStringForCalendarIdentifier:(NSString *)identifier;
@property (nullable, readonly, copy) NSString *collationIdentifier;
- (nullable NSString *)localizedStringForCollationIdentifier:(NSString *)identifier;
@property (readonly, copy) NSString *collatorIdentifier;
- (nullable NSString *)localizedStringForCollatorIdentifier:(NSString *)identifier;

/* Its conventions. */
@property (readonly, copy) NSCharacterSet *exemplarCharacterSet;
@property (readonly) BOOL usesMetricSystem;
@property (readonly, copy) NSString *decimalSeparator;
@property (readonly, copy) NSString *groupingSeparator;
@property (readonly, copy) NSString *currencySymbol;
@property (nullable, readonly, copy) NSString *currencyCode;
- (nullable NSString *)localizedStringForCurrencyCode:(NSString *)code;
@property (readonly, copy) NSString *quotationBeginDelimiter;
@property (readonly, copy) NSString *quotationEndDelimiter;
@property (readonly, copy) NSString *alternateQuotationBeginDelimiter;
@property (readonly, copy) NSString *alternateQuotationEndDelimiter;

@end

@interface NSLocale (NSLocaleCreation)
/* The person's: one that follows its changes, or as it is now; and none. */
@property (class, readonly, strong) NSLocale *autoupdatingCurrentLocale;
@property (class, readonly, copy) NSLocale *currentLocale;
@property (class, readonly, copy) NSLocale *systemLocale;
+ (instancetype)localeWithLocaleIdentifier:(NSString *)identifier;
- (instancetype)init NS_UNAVAILABLE;
@end

/* Which way lines and pages of a language run. */
typedef NS_ENUM(NSUInteger, NSLocaleLanguageDirection) {
    NSLocaleLanguageDirectionUnknown = kCFLocaleLanguageDirectionUnknown,
    NSLocaleLanguageDirectionLeftToRight = kCFLocaleLanguageDirectionLeftToRight,
    NSLocaleLanguageDirectionRightToLeft = kCFLocaleLanguageDirectionRightToLeft,
    NSLocaleLanguageDirectionTopToBottom = kCFLocaleLanguageDirectionTopToBottom,
    NSLocaleLanguageDirectionBottomToTop = kCFLocaleLanguageDirectionBottomToTop
} NS_SWIFT_NAME(NSLocale.LanguageDirection);

@interface NSLocale (NSLocaleGeneralInfo)

@property (class, readonly, copy) NSArray<NSString *> *availableLocaleIdentifiers;
@property (class, readonly, copy) NSArray<NSString *> *ISOLanguageCodes;
@property (class, readonly, copy) NSArray<NSString *> *ISOCountryCodes;
@property (class, readonly, copy) NSArray<NSString *> *ISOCurrencyCodes;
@property (class, readonly, copy) NSArray<NSString *> *commonISOCurrencyCodes;
/* The person's languages, the first choice first. */
@property (class, readonly, copy) NSArray<NSString *> *preferredLanguages;

/* Identifiers and their parts, in one form or another. */
+ (NSDictionary<NSString *, NSString *> *)componentsFromLocaleIdentifier:(NSString *)identifier;
+ (NSString *)localeIdentifierFromComponents:(NSDictionary<NSString *, NSString *> *)components;
+ (NSString *)canonicalLocaleIdentifierFromString:(NSString *)string;
+ (NSString *)canonicalLanguageIdentifierFromString:(NSString *)string;
+ (nullable NSString *)localeIdentifierFromWindowsLocaleCode:(uint32_t)code;
+ (uint32_t)windowsLocaleCodeFromLocaleIdentifier:(NSString *)identifier;
+ (NSLocaleLanguageDirection)characterDirectionForLanguage:(NSString *)code;
+ (NSLocaleLanguageDirection)lineDirectionForLanguage:(NSString *)code;

@end

NS_ASSUME_NONNULL_END

#endif
