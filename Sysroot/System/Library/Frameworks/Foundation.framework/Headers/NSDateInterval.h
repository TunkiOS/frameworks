/* The time from one date to another. See NSDateInterval in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_DATEINTERVAL_H
#define _SYSROOT_NS_DATEINTERVAL_H

#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("DateInterval")
@interface NSDateInterval : NSObject <NSCopying, NSSecureCoding>

@property (readonly, copy) NSDate *startDate;
@property (readonly, copy) NSDate *endDate;
@property (readonly) NSTimeInterval duration;

- (instancetype)init;
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithStartDate:(NSDate *)start duration:(NSTimeInterval)duration NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithStartDate:(NSDate *)start endDate:(NSDate *)end;

/* By start, then by duration. */
- (NSComparisonResult)compare:(NSDateInterval *)other;
- (BOOL)isEqualToDateInterval:(NSDateInterval *)other;

- (BOOL)intersectsDateInterval:(NSDateInterval *)other;
- (nullable NSDateInterval *)intersectionWithDateInterval:(NSDateInterval *)other;
- (BOOL)containsDate:(NSDate *)date;

@end

NS_ASSUME_NONNULL_END

#endif
