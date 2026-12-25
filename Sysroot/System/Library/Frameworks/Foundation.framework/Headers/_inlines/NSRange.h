/* The inline functions of <Foundation/NSRange.h>. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSRANGE_H_
#define _SYSROOT_INLINES_FOUNDATION_NSRANGE_H_

/* len items from loc on, and the first place after a range. */
NS_INLINE NSRange NSMakeRange(NSUInteger loc, NSUInteger len) {
    NSRange range = { loc, len };
    return range;
}

NS_INLINE NSUInteger NSMaxRange(NSRange range) {
    return range.location + range.length;
}

/* The subtraction wraps around for a place before the range. */
NS_INLINE BOOL NSLocationInRange(NSUInteger loc, NSRange range) {
    return loc - range.location < range.length;
}

NS_INLINE BOOL NSEqualRanges(NSRange range1, NSRange range2) {
    return range1.location == range2.location && range1.length == range2.length;
}

#endif
