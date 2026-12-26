/* Something found in a text: a match, a date, a word spelled wrong. See
 * NSTextCheckingResult in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_TEXTCHECKINGRESULT_H
#define _SYSROOT_NS_TEXTCHECKINGRESULT_H

#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSOrthography, NSRegularExpression, NSString, NSTimeZone, NSURL;

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(uint64_t, NSTextCheckingType) {
    /* What the checker finds wrong, or learns, */
    NSTextCheckingTypeOrthography = 1ULL << 0,
    NSTextCheckingTypeSpelling = 1ULL << 1,
    NSTextCheckingTypeGrammar = 1ULL << 2,
    /* data in the text, */
    NSTextCheckingTypeDate = 1ULL << 3,
    NSTextCheckingTypeAddress = 1ULL << 4,
    NSTextCheckingTypeLink = 1ULL << 5,
    NSTextCheckingTypePhoneNumber = 1ULL << 11,
    NSTextCheckingTypeTransitInformation = 1ULL << 12,
    /* what is put in its place while it is typed, */
    NSTextCheckingTypeQuote = 1ULL << 6,
    NSTextCheckingTypeDash = 1ULL << 7,
    NSTextCheckingTypeReplacement = 1ULL << 8,
    NSTextCheckingTypeCorrection = 1ULL << 9,
    /* and a match of an expression. */
    NSTextCheckingTypeRegularExpression = 1ULL << 10
} NS_SWIFT_NAME(NSTextCheckingResult.CheckingType);

/* Any number of the types: the system has the lower half of the bits, and
 * the upper is free for others. */
typedef uint64_t NSTextCheckingTypes;
enum : NSTextCheckingTypes {
    NSTextCheckingAllSystemTypes = 0xffffffffULL,
    NSTextCheckingAllCustomTypes = 0xffffffffULL << 32,
    NSTextCheckingAllTypes = ~0ULL
};

typedef NSString *NSTextCheckingKey NS_TYPED_EXTENSIBLE_ENUM;

FOUNDATION_EXPORT
@interface NSTextCheckingResult : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NSTextCheckingType resultType;
@property (readonly) NSRange range;
@end

/* What a result says besides, if its type has it. */
@interface NSTextCheckingResult (NSTextCheckingResultOptional)

@property (nullable, readonly, copy) NSOrthography *orthography;
@property (nullable, readonly, copy) NSArray<NSDictionary<NSString *, id> *> *grammarDetails;
@property (nullable, readonly, copy) NSDate *date;
@property (nullable, readonly, copy) NSTimeZone *timeZone;
@property (readonly) NSTimeInterval duration;
@property (nullable, readonly, copy) NSDictionary<NSTextCheckingKey, NSString *> *components;
@property (nullable, readonly, copy) NSDictionary<NSTextCheckingKey, NSString *> *addressComponents;
@property (nullable, readonly, copy) NSURL *URL;
@property (nullable, readonly, copy) NSString *phoneNumber;
@property (nullable, readonly, copy) NSString *replacementString;
@property (nullable, readonly, copy) NSArray<NSString *> *alternativeStrings;

/* Of a match: the whole at 0, then a range for each group; the location is
 * NSNotFound for a group that took no part. */
@property (nullable, readonly, copy) NSRegularExpression *regularExpression;
@property (readonly) NSUInteger numberOfRanges;
- (NSRange)rangeAtIndex:(NSUInteger)index;
- (NSRange)rangeWithName:(NSString *)name;

/* The same result, further on in a longer text. */
- (NSTextCheckingResult *)resultByAdjustingRangesWithOffset:(NSInteger)offset
    NS_SWIFT_NAME(adjustingRanges(offset:));

@end

/* The parts of an address, */
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingNameKey __attribute__((__swift_name__("name")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingJobTitleKey __attribute__((__swift_name__("jobTitle")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingOrganizationKey __attribute__((__swift_name__("organization")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingStreetKey __attribute__((__swift_name__("street")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingCityKey __attribute__((__swift_name__("city")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingStateKey __attribute__((__swift_name__("state")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingZIPKey __attribute__((__swift_name__("zip")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingCountryKey __attribute__((__swift_name__("country")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingPhoneKey __attribute__((__swift_name__("phone")));
/* and of a journey. */
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingAirlineKey __attribute__((__swift_name__("airline")));
FOUNDATION_EXPORT const NSTextCheckingKey NSTextCheckingFlightKey __attribute__((__swift_name__("flight")));

/* Making one of each type. */
@interface NSTextCheckingResult (NSTextCheckingResultCreation)

+ (NSTextCheckingResult *)orthographyCheckingResultWithRange:(NSRange)range orthography:(NSOrthography *)orthography
    NS_SWIFT_NAME(orthographyCheckingResult(range:orthography:));
+ (NSTextCheckingResult *)spellCheckingResultWithRange:(NSRange)range NS_SWIFT_NAME(spellCheckingResult(range:));
+ (NSTextCheckingResult *)grammarCheckingResultWithRange:(NSRange)range
                                                 details:(NSArray<NSDictionary<NSString *, id> *> *)details
    NS_SWIFT_NAME(grammarCheckingResult(range:details:));

+ (NSTextCheckingResult *)dateCheckingResultWithRange:(NSRange)range date:(NSDate *)date
    NS_SWIFT_NAME(dateCheckingResult(range:date:));
+ (NSTextCheckingResult *)dateCheckingResultWithRange:(NSRange)range
                                                 date:(NSDate *)date
                                             timeZone:(NSTimeZone *)zone
                                             duration:(NSTimeInterval)duration
    NS_SWIFT_NAME(dateCheckingResult(range:date:timeZone:duration:));
+ (NSTextCheckingResult *)addressCheckingResultWithRange:(NSRange)range
                                              components:(NSDictionary<NSTextCheckingKey, NSString *> *)components
    NS_SWIFT_NAME(addressCheckingResult(range:components:));
+ (NSTextCheckingResult *)linkCheckingResultWithRange:(NSRange)range URL:(NSURL *)url
    NS_SWIFT_NAME(linkCheckingResult(range:url:));
+ (NSTextCheckingResult *)phoneNumberCheckingResultWithRange:(NSRange)range phoneNumber:(NSString *)number
    NS_SWIFT_NAME(phoneNumberCheckingResult(range:phoneNumber:));
+ (NSTextCheckingResult *)transitInformationCheckingResultWithRange:(NSRange)range
                                                         components:(NSDictionary<NSTextCheckingKey, NSString *> *)components
    NS_SWIFT_NAME(transitInformationCheckingResult(range:components:));

+ (NSTextCheckingResult *)quoteCheckingResultWithRange:(NSRange)range replacementString:(NSString *)replacement
    NS_SWIFT_NAME(quoteCheckingResult(range:replacementString:));
+ (NSTextCheckingResult *)dashCheckingResultWithRange:(NSRange)range replacementString:(NSString *)replacement
    NS_SWIFT_NAME(dashCheckingResult(range:replacementString:));
+ (NSTextCheckingResult *)replacementCheckingResultWithRange:(NSRange)range replacementString:(NSString *)replacement
    NS_SWIFT_NAME(replacementCheckingResult(range:replacementString:));
+ (NSTextCheckingResult *)correctionCheckingResultWithRange:(NSRange)range replacementString:(NSString *)replacement
    NS_SWIFT_NAME(correctionCheckingResult(range:replacementString:));
+ (NSTextCheckingResult *)correctionCheckingResultWithRange:(NSRange)range
                                          replacementString:(NSString *)replacement
                                         alternativeStrings:(NSArray<NSString *> *)alternatives
    NS_SWIFT_NAME(correctionCheckingResult(range:replacementString:alternativeStrings:));

+ (NSTextCheckingResult *)regularExpressionCheckingResultWithRanges:(NSRangePointer)ranges
                                                              count:(NSUInteger)count
                                                  regularExpression:(NSRegularExpression *)expression
    NS_SWIFT_NAME(regularExpressionCheckingResult(ranges:count:regularExpression:));

@end

NS_ASSUME_NONNULL_END

#endif
