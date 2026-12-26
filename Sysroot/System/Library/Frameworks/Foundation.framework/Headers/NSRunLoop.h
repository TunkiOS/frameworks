/* The loop in which a thread waits for timers and input. See NSRunLoop in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_RUNLOOP_H
#define _SYSROOT_NS_RUNLOOP_H

#include <CoreFoundation/CFRunLoop.h>
#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSPort, NSString, NSTimer;

NS_ASSUME_NONNULL_BEGIN

/* What it waits for: the usual input, or that of every common mode. */
typedef NSString *NSRunLoopMode NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(RunLoop.Mode);
FOUNDATION_EXPORT const NSRunLoopMode NSDefaultRunLoopMode __attribute__((__swift_name__("default")));
FOUNDATION_EXPORT const NSRunLoopMode NSRunLoopCommonModes __attribute__((__swift_name__("common")));

FOUNDATION_EXPORT NS_SWIFT_NAME(RunLoop)
@interface NSRunLoop : NSObject

/* The thread's own, and the main thread's. */
@property (class, readonly, strong) NSRunLoop *currentRunLoop NS_SWIFT_UNAVAILABLE_FROM_ASYNC("a task may change threads");
@property (class, readonly, strong) NSRunLoop *mainRunLoop;
@property (nullable, readonly, copy) NSRunLoopMode currentMode;
- (CFRunLoopRef)getCFRunLoop CF_RETURNS_NOT_RETAINED;

- (void)addTimer:(NSTimer *)timer forMode:(NSRunLoopMode)mode;
- (void)addPort:(NSPort *)port forMode:(NSRunLoopMode)mode;
- (void)removePort:(NSPort *)port forMode:(NSRunLoopMode)mode;

/* When the next timer fires, and one turn of the loop. */
- (nullable NSDate *)limitDateForMode:(NSRunLoopMode)mode;
- (void)acceptInputForMode:(NSRunLoopMode)mode beforeDate:(NSDate *)limit;

@end

@interface NSRunLoop (NSRunLoopConveniences)
- (void)run;
- (void)runUntilDate:(NSDate *)limit;
- (BOOL)runMode:(NSRunLoopMode)mode beforeDate:(NSDate *)limit NS_SWIFT_NAME(run(mode:before:));
- (void)performBlock:(void (NS_SWIFT_SENDABLE ^)(void))block;
- (void)performInModes:(NSArray<NSRunLoopMode> *)modes block:(void (NS_SWIFT_SENDABLE ^)(void))block;
@end

/* A message sent later, by the thread's loop. */
@interface NSObject (NSDelayedPerforming)
- (void)performSelector:(SEL)selector withObject:(nullable id)argument afterDelay:(NSTimeInterval)seconds;
- (void)performSelector:(SEL)selector
             withObject:(nullable id)argument
             afterDelay:(NSTimeInterval)seconds
                inModes:(NSArray<NSRunLoopMode> *)modes;
+ (void)cancelPreviousPerformRequestsWithTarget:(id)target;
+ (void)cancelPreviousPerformRequestsWithTarget:(id)target selector:(SEL)selector object:(nullable id)argument;
@end

@interface NSRunLoop (NSOrderedPerform)
- (void)performSelector:(SEL)selector
                 target:(id)target
               argument:(nullable id)argument
                  order:(NSUInteger)order
                  modes:(NSArray<NSRunLoopMode> *)modes;
- (void)cancelPerformSelector:(SEL)selector target:(id)target argument:(nullable id)argument;
- (void)cancelPerformSelectorsWithTarget:(id)target;
@end

NS_ASSUME_NONNULL_END

#endif
