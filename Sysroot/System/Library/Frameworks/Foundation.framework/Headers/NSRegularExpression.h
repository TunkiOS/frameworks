/* Patterns, matched against text as ICU's regular expressions are, and the
 * detector of dates, links and the like. See NSRegularExpression and
 * NSDataDetector in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_REGULAREXPRESSION_H
#define _SYSROOT_NS_REGULAREXPRESSION_H

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>
#include <Foundation/NSTextCheckingResult.h>

@class NSArray<ObjectType>, NSError;

NS_ASSUME_NONNULL_BEGIN

/* How the pattern is read. */
typedef NS_OPTIONS(NSUInteger, NSRegularExpressionOptions) {
    NSRegularExpressionCaseInsensitive = 1UL << 0,
    NSRegularExpressionAllowCommentsAndWhitespace = 1UL << 1,
    /* All of it as plain text. */
    NSRegularExpressionIgnoreMetacharacters = 1UL << 2,
    NSRegularExpressionDotMatchesLineSeparators = 1UL << 3,
    /* ^ and $ at every line, */
    NSRegularExpressionAnchorsMatchLines = 1UL << 4,
    /* which only \n ends. */
    NSRegularExpressionUseUnixLineSeparators = 1UL << 5,
    /* \b where UAX #29 ends a word. */
    NSRegularExpressionUseUnicodeWordBoundaries = 1UL << 6
} NS_SWIFT_NAME(NSRegularExpression.Options);

/* How a search goes, */
typedef NS_OPTIONS(NSUInteger, NSMatchingOptions) {
    /* calling the block now and then, or once more at the end; */
    NSMatchingReportProgress = 1UL << 0,
    NSMatchingReportCompletion = 1UL << 1,
    /* only at the start of the range; */
    NSMatchingAnchored = 1UL << 2,
    /* seeing beyond the range, and not taking its ends for the text's. */
    NSMatchingWithTransparentBounds = 1UL << 3,
    NSMatchingWithoutAnchoringBounds = 1UL << 4
} NS_SWIFT_NAME(NSRegularExpression.MatchingOptions);

/* and what the block is told of it. */
typedef NS_OPTIONS(NSUInteger, NSMatchingFlags) {
    NSMatchingProgress = 1UL << 0,
    NSMatchingCompleted = 1UL << 1,
    /* The match reached the end of the text, and needed to. */
    NSMatchingHitEnd = 1UL << 2,
    NSMatchingRequiredEnd = 1UL << 3,
    NSMatchingInternalError = 1UL << 4
} NS_SWIFT_NAME(NSRegularExpression.MatchingFlags);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSRegularExpression : NSObject <NSCopying, NSSecureCoding>

- (nullable instancetype)initWithPattern:(NSString *)pattern
                                 options:(NSRegularExpressionOptions)options
                                   error:(NSError **)error NS_DESIGNATED_INITIALIZER;
+ (nullable NSRegularExpression *)regularExpressionWithPattern:(NSString *)pattern
                                                       options:(NSRegularExpressionOptions)options
                                                         error:(NSError **)error;
@property (readonly, copy) NSString *pattern;
@property (readonly) NSRegularExpressionOptions options;
@property (readonly) NSUInteger numberOfCaptureGroups;

/* A pattern that matches the string itself. */
+ (NSString *)escapedPatternForString:(NSString *)string;

@end

@interface NSRegularExpression (NSMatching)

/* The block may end the search. It is given no result when it is called to
 * report. */
- (void)enumerateMatchesInString:(NSString *)string
                         options:(NSMatchingOptions)options
                           range:(NSRange)range
                      usingBlock:(void (NS_NOESCAPE ^)(NSTextCheckingResult *_Nullable result, NSMatchingFlags flags, BOOL *stop))block;
- (NSArray<NSTextCheckingResult *> *)matchesInString:(NSString *)string options:(NSMatchingOptions)options range:(NSRange)range;
- (NSUInteger)numberOfMatchesInString:(NSString *)string options:(NSMatchingOptions)options range:(NSRange)range;
- (nullable NSTextCheckingResult *)firstMatchInString:(NSString *)string options:(NSMatchingOptions)options range:(NSRange)range;
- (NSRange)rangeOfFirstMatchInString:(NSString *)string options:(NSMatchingOptions)options range:(NSRange)range;

@end

/* A template has $0 for the match and $1 and on for its groups. */
@interface NSRegularExpression (NSReplacement)

- (NSString *)stringByReplacingMatchesInString:(NSString *)string
                                       options:(NSMatchingOptions)options
                                         range:(NSRange)range
                                  withTemplate:(NSString *)replacement;
- (NSUInteger)replaceMatchesInString:(NSMutableString *)string
                             options:(NSMatchingOptions)options
                               range:(NSRange)range
                        withTemplate:(NSString *)replacement;
/* For a subclass to give something else. */
- (NSString *)replacementStringForResult:(NSTextCheckingResult *)result
                                inString:(NSString *)string
                                  offset:(NSInteger)offset
                                template:(NSString *)replacement;
+ (NSString *)escapedTemplateForString:(NSString *)string;

@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSDataDetector : NSRegularExpression
- (nullable instancetype)initWithTypes:(NSTextCheckingTypes)types error:(NSError **)error NS_DESIGNATED_INITIALIZER;
+ (nullable NSDataDetector *)dataDetectorWithTypes:(NSTextCheckingTypes)types error:(NSError **)error;
@property (readonly) NSTextCheckingTypes checkingTypes;
@end

NS_ASSUME_NONNULL_END

#endif
