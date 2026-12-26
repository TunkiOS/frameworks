/* Locks, and a condition to wait for. See "Threads and Locking" in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_LOCK_H
#define _SYSROOT_NS_LOCK_H

#include <Foundation/NSObject.h>

@class NSDate, NSString;

NS_ASSUME_NONNULL_BEGIN

@protocol NSLocking
- (void)lock NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock");
- (void)unlock NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock");
@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSLock : NSObject <NSLocking>
- (BOOL)tryLock NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock") NS_SWIFT_NAME(try());
- (BOOL)lockBeforeDate:(NSDate *)limit NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock");
@property (nullable, copy) NSString *name;
@end

/* One the same thread may lock again. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSRecursiveLock : NSObject <NSLocking>
- (BOOL)tryLock NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock") NS_SWIFT_NAME(try());
- (BOOL)lockBeforeDate:(NSDate *)limit NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use withLock");
@property (nullable, copy) NSString *name;
@end

/* One with a number, which can be locked when the number is right. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSConditionLock : NSObject <NSLocking>
- (instancetype)initWithCondition:(NSInteger)condition NS_DESIGNATED_INITIALIZER;
@property (readonly) NSInteger condition;
- (void)lockWhenCondition:(NSInteger)condition NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
- (BOOL)tryLock NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor") NS_SWIFT_NAME(try());
- (BOOL)tryLockWhenCondition:(NSInteger)condition NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor")
    NS_SWIFT_NAME(tryLock(whenCondition:));
- (void)unlockWithCondition:(NSInteger)condition NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
- (BOOL)lockBeforeDate:(NSDate *)limit NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
- (BOOL)lockWhenCondition:(NSInteger)condition beforeDate:(NSDate *)limit NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
@property (nullable, copy) NSString *name;
@end

/* A lock that a thread gives up while it waits for a signal. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSCondition : NSObject <NSLocking>
- (void)wait NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
- (BOOL)waitUntilDate:(NSDate *)limit NS_SWIFT_UNAVAILABLE_FROM_ASYNC("use an actor");
- (void)signal;
- (void)broadcast;
@property (nullable, copy) NSString *name;
@end

NS_ASSUME_NONNULL_END

#endif
