/* One comparison of two expressions. See NSComparisonPredicate in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_COMPARISONPREDICATE_H
#define _SYSROOT_NS_COMPARISONPREDICATE_H

#include <Foundation/NSPredicate.h>

@class NSExpression;

NS_ASSUME_NONNULL_BEGIN

/* For strings: ignoring case or accents, or comparing them as they are. */
typedef NS_OPTIONS(NSUInteger, NSComparisonPredicateOptions) {
    NSCaseInsensitivePredicateOption NS_SWIFT_NAME(caseInsensitive) = 1,
    NSDiacriticInsensitivePredicateOption NS_SWIFT_NAME(diacriticInsensitive) = 2,
    NSNormalizedPredicateOption NS_SWIFT_NAME(normalized) = 4
} NS_SWIFT_NAME(NSComparisonPredicate.Options);

/* Whether the left side is one value, or a collection of which all, or
 * one, must compare. */
typedef NS_ENUM(NSUInteger, NSComparisonPredicateModifier) {
    NSDirectPredicateModifier NS_SWIFT_NAME(direct) = 0,
    NSAllPredicateModifier NS_SWIFT_NAME(all),
    NSAnyPredicateModifier NS_SWIFT_NAME(any)
} NS_SWIFT_NAME(NSComparisonPredicate.Modifier);

typedef NS_ENUM(NSUInteger, NSPredicateOperatorType) {
    NSLessThanPredicateOperatorType NS_SWIFT_NAME(lessThan) = 0,
    NSLessThanOrEqualToPredicateOperatorType NS_SWIFT_NAME(lessThanOrEqualTo),
    NSGreaterThanPredicateOperatorType NS_SWIFT_NAME(greaterThan),
    NSGreaterThanOrEqualToPredicateOperatorType NS_SWIFT_NAME(greaterThanOrEqualTo),
    NSEqualToPredicateOperatorType NS_SWIFT_NAME(equalTo),
    NSNotEqualToPredicateOperatorType NS_SWIFT_NAME(notEqualTo),
    NSMatchesPredicateOperatorType NS_SWIFT_NAME(matches),
    NSLikePredicateOperatorType NS_SWIFT_NAME(like),
    NSBeginsWithPredicateOperatorType NS_SWIFT_NAME(beginsWith),
    NSEndsWithPredicateOperatorType NS_SWIFT_NAME(endsWith),
    NSInPredicateOperatorType NS_SWIFT_NAME(in),
    NSCustomSelectorPredicateOperatorType NS_SWIFT_NAME(customSelector),
    NSContainsPredicateOperatorType NS_SWIFT_NAME(contains) = 99,
    NSBetweenPredicateOperatorType NS_SWIFT_NAME(between)
} NS_SWIFT_NAME(NSComparisonPredicate.Operator);

FOUNDATION_EXPORT
@interface NSComparisonPredicate : NSPredicate

+ (NSComparisonPredicate *)predicateWithLeftExpression:(NSExpression *)left
                                       rightExpression:(NSExpression *)right
                                              modifier:(NSComparisonPredicateModifier)modifier
                                                  type:(NSPredicateOperatorType)type
                                               options:(NSComparisonPredicateOptions)options;
+ (NSComparisonPredicate *)predicateWithLeftExpression:(NSExpression *)left
                                       rightExpression:(NSExpression *)right
                                        customSelector:(SEL)selector;
- (instancetype)initWithLeftExpression:(NSExpression *)left
                       rightExpression:(NSExpression *)right
                              modifier:(NSComparisonPredicateModifier)modifier
                                  type:(NSPredicateOperatorType)type
                               options:(NSComparisonPredicateOptions)options NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithLeftExpression:(NSExpression *)left
                       rightExpression:(NSExpression *)right
                        customSelector:(SEL)selector NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@property (readonly, retain) NSExpression *leftExpression;
@property (readonly, retain) NSExpression *rightExpression;
@property (readonly) NSComparisonPredicateModifier comparisonPredicateModifier;
@property (readonly) NSPredicateOperatorType predicateOperatorType;
@property (readonly) NSComparisonPredicateOptions options;
@property (nullable, readonly) SEL customSelector;

@end

NS_ASSUME_NONNULL_END

#endif
