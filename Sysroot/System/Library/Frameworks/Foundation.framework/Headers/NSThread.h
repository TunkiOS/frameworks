/* Threads, and sending a message on another one. See NSThread in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_THREAD_H
#define _SYSROOT_NS_THREAD_H

#include <Foundation/NSDate.h>
#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSMutableDictionary<KeyType, ObjectType>, NSNumber, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(Thread)
@interface NSThread : NSObject

@property (class, readonly, strong) NSThread *currentThread NS_SWIFT_UNAVAILABLE_FROM_ASYNC("a task may change threads");
@property (class, readonly, strong) NSThread *mainThread;
@property (readonly) BOOL isMainThread;
@property (class, readonly) BOOL isMainThread;
+ (BOOL)isMultiThreaded;

/* The current one: how it waits, ends, and where it is. */
+ (void)sleepUntilDate:(NSDate *)date;
+ (void)sleepForTimeInterval:(NSTimeInterval)seconds;
+ (void)exit;
+ (double)threadPriority;
+ (BOOL)setThreadPriority:(double)priority;
@property (class, readonly, copy) NSArray<NSNumber *> *callStackReturnAddresses;
@property (class, readonly, copy) NSArray<NSString *> *callStackSymbols;

/* Making and starting one. */
+ (void)detachNewThreadWithBlock:(void (NS_SWIFT_SENDABLE ^)(void))block NS_SWIFT_DISABLE_ASYNC;
+ (void)detachNewThreadSelector:(SEL)selector toTarget:(id)target withObject:(nullable id)argument;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithTarget:(id)target selector:(SEL)selector object:(nullable id)argument;
- (instancetype)initWithBlock:(void (NS_SWIFT_SENDABLE ^)(void))block;
- (void)start;
- (void)main;
- (void)cancel;
@property (readonly, getter=isExecuting) BOOL executing;
@property (readonly, getter=isFinished) BOOL finished;
@property (readonly, getter=isCancelled) BOOL cancelled;

@property (nullable, copy) NSString *name;
@property (readonly, retain) NSMutableDictionary *threadDictionary;
@property NSUInteger stackSize;
@property double threadPriority;
@property NSQualityOfService qualityOfService;

@end

FOUNDATION_EXPORT const NSNotificationName NSWillBecomeMultiThreadedNotification;
FOUNDATION_EXPORT const NSNotificationName NSDidBecomeSingleThreadedNotification;
FOUNDATION_EXPORT const NSNotificationName NSThreadWillExitNotification;

@interface NSObject (NSThreadPerformAdditions)
- (void)performSelectorOnMainThread:(SEL)selector withObject:(nullable id)argument waitUntilDone:(BOOL)wait;
- (void)performSelectorOnMainThread:(SEL)selector
                         withObject:(nullable id)argument
                      waitUntilDone:(BOOL)wait
                              modes:(nullable NSArray<NSString *> *)modes;
- (void)performSelector:(SEL)selector
               onThread:(NSThread *)thread
             withObject:(nullable id)argument
          waitUntilDone:(BOOL)wait;
- (void)performSelector:(SEL)selector
               onThread:(NSThread *)thread
             withObject:(nullable id)argument
          waitUntilDone:(BOOL)wait
                  modes:(nullable NSArray<NSString *> *)modes;
- (void)performSelectorInBackground:(SEL)selector withObject:(nullable id)argument;
@end

NS_ASSUME_NONNULL_END

#endif
