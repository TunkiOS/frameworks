/* A run of positions, in a string or an array. See NSRange in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_RANGE_H
#define _SYSROOT_NS_RANGE_H

#include <Foundation/NSObjCRuntime.h>
#include <Foundation/NSValue.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

typedef struct _NSRange {
    NSUInteger location;
    NSUInteger length;
} NSRange;
typedef NSRange *NSRangePointer;

NS_INLINE NSRange NSMakeRange(NSUInteger location, NSUInteger length) {
    return (NSRange){location, length};
}

/* The first position after it. */
NS_INLINE NSUInteger NSMaxRange(NSRange range) {
    return range.location + range.length;
}

/* Asked by the distance from the start, so that a length up to the largest
 * number, "all the rest", works. */
NS_INLINE BOOL NSLocationInRange(NSUInteger position, NSRange range) {
    return position >= range.location && position - range.location < range.length;
}

NS_INLINE BOOL NSEqualRanges(NSRange left, NSRange right) {
    return left.length == right.length && left.location == right.location;
}

/* The smallest range with all of both, and what is in both. */
FOUNDATION_EXPORT NSRange NSUnionRange(NSRange left, NSRange right);
FOUNDATION_EXPORT NSRange NSIntersectionRange(NSRange left, NSRange right);

/* "{location, length}". */
FOUNDATION_EXPORT NSString *NSStringFromRange(NSRange range);
FOUNDATION_EXPORT NSRange NSRangeFromString(NSString *string);

@interface NSValue (NSValueRangeExtensions)
+ (NSValue *)valueWithRange:(NSRange)range;
@property (readonly) NSRange rangeValue;
@end

NS_ASSUME_NONNULL_END

#endif
