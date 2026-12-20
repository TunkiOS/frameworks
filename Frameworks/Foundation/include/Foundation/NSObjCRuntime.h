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

extern const char *NSGetSizeAndAlignment(const char *typePtr, NSUInteger * _Nullable sizep, NSUInteger * _Nullable alignp);

#ifdef __OBJC__
@class NSString;
/// A typed name for an Objective-C exception.
typedef NSString *NSExceptionName __attribute__((swift_wrapper(struct)));
typedef NSComparisonResult (^NSComparator)(id object1, id object2);
#endif
