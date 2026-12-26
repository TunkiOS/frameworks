/* A moment, as seconds from the start of 2001 in Greenwich. See NSDate in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_DATE_H
#define _SYSROOT_NS_DATE_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSString;

/* Seconds. */
typedef double NSTimeInterval NS_SWIFT_NAME(TimeInterval);

/* From the start of 1970 to that of 2001: 31 years, eight of them leap. */
#define NSTimeIntervalSince1970 978307200.0

NS_ASSUME_NONNULL_BEGIN

/* The clock was set. */
FOUNDATION_EXPORT const NSNotificationName NSSystemClockDidChangeNotification;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("Date")
@interface NSDate : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NSTimeInterval timeIntervalSinceReferenceDate;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithTimeIntervalSinceReferenceDate:(NSTimeInterval)seconds NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@end

@interface NSDate (NSExtendedDate)

@property (class, readonly) NSTimeInterval timeIntervalSinceReferenceDate;
@property (readonly) NSTimeInterval timeIntervalSinceNow;
@property (readonly) NSTimeInterval timeIntervalSince1970;
- (NSTimeInterval)timeIntervalSinceDate:(NSDate *)other NS_SWIFT_NAME(timeIntervalSince(_:));
- (instancetype)dateByAddingTimeInterval:(NSTimeInterval)seconds;

- (NSDate *)earlierDate:(NSDate *)other;
- (NSDate *)laterDate:(NSDate *)other;
- (NSComparisonResult)compare:(NSDate *)other;
- (BOOL)isEqualToDate:(NSDate *)other;

@property (readonly, copy) NSString *description;
- (NSString *)descriptionWithLocale:(nullable id)locale NS_SWIFT_NAME(description(with:));

@end

@interface NSDate (NSDateCreation)

/* Now, and two moments no event reaches. */
@property (class, readonly, copy) NSDate *now;
@property (class, readonly, copy) NSDate *distantPast;
@property (class, readonly, copy) NSDate *distantFuture;

+ (instancetype)date;
+ (instancetype)dateWithTimeIntervalSinceNow:(NSTimeInterval)seconds;
+ (instancetype)dateWithTimeIntervalSinceReferenceDate:(NSTimeInterval)seconds;
+ (instancetype)dateWithTimeIntervalSince1970:(NSTimeInterval)seconds;
+ (instancetype)dateWithTimeInterval:(NSTimeInterval)seconds sinceDate:(NSDate *)date;
- (instancetype)initWithTimeIntervalSinceNow:(NSTimeInterval)seconds;
- (instancetype)initWithTimeIntervalSince1970:(NSTimeInterval)seconds;
- (instancetype)initWithTimeInterval:(NSTimeInterval)seconds sinceDate:(NSDate *)date;

@end

NS_ASSUME_NONNULL_END

#endif
