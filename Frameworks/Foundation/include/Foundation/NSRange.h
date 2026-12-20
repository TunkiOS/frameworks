#pragma once
#import <objc/objc.h>
#import <objc/NSObjCRuntime.h>

/// The index and length of a contiguous interval.
typedef struct _NSRange {
    NSUInteger location;
    NSUInteger length;
} NSRange;

/// A pointer to a range.
typedef NSRange *NSRangePointer;

/// Forms a range from an index and a length.
static inline NSRange NSMakeRange(NSUInteger location, NSUInteger length) {
    return (NSRange){location, length};
}

/// Returns the index following the range.
static inline NSUInteger NSMaxRange(NSRange range) {
    return range.location + range.length;
}

/// Tests whether an index lies in the interval.
static inline BOOL NSLocationInRange(NSUInteger location, NSRange range) {
    return location >= range.location && location - range.location < range.length;
}

/// Compares the location and length of two ranges.
static inline BOOL NSEqualRanges(NSRange left, NSRange right) {
    return left.location == right.location && left.length == right.length;
}

/// Returns the smallest range that contains both arguments.
extern NSRange NSUnionRange(NSRange left, NSRange right);

/// Returns the overlap of two ranges.
extern NSRange NSIntersectionRange(NSRange left, NSRange right);

#ifdef __OBJC__
@class NSString;

/// Formats a range as a pair of indexes in braces.
extern NSString *NSStringFromRange(NSRange range);

/// Reads the first two integer values in a string.
extern NSRange NSRangeFromString(NSString *aString);
#endif

#ifdef __OBJC__
#import <Foundation/NSValue.h>
#pragma clang assume_nonnull begin
@interface NSValue (NSValueRangeExtensions)
+ (NSValue *)valueWithRange:(NSRange)range __attribute__((swift_name("value(range:)")));
@property (readonly) NSRange rangeValue;
@end
#pragma clang assume_nonnull end
#endif
