#pragma once
#import <objc/objc.h>
#import <objc/NSObjCRuntime.h>
#import <CoreFoundation/CFBase.h>

/// Ordering returned by comparisons.
typedef CF_ENUM(NSInteger, NSComparisonResult) {
    NSOrderedAscending = -1,
    NSOrderedSame = 0,
    NSOrderedDescending = 1,
};

static const NSInteger NSNotFound = NSIntegerMax;

#ifdef __OBJC__
typedef NSComparisonResult (^NSComparator)(id object1, id object2);
#endif
