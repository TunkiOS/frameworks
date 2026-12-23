// Written for this project: Apple publishes no header for these. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <NetAppsUtilities/NACancelable.h>

NS_ASSUME_NONNULL_BEGIN

/// Runs blocks somewhere.
@protocol NAScheduler <NSObject>
/// Runs a block.
- (void)performBlock:(void (^)(void))block;
/// Runs a block, unless the result is canceled before.
- (id<NACancelable>)performCancelableBlock:(void (^)(void))block;
/// Runs a block after some seconds, unless the result is canceled before.
- (id<NACancelable>)afterDelay:(NSTimeInterval)delay performBlock:(void (^)(void))block;
@end

/// Makes schedulers.
@interface NAScheduler : NSObject

/// Runs blocks in the background, several at a time.
@property (class, nonatomic, readonly) id<NAScheduler> globalAsyncScheduler;
/// Runs blocks on the main thread, and at once if the caller is on it.
@property (class, nonatomic, readonly) id<NAScheduler> mainThreadScheduler;
/// Runs blocks at once, where the caller is. The caller also waits for a delay.
@property (class, nonatomic, readonly) id<NAScheduler> immediateScheduler;
/// Runs blocks one after the other on a queue with a name.
+ (id<NAScheduler>)serialDispatchQueueSchedulerWithName:(NSString *)name;
/// Runs blocks on a queue.
+ (id<NAScheduler>)schedulerWithDispatchQueue:(dispatch_queue_t)queue NS_SWIFT_NAME(scheduler(with:));
/// Runs so many blocks at a time in the background.
+ (id<NAScheduler>)operationQueueSchedulerWithMaxConcurrentOperationCount:(NSUInteger)count;

@end

NS_ASSUME_NONNULL_END
