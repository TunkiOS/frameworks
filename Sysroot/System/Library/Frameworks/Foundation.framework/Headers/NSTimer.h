/* Something done after a time, once or again and again. See NSTimer in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_TIMER_H
#define _SYSROOT_NS_TIMER_H

#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(Timer)
@interface NSTimer : NSObject

/* "scheduled" ones are added to the thread's run loop. */
+ (NSTimer *)scheduledTimerWithTimeInterval:(NSTimeInterval)seconds
                                    repeats:(BOOL)repeats
                                      block:(void (NS_SWIFT_SENDABLE ^)(NSTimer *timer))block;
+ (NSTimer *)scheduledTimerWithTimeInterval:(NSTimeInterval)seconds
                                     target:(id)target
                                   selector:(SEL)selector
                                   userInfo:(nullable id)userInfo
                                    repeats:(BOOL)repeats
    NS_SWIFT_NAME(scheduledTimer(timeInterval:target:selector:userInfo:repeats:));
+ (NSTimer *)timerWithTimeInterval:(NSTimeInterval)seconds repeats:(BOOL)repeats block:(void (NS_SWIFT_SENDABLE ^)(NSTimer *timer))block;
+ (NSTimer *)timerWithTimeInterval:(NSTimeInterval)seconds
                            target:(id)target
                          selector:(SEL)selector
                          userInfo:(nullable id)userInfo
                           repeats:(BOOL)repeats NS_SWIFT_NAME(init(timeInterval:target:selector:userInfo:repeats:));
- (instancetype)initWithFireDate:(NSDate *)date
                        interval:(NSTimeInterval)seconds
                         repeats:(BOOL)repeats
                           block:(void (NS_SWIFT_SENDABLE ^)(NSTimer *timer))block;
- (instancetype)initWithFireDate:(NSDate *)date
                        interval:(NSTimeInterval)seconds
                          target:(id)target
                        selector:(SEL)selector
                        userInfo:(nullable id)userInfo
                         repeats:(BOOL)repeats NS_DESIGNATED_INITIALIZER
    NS_SWIFT_NAME(init(fireAt:interval:target:selector:userInfo:repeats:));

- (void)fire;
- (void)invalidate;
@property (readonly, getter=isValid) BOOL valid;
@property (copy) NSDate *fireDate;
@property (readonly) NSTimeInterval timeInterval;
/* How late it may be, to save power. */
@property NSTimeInterval tolerance;
@property (nullable, readonly, retain) id userInfo;

@end

NS_ASSUME_NONNULL_END

#endif
